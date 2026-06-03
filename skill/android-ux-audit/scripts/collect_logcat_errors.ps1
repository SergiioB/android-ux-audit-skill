param(
  [string]$OutputDir = "qa-screenshots",
  [string]$Name = "logcat-errors"
)

New-Item -ItemType Directory -Force $OutputDir | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$out = Join-Path $OutputDir "$Name-$timestamp.txt"

adb logcat -d -v time |
  Select-String -Pattern "FATAL EXCEPTION|AndroidRuntime|StrictMode|SQLiteException|FirebaseException|BillingClient|Exception|Error" -Context 0,3 |
  Out-File -Encoding UTF8 $out

Write-Host "Log errors: $out"
