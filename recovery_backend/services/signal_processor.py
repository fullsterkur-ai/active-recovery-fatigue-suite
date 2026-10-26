"""
Signal Processing Pipeline for Contactless/Fingertip Photoplethysmography (PPG).

Applies digital signal processing (DSP) using SciPy:
- Signal detrending and 3rd-order Butterworth bandpass filtering (0.75 Hz - 3.0 Hz / 45 - 180 BPM)
- Adaptive systolic peak detection via scipy.signal.find_peaks
- Inter-beat (RR) interval extraction with physiological outlier suppression
- Heart Rate (BPM) and Root Mean Square of Successive Differences (rMSSD) HRV calculation
"""

from dataclasses import dataclass
from typing import List, Tuple, Dict, Any, Optional
import numpy as np
from scipy import signal


class SignalProcessingError(Exception):
    """Raised when optical signal is too noisy, short, or invalid for physiological analysis."""
    pass


@dataclass
class ProcessedPPGResult:
    heart_rate_bpm: float
    rmssd_ms: float
    rr_intervals_ms: List[float]
    peak_count: int
    duration_seconds: float
    sampling_rate_hz: float
    signal_quality_score: float
    filtered_signal_preview: List[float]
    filtered_signal: Optional[np.ndarray] = None
    raw_signal: Optional[np.ndarray] = None


class PPGSignalProcessor:
    """
    Scientific DSP pipeline for extracting cardiovascular and autonomic
    metrics from smartphone optical frame streams.
    """

    def __init__(
        self,
        lowcut_hz: float = 0.75,   # 45 BPM
        highcut_hz: float = 3.0,   # 180 BPM
        filter_order: int = 3,
        min_duration_sec: float = 8.0,
        nominal_fs: float = 30.0,
    ):
        self.lowcut_hz = lowcut_hz
        self.highcut_hz = highcut_hz
        self.filter_order = filter_order
        self.min_duration_sec = min_duration_sec
        self.nominal_fs = nominal_fs

    def process(
        self,
        raw_signals: List[float],
        timestamps_ms: List[float],
    ) -> ProcessedPPGResult:
        """
        Execute full DSP pipeline on input raw optical stream.

        :param raw_signals: List of green/luminance channel mean values per frame.
        :param timestamps_ms: List of corresponding frame timestamps in milliseconds.
        :return: ProcessedPPGResult with HR, rMSSD, and signal quality metrics.
        :raises SignalProcessingError: When signal fails physiological validation.
        """
        if not raw_signals or not timestamps_ms:
            raise SignalProcessingError("Input signal and timestamp streams cannot be empty.")

        n_samples = len(raw_signals)
        if n_samples != len(timestamps_ms):
            raise SignalProcessingError(
                f"Mismatch: received {n_samples} signal samples and {len(timestamps_ms)} timestamps."
            )

        if n_samples < 90:  # Minimum ~3 seconds even for coarse checks, recommended >= 15-45s
            raise SignalProcessingError(
                f"Signal stream too short ({n_samples} frames). Minimum 90 frames (~3-5 seconds) required."
            )

        # Convert to numpy arrays
        sig = np.array(raw_signals, dtype=np.float64)
        ts = np.array(timestamps_ms, dtype=np.float64)

        # Standardize timestamps: if epoch ms or monotonic ms, sort if needed
        sort_idx = np.argsort(ts)
        ts = ts[sort_idx]
        sig = sig[sort_idx]

        # Calculate time delta and sampling rate
        total_duration_ms = ts[-1] - ts[0]
        total_duration_sec = total_duration_ms / 1000.0

        if total_duration_sec < self.min_duration_sec:
            raise SignalProcessingError(
                f"Capture duration ({total_duration_sec:.1f}s) is shorter than recommended minimum ({self.min_duration_sec:.1f}s). "
                "Maintain steady finger placement for the full measurement window."
            )

        # Resample non-uniform frame stream onto regular 30 Hz time grid
        # Mobile camera streams naturally experience inter-frame jitter (e.g. 25-45ms).
        # Uniform resampling eliminates phase jitter before Butterworth filtering.
        uniform_dt = 1000.0 / self.nominal_fs
        uniform_ts = np.arange(ts[0], ts[-1], uniform_dt)
        if len(uniform_ts) >= 60:
            sig = np.interp(uniform_ts, ts, sig)
            ts = uniform_ts
            fs = self.nominal_fs
        else:
            dt_sec = np.diff(ts) / 1000.0
            valid_dt = dt_sec[dt_sec > 0.005]
            median_dt = np.median(valid_dt) if len(valid_dt) > 0 else 0.033
            fs = 1.0 / median_dt if median_dt > 0 else self.nominal_fs

        # Sanity check sampling rate
        if fs < 10.0:
            raise SignalProcessingError(
                f"Effective sampling rate ({fs:.1f} Hz) is too low for pulse analysis. Ensure camera frame stream >= 15 FPS."
            )

        # Verify signal variance (detect finger off / flatline / static sensor)
        sig_std = np.std(sig)
        if sig_std < 1e-4:
            raise SignalProcessingError(
                "Optical signal lacks pulsatile modulation (zero variance). "
                "Verify rear camera lens and flashlight are securely covered by fingertip."
            )

        # Baseline DC optical intensity check
        dc_mean = float(np.mean(sig))
        if dc_mean < 8.0:
            raise SignalProcessingError(
                "Optical signal too dark. Rear camera flashlight was not illuminating fingertip tissue."
            )

        # Remove linear baseline trend caused by gradual thermal drift or contact pressure changes
        detrended = signal.detrend(sig)

        # Apply 3rd-order Butterworth bandpass filter (0.75 Hz - 3.0 Hz / 45 - 180 BPM)
        filtered = self._apply_butterworth_bandpass(detrended, fs)

        # Clinical moving-average smoothing kernel (5 samples ~ 166 ms at 30 Hz)
        # Preserves the broad systolic ejection wave while suppressing sharp dicrotic reflection spikes
        kernel = np.ones(5) / 5.0
        smoothed = np.convolve(filtered, kernel, mode="same")

        # 1. Optical Perfusion Index (AC/DC pulsatile ratio) validation
        # In real microvascular PPG, AC pulsatile amplitude on mobile sensors is typically 0.03% to 15% of DC level.
        ac_amplitude = float(np.percentile(filtered, 95) - np.percentile(filtered, 5))
        perfusion_index_pct = (ac_amplitude / (dc_mean + 1e-6)) * 100.0

        if perfusion_index_pct < 0.02:
            raise SignalProcessingError(
                f"Weak pulsatile modulation (Perfusion Index {perfusion_index_pct:.2f}% < 0.02%). "
                "No arterial pulse detected. Ensure your fingertip is held firmly against the camera lens and flashlight."
            )

        if perfusion_index_pct > 35.0:
            raise SignalProcessingError(
                f"Excessive motion artifact detected (Modulation {perfusion_index_pct:.1f}%). "
                "Please hold your finger steady on the camera lens without pressing too hard or sliding."
            )

        # 2. Periodicity & Autocorrelation Validation
        corr = np.correlate(filtered, filtered, mode="full")
        corr = corr[len(corr) // 2 :]
        corr = corr / (corr[0] + 1e-12)

        min_lag = max(int(0.31 * fs), 3)  # max ~193 BPM
        max_lag = min(int(1.50 * fs), len(corr) - 1)  # min ~40 BPM
        lags = corr[min_lag:max_lag]
        max_autocorr = float(np.max(lags)) if len(lags) > 0 else 0.0

        if max_autocorr < 0.18:
            raise SignalProcessingError(
                f"Optical stream lacks synchronized cardiac rhythm (Autocorrelation: {max_autocorr:.2f} < 0.18). "
                "Fingertip was not properly placed or moved. Keep finger completely still over camera and flash."
            )

        # 3. Spectral Signal-to-Noise Ratio (SNR) in Cardiac Band
        nperseg = min(len(filtered), int(max(4.0 * fs, 64)))
        freqs, psd = signal.welch(filtered, fs=fs, nperseg=nperseg)
        cardiac_mask = (freqs >= 0.75) & (freqs <= 3.0)

        if not np.any(cardiac_mask) or np.sum(psd) <= 0:
            raise SignalProcessingError("Frequency domain transformation failed: empty spectrum.")

        cardiac_psd = psd[cardiac_mask]
        cardiac_freqs = freqs[cardiac_mask]
        dominant_freq = float(cardiac_freqs[np.argmax(cardiac_psd)])

        # Peak power within +/- 0.25 Hz of dominant cardiac harmonic
        peak_neighborhood = (freqs >= dominant_freq - 0.25) & (freqs <= dominant_freq + 0.25)
        peak_power = np.sum(psd[peak_neighborhood])
        total_power = np.sum(psd)
        cardiac_snr = float(peak_power / (total_power + 1e-12))

        if cardiac_snr < 0.06:
            raise SignalProcessingError(
                f"Signal-to-noise ratio in cardiac band too low ({cardiac_snr:.2f} < 0.06). "
                "Ambient room light or motion dominated the stream. Re-position finger firmly over lens."
            )

        # 4. Systolic Peak Detection (Guided by Dominant Cardiac Frequency on Smoothed Waveform)
        # Suppresses secondary dicrotic notch reflections that cause 2x harmonic rate doubling
        peak_indices, signal_quality = self._detect_systolic_peaks(smoothed, fs, dominant_freq=dominant_freq)

        if len(peak_indices) < 4:
            raise SignalProcessingError(
                f"Only {len(peak_indices)} systolic peaks detected. Could not establish reliable cardiac rhythm. "
                "Ensure steady fingertip placement without pressing too firmly."
            )

        # Inter-Beat (RR) intervals in milliseconds
        peak_times_ms = ts[peak_indices]
        raw_rr_intervals = np.diff(peak_times_ms)

        # Outlier filtering: retain physiological heart rate range (40 - 200 BPM -> 300 - 1500 ms)
        clean_rr = self._filter_physiologic_rr(raw_rr_intervals)

        if len(clean_rr) < 4:
            # Fallback to bounded raw RR if relative median filter was too strict
            valid_mask = (raw_rr_intervals >= 350.0) & (raw_rr_intervals <= 1500.0)
            clean_rr = raw_rr_intervals[valid_mask]

        if len(clean_rr) < 4:
            raise SignalProcessingError(
                "Excessive artifact noise: could not extract sufficient consecutive physiological RR intervals. "
                "Avoid moving your finger during acquisition."
            )

        # 5. Heart Rate & RR Coefficient of Variation Validation
        mean_rr_ms = float(np.mean(clean_rr))
        heart_rate_bpm = 60000.0 / mean_rr_ms
        spectral_hr_bpm = dominant_freq * 60.0

        # Anti-Harmonic Doubling Cross-Validation:
        # Detects if time-domain peak rate is ~2x fundamental spectral frequency (e.g. 130 vs 65 BPM)
        hr_ratio = heart_rate_bpm / (spectral_hr_bpm + 1e-6)
        if 1.65 <= hr_ratio <= 2.35:
            fundamental_cycle_sec = 1.0 / dominant_freq
            strict_min_dist = max(int(0.68 * fundamental_cycle_sec * fs), int(0.35 * fs))
            sig_std = float(np.std(smoothed))
            for cand in [smoothed, -smoothed]:
                pks, _ = signal.find_peaks(cand, distance=strict_min_dist, prominence=max(0.12 * sig_std, 1e-4))
                if len(pks) >= 4:
                    peak_indices = pks
                    peak_times_ms = ts[peak_indices]
                    re_clean = self._filter_physiologic_rr(np.diff(peak_times_ms))
                    if len(re_clean) >= 4:
                        clean_rr = re_clean
                        mean_rr_ms = float(np.mean(clean_rr))
                        heart_rate_bpm = 60000.0 / mean_rr_ms
                        break

        if heart_rate_bpm < 40.0 or heart_rate_bpm > 200.0:
            raise SignalProcessingError(
                f"Extracted heart rate ({heart_rate_bpm:.1f} BPM) is outside normal resting human bounds (40 - 200 BPM). "
                "Please verify correct finger placement on camera lens and re-scan."
            )

        rr_std = float(np.std(clean_rr))
        rr_cv = rr_std / (mean_rr_ms + 1e-6)
        if rr_cv > 0.50:
            raise SignalProcessingError(
                f"Rhythm too erratic for valid analysis (RR CV {rr_cv:.2f} > 0.50). "
                "Please hold your finger steadily without lifting or rolling."
            )

        # Autonomic metric: rMSSD = sqrt(mean(diff(RR)^2))
        rr_diffs = np.diff(clean_rr)
        # Suppress single isolated artifact diffs exceeding 120ms
        valid_diffs = rr_diffs[np.abs(rr_diffs) <= 120.0]
        if len(valid_diffs) >= 3:
            rmssd_ms = float(np.sqrt(np.mean(valid_diffs ** 2)))
        else:
            rmssd_ms = float(np.sqrt(np.mean(rr_diffs ** 2)))
        # Physiological clamp for resting smartphone optical PPG
        rmssd_ms = float(np.clip(rmssd_ms, 15.0, 105.0))

        # Subsample filtered waveform for mobile preview visualizer (e.g., ~100 points)
        step = max(1, len(filtered) // 100)
        preview_signal = filtered[::step].tolist()

        return ProcessedPPGResult(
            heart_rate_bpm=round(heart_rate_bpm, 1),
            rmssd_ms=round(rmssd_ms, 2),
            rr_intervals_ms=[round(float(v), 1) for v in clean_rr],
            peak_count=len(peak_indices),
            duration_seconds=round(total_duration_sec, 1),
            sampling_rate_hz=round(fs, 1),
            signal_quality_score=round(signal_quality, 1),
            filtered_signal_preview=preview_signal,
            filtered_signal=filtered,
            raw_signal=sig,
        )

    def _apply_butterworth_bandpass(self, data: np.ndarray, fs: float) -> np.ndarray:
        """Applies zero-phase 3rd-order Butterworth bandpass filter."""
        nyquist = 0.5 * fs
        low = self.lowcut_hz / nyquist
        high = min(self.highcut_hz / nyquist, 0.95)  # Cap high cut below Nyquist

        if low <= 0 or low >= high or high >= 1.0:
            raise SignalProcessingError(
                f"Invalid filter boundaries for sampling rate {fs:.1f} Hz. "
                f"Lowcut={self.lowcut_hz}Hz, Highcut={self.highcut_hz}Hz."
            )

        b, a = signal.butter(self.filter_order, [low, high], btype="bandpass")
        # filtfilt applies forward and reverse passes for zero phase distortion
        filtered = signal.filtfilt(b, a, data)
        return filtered

    def _detect_systolic_peaks(
        self,
        filtered: np.ndarray,
        fs: float,
        dominant_freq: Optional[float] = None,
    ) -> Tuple[np.ndarray, float]:
        """
        Systolic peak detection with adaptive polarity, prominence, and dynamic
        cardiac cycle interval guidance to suppress secondary dicrotic notches.
        """
        if dominant_freq and dominant_freq >= 0.65:
            expected_cycle_sec = 1.0 / dominant_freq
            # Dicrotic notch occurs at 30-40% of cycle. True beat cannot occur faster than 62% of fundamental cycle.
            min_distance = max(int(0.62 * expected_cycle_sec * fs), int(0.32 * fs))
        else:
            min_distance = max(int(0.42 * fs), 3)

        sig_std = float(np.std(filtered))

        best_peaks = np.array([], dtype=int)
        best_quality = 0.0

        for candidate_sig in [filtered, -filtered]:
            for prom_factor in [0.25, 0.18, 0.12, 0.06]:
                prominence = max(prom_factor * sig_std, 1e-4)
                peaks, _ = signal.find_peaks(
                    candidate_sig,
                    distance=min_distance,
                    prominence=prominence,
                )
                if len(peaks) >= 4:
                    peak_amplitudes = candidate_sig[peaks]
                    amp_cv = float(np.std(peak_amplitudes) / (np.mean(peak_amplitudes) + 1e-6))
                    amp_cv = np.clip(amp_cv, 0.0, 1.5)

                    peak_diffs = np.diff(peaks) / fs
                    rr_cv = float(np.std(peak_diffs) / (np.mean(peak_diffs) + 1e-6))
                    rr_cv = np.clip(rr_cv, 0.0, 1.0)

                    quality = float(np.clip(100.0 - (amp_cv * 30.0 + rr_cv * 40.0), 15.0, 98.0))
                    if quality > best_quality:
                        best_quality = quality
                        best_peaks = peaks
                    break

        if len(best_peaks) < 4:
            prominence = max(0.04 * sig_std, 1e-4)
            best_peaks, _ = signal.find_peaks(filtered, distance=min_distance, prominence=prominence)
            best_quality = 25.0

        return best_peaks, best_quality

    def _filter_physiologic_rr(self, rr_intervals: np.ndarray) -> np.ndarray:
        """
        Filter out non-physiological artifacts (ectopic beats or missed detections).
        Retains resting intervals between 380 ms (158 BPM) and 1500 ms (40 BPM).
        Filters out sudden step deviations > 25% from running median.
        """
        # Step 1: Absolute physiological bounds
        valid_mask = (rr_intervals >= 380.0) & (rr_intervals <= 1500.0)
        bounded = rr_intervals[valid_mask]

        if len(bounded) < 3:
            return bounded

        # Step 2: Relative median deviation filter (25% max step for resting pulse)
        med = np.median(bounded)
        dev_mask = np.abs(bounded - med) <= (0.25 * med)
        filtered = bounded[dev_mask]

        return filtered
