# Runs Model Training on WESAD dataset directly
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
& "$PSScriptRoot\run.ps1" train $Args
