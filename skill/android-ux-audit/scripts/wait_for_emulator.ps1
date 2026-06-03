param(
  [int]$TimeoutSeconds = 120
)

$elapsed = 0
while ($elapsed -lt $TimeoutSeconds) {
  $booted = adb shell getprop sys.boot_completed 2>$null
  if ($booted -eq "1") {
    Write-Host "Emulator booted"
    exit 0
  }

  Start-Sleep -Seconds 2
  $elapsed += 2
  Write-Host "Waiting for emulator... ${elapsed}s"
}

Write-Error "Emulator did not boot within ${TimeoutSeconds}s"
exit 1
