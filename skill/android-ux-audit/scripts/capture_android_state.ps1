param(
  [string]$OutputDir = "qa-screenshots",
  [string]$Name = "screen"
)

New-Item -ItemType Directory -Force $OutputDir | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$imagePath = Join-Path $OutputDir "$Name-$timestamp.png"
$xmlPath = Join-Path $OutputDir "$Name-$timestamp.xml"

adb shell screencap -p /sdcard/current.png
adb pull /sdcard/current.png $imagePath | Out-Null

adb shell uiautomator dump /sdcard/window.xml 2>$null | Out-Null
adb pull /sdcard/window.xml $xmlPath 2>$null | Out-Null

Write-Host "Screenshot: $imagePath"
Write-Host "UI dump: $xmlPath"
