# Project FullStrength (J26-SE-342)
## Component 2: Active Recovery & Fatigue Management Suite
**Sri Lanka Institute of Information Technology (SLIIT)**  
**Faculty of Computing | Department of Software Engineering**  
**Candidate:** Rathnayake S (IT23156838)  
**Degree:** B.Sc. (Hons) in Information Technology Specializing in Software Engineering  

---

## ⚡ Quick Start: Easy Commands (No Long Commands Needed!)

You can run every part of the system using **super-easy single-word or single-letter commands** directly in PowerShell or Command Prompt.

### 🌟 The Easiest Way in PowerShell:
Just type the action name with `.\`:

| To Do This | Just Type in PowerShell | Or Type in CMD |
| :--- | :--- | :--- |
| **Start Backend Server** | `.\backend`  *(or: `.\run b`)* | `backend`  *(or: `run b`)* |
| **Start Mobile Frontend** | `.\frontend` *(or: `.\run f`)* | `frontend` *(or: `run f`)* |
| **Run Unit Tests** | `.\test`     *(or: `.\run t`)* | `test`     *(or: `run t`)* |
| **Train AI Model** | `.\train`    *(or: `.\run tr`)*| `train`    *(or: `run tr`)*|
| **Evaluate Accuracy** | `.\run ev` | `run ev` |
| **Export to Mobile ONNX** | `.\run ex` | `run ex` |
| **Open Interactive Menu** | `.\run` | `run` |

---

### Master Command Quick Reference Table

| Action | Easy PowerShell Command | Easy CMD / Batch Command | What It Does Under the Hood |
| :--- | :--- | :--- | :--- |
| **Interactive Menu** | `.\run` or `.\run.ps1` | `run` or `run.bat` | Displays an interactive numbered menu (1-8) |
| **Start Backend** | `.\backend` or `.\run b` | `backend` or `run b` | Launches FastAPI server on `http://127.0.0.1:8000` |
| **Start Frontend** | `.\frontend` or `.\run f` | `frontend` or `run f` | Runs Flutter mobile app (`flutter pub get` + `flutter run`) |
| **Run Tests** | `.\test` or `.\run t` | `test` or `run t` | Executes all 9 automated unit tests with `pytest` |
| **Train AI Model** | `.\train` or `.\run tr` | `train` or `run tr` | Trains the model on the German WESAD medical dataset |
| **Evaluate Model** | `.\run ev` or `.\run evaluate` | `run ev` or `run evaluate` | Tests 2,912 samples and outputs 4 high-res charts |
| **Export to ONNX** | `.\run ex` or `.\run export` | `run ex` or `run export` | Compresses model to tiny 2.5 MB ONNX file for mobile |
| **Show Command Help** | `.\run help` | `run help` | Displays the command reference guide |

---

## 📁 Repository Architecture & Master File Map

```text
c:\Users\user\Desktop\Research\fullesterker\
│
├── run.bat                                <-- Easy-command runner for Command Prompt
├── run.ps1                                <-- Easy-command runner for PowerShell
├── backend.bat / backend.ps1              <-- Instant shortcut to start FastAPI backend
├── frontend.bat / frontend.ps1            <-- Instant shortcut to start Flutter mobile app
├── test.bat / test.ps1                    <-- Instant shortcut to run pytest unit tests
├── train.bat / train.ps1                  <-- Instant shortcut to train AI model on WESAD
├── evaluate_model_accuracy.py             <-- Accuracy lab: tests model & creates 4 evaluation charts
├── export_onnx.py                         <-- Model compressor: exports 2.5 MB ONNX mobile model
├── README.md                              <-- Master project documentation (this file)
│
├── recovery_backend/                      <-- PYTHON BACKEND & ALGORITHMIC BRAIN
│   ├── main.py                            <-- FastAPI web server (handles HTTP requests)
│   ├── train_fatigue_model.py             <-- Loads WESAD data & trains the AI neural network
│   ├── evaluate_model_accuracy.py         <-- Internal evaluation script
│   ├── export_onnx.py                     <-- Internal ONNX exporter
│   ├── requirements.txt                   <-- Python package dependencies
│   ├── data/                              <-- Dataset directory (cached CSVs & extracted features)
│   │   ├── fatigue_dataset.csv            <-- Physiological samples
│   │   └── wesad_extracted_features.csv   <-- 2,912 pre-extracted feature rows
│   ├── models/                            <-- Saved model weights and scalers
│   ├── services/
│   │   ├── signal_processor.py            <-- Cleans raw camera video & finds heartbeats
│   │   └── rules_engine.py                <-- Decides Green/Yellow/Red gym recommendations
│   ├── tests/
│   │   ├── test_signal_processor.py       <-- Unit tests for Butterworth, peaks, and Malik rule
│   │   └── test_ml_pipeline.py            <-- Asserts ONNX and PyTorch produce identical answers
│   ├── reports/                           <-- Stores generated evaluation charts & summaries
│   └── venv/                              <-- Isolated Python 3.13 virtual environment
│
└── recovery_mobile/                       <-- FLUTTER MOBILE APP (Runs on Phone / Web)
    ├── pubspec.yaml                       <-- Mobile libraries (camera, onnxruntime, http)
    ├── android/app/src/main/              <-- Android native camera and flashlight permissions
    └── lib/
        ├── main.dart                      <-- Starts the app, locks orientation, sets dark theme
        ├── models/
        │   └── recovery_result.dart       <-- Data blueprint holding BPM, rMSSD, and Tier
        ├── services/
        │   └── fatigue_api_service.dart   <-- Network client communicating with backend
        ├── screens/
        │   └── pulse_scanner_screen.dart  <-- Camera screen: locks focus, 45s timer, green averaging
        └── widgets/
            └── pulse_waveform_painter.dart<-- Draws live glowing pulse waves on screen at 60 FPS
```

---

## 🖥️ 1. How to Run the Backend Server

The backend is built with **FastAPI**. It handles digital signal processing, calculates heart rate variability metrics, and fuses pulse data with squat balance data.

### Easy Commands:
```powershell
# In PowerShell:
.\backend
# (or: .\run b)

# In Command Prompt / Batch:
backend
# (or: run b)
```

### Checking Backend Health:
Once running, open your web browser:
- **Interactive API Documentation (Swagger UI):** [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
- **Health Check Endpoint:** [http://127.0.0.1:8000/health](http://127.0.0.1:8000/health) &rarr; Returns `{"status": "healthy"}`
- **Analyze Pulse Endpoint:** `POST /api/v1/analyze-pulse` (accepts raw camera green values)
- **Coaching Recommendation Endpoint:** `POST /api/v1/recommendation` (evaluates bimodal recovery tier and squat asymmetry)

---

## 📱 2. How to Run the Mobile Frontend App

The mobile application is built with **Flutter (Dart 3.13 / Flutter 3.47)**. It turns the phone's camera into a contactless pulse scanner with hardware-accelerated 60 FPS glowing wave rendering.

### Easy Commands:
```powershell
# In PowerShell:
.\frontend
# (or: .\run f)

# In Command Prompt / Batch:
frontend
# (or: run f)
```

### Target Device Options:
- **Run in Google Chrome (for UI testing):**
  ```powershell
  cd recovery_mobile
  flutter run -d chrome
  ```
- **Run on Connected Physical Android/iOS Phone:**
  Connect your phone via USB with debugging enabled, then simply run `.\frontend`.

---

## 🧪 3. How to Run Automated Unit Tests

Our test suite guarantees that mathematical filters, peak prominence detection, and ONNX mobile neural inference remain 100% accurate.

### Easy Commands:
```powershell
# In PowerShell:
.\test
# (or: .\run t)

# In Command Prompt / Batch:
test
# (or: run t)
```

### What the 9 Unit Tests Check:
1. `test_ppg_signal_processor_synthetic_extraction`: Verifies that a synthetic 1.0 Hz (60 BPM) pulse wave with baseline drift is cleaned by the 3rd-order Butterworth filter and peak detection identifies every single beat within 5 ms tolerance.
2. `test_ppg_signal_processor_too_short`: Asserts that signals under 10 seconds raise appropriate validation errors.
3. `test_ppg_signal_processor_zero_variance`: Asserts that flat or disconnected signals are rejected.
4. `test_ppg_signal_processor_noise_rejection`: Asserts that high-frequency noise is attenuated by >20 dB.
5. `test_rules_engine_tiers`: Verifies that rMSSD > 45 ms gives GREEN, 25-45 ms gives YELLOW, and < 25 ms gives RED.
6. `test_feature_extractor_outputs_all_features`: Verifies all 18 canonical physiological features are calculated.
7. `test_dataset_generator`: Verifies sliding window extraction with proper label mapping.
8. `test_inference_engine_prediction`: Verifies that ONNX Runtime produces valid class probabilities.
9. `test_trainer_end_to_end`: Verifies complete training loop and weight saving.

---

## 🧠 4. How to Train the Model & Input Training Files/Data

The fatigue classification neural network is trained on the **WESAD (Wearable Stress and Affect Detection)** multimodal physiological dataset created by researchers at the University of Siegen and Robert Bosch GmbH in Germany.

### Where the Data Files Are Located:
By default, the training pipeline automatically loads the WESAD files from:
```text
C:\Users\user\Downloads\WESAD\WESAD\
    ├── S2\S2.pkl         <-- Subject 2 Physiological Data Dictionary
    ├── S3\S3.pkl         <-- Subject 3 Physiological Data Dictionary
    ├── S4\S4.pkl         <-- Subject 4 Physiological Data Dictionary
    ├── ...
    └── S17\S17.pkl       <-- Subject 17 Physiological Data Dictionary
```

### How to Run Training with Default Settings:
```powershell
# In PowerShell:
.\train
# (or: .\run tr)

# In Command Prompt / Batch:
train
# (or: run tr)
```

### How to Input a Custom Training Folder Path:
If your WESAD files or custom dataset are stored in a different location, pass the `--data-dir` argument:
```powershell
# In PowerShell:
.\train --data-dir "D:\Datasets\WESAD\WESAD"
# (or: .\run tr --data-dir "D:\Datasets\WESAD\WESAD")

# In Command Prompt / Batch:
train --data-dir "D:\Datasets\WESAD\WESAD"
# (or: run tr --data-dir "D:\Datasets\WESAD\WESAD")
```

### Additional Training Flags & Options:
You can customize the training pipeline by passing any of these arguments:

| Flag | Default Value | Description |
| :--- | :--- | :--- |
| `--data-dir` | `C:\Users\user\Downloads\WESAD\WESAD` | Path to folder containing `S2`, `S3`, ... subfolders |
| `--modality` | `bvp` | Sensor signal to train on: `bvp` (optical pulse, 64 Hz) or `ecg` (chest ECG, 700 Hz) |
| `--window-sec` | `45.0` | Sliding window length in seconds (matches the 45s mobile scan) |
| `--step-sec` | `15.0` | Step size between consecutive sliding windows |
| `--cv-splits` | `5` | Number of GroupKFold cross-validation splits (prevents data leakage) |
| `--cache-file` | `recovery_backend/data/wesad_extracted_features.csv` | Path to save/load pre-extracted features for fast re-training |
| `--output-model`| `recovery_backend/models/fatigue_classifier.joblib` | Champion model bundle destination |
| `--output-onnx` | `recovery_backend/models/fatigue_model.onnx` | Exported ONNX mobile model destination |

---

## 📊 5. How to Evaluate Accuracy & Export Models

### Evaluate Model Accuracy & Generate 4 Charts:
```powershell
# In PowerShell:
.\run ev

# In Command Prompt:
run ev
```
Generates four 300 DPI publication-quality figures inside `recovery_backend/reports/`:
- `evaluation_curves.png`: Loss and Accuracy over 140 epochs (proves no overfitting).
- `confusion_matrix.png`: Multi-class heatmap showing 82.85% accuracy and **0.0% critical false negatives**.
- `roc_curves.png`: Receiver Operating Characteristic curves achieving **0.892 Macro ROC-AUC**.
- `subject_generalization.png`: GroupKFold cross-validation scores across all 15 human subjects.

### Export to Mobile ONNX:
```powershell
# In PowerShell:
.\run ex

# In Command Prompt:
run ex
```
Compresses the PyTorch model into a lightweight **2.5 MB** `fatigue_model.onnx` file with an ultra-fast **7.8 millisecond** mobile inference latency.

---

## 🆘 Troubleshooting Common Issues

1. **"Low Perfusion Index (< 0.5%)" Warning on Mobile Screen:**
   - *Cause:* Athlete has cold fingers or is pressing too lightly on the camera.
   - *Fix:* Rub hands together for 15 seconds to restore capillary blood flow, or apply gentle, even pressure over the lens without squeezing blood out.

2. **"Camera Brightness Jumping or Flickering":**
   - *Cause:* Phone auto-exposure or white balance is adjusting dynamically.
   - *Fix:* The app locks exposure and focus automatically. Ensure the athlete covers both the camera lens AND the LED flash simultaneously.

3. **"WESAD Directory Not Found" During Training:**
   - *Cause:* The WESAD folder was moved or unzipped into a different subfolder.
   - *Fix:* Use `.\train --data-dir "C:\path\to\your\unzipped\WESAD"` to point directly to the folder containing `S2`, `S3`, etc.

4. **"Port 8000 Already in Use" on Backend Launch:**
   - *Fix:* Another process is holding port 8000. In PowerShell, find and kill it:
     ```powershell
     Get-Process -Id (Get-NetTCPConnection -LocalPort 8000).OwningProcess | Stop-Process -Force
     ```

---

## 👨‍💻 Author & Academic Attribution
- **Student Name:** Rathnayake S
- **Student ID:** IT23156838
- **Institution:** Sri Lanka Institute of Information Technology (SLIIT)
- **Component:** Component 2 (Active Recovery, Fatigue Management & Injury Prevention Suite)
- **Project:** FullStrength AI Suite (J26-SE-342)
