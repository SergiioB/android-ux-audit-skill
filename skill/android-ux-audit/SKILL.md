---
name: android-ux-audit
description: Autonomous Android emulator UX auditing for local apps. Use when Codex should build and install an Android app, open or reuse an emulator, navigate through screens/dialogs/forms, capture screenshots, analyze UX visually, inspect runtime logs, map issues back to source files, and produce a detailed code-referenced improvement report.
---

# Android UX Audit

Use this skill for emulator-based UX QA of Android apps. Prefer visual screenshot analysis over raw UI dumps. Treat screenshots and logs as sensitive.

## Inputs to discover first

- project root
- build command
- APK path
- package name
- main Activity
- AVD name
- whether app data should be cleared
- whether the user will log in manually
- project privacy rules

Read `AGENTS.md` or equivalent first if present. Read feature maps or architecture notes before broad code search.

## Runtime workflow

1. Build the APK.
2. Start or reuse a visible emulator unless the user asks for headless.
3. Wait for boot.
4. Install APK.
5. Clear app data only when testing onboarding or when requested.
6. Launch the main Activity.
7. Capture the current screen.
8. Analyze the screenshot visually.
9. Navigate by tapping, swiping, typing, and pressing Back.
10. Capture after every important state.
11. Check logcat for crashes/errors.
12. Search the codebase for responsible files.
13. Produce a Markdown report with evidence, priorities, and source references.

## Commands

List AVDs:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -list-avds
```

Start visible emulator:

```powershell
Start-Process -FilePath "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" `
  -ArgumentList @('-avd','<AVD_NAME>','-gpu','swiftshader_indirect','-no-snapshot','-no-boot-anim')
```

Wait for boot:

```powershell
adb devices -l
adb shell getprop sys.boot_completed
```

Install and launch:

```powershell
adb install -r <APK_PATH>
adb logcat -c
adb shell am start -n <PACKAGE_NAME>/<MAIN_ACTIVITY>
adb shell dumpsys window | Select-String -Pattern 'mCurrentFocus|mFocusedApp'
```

Fresh onboarding:

```powershell
adb shell pm clear <PACKAGE_NAME>
```

Capture screenshot:

```powershell
New-Item -ItemType Directory -Force qa-screenshots | Out-Null
adb shell screencap -p /sdcard/current.png
adb pull /sdcard/current.png qa-screenshots/<id>-<description>.png
```

Optional UI dump only for coordinates/accessibility:

```powershell
adb shell uiautomator dump /sdcard/window.xml
adb pull /sdcard/window.xml qa-screenshots/<id>-window.xml
```

Navigation:

```powershell
adb shell input tap <x> <y>
adb shell input swipe <x1> <y1> <x2> <y2> <duration_ms>
adb shell input keyevent 4
```

Log check:

```powershell
adb logcat -d -v time | Select-String -Pattern 'FATAL EXCEPTION|AndroidRuntime|StrictMode|SQLiteException|FirebaseException|BillingClient|Exception|Error' -Context 0,3
```

## Coverage checklist

- first launch / onboarding
- login or manual authenticated state
- all bottom/top navigation destinations
- settings/profile/account/legal screens
- FABs and overflow menus
- dialogs and bottom sheets
- create/edit/delete flows
- forms and validation states
- empty states and error states
- external intents
- back navigation
- dark mode/accessibility when relevant
- runtime logs

## Visual analysis rules

For each screenshot, record:

- what works
- what is confusing
- hidden/truncated/overlapped content
- incorrect format/localization
- risky defaults
- missing feedback
- privacy concerns
- expected user action vs actual result
- likely severity

Do not paste raw XML into the user-facing report unless needed. Use XML to find coordinates only.

## Code mapping

After identifying a visual issue, search likely files:

- screen composables
- dialogs/sheets
- string resources
- ViewModels
- domain rules/engines
- models
- repositories
- formatters

Example search:

```powershell
Get-ChildItem app\src\main\java, app\src\main\res -Recurse -File -Include *.kt,*.xml |
  Select-String -Pattern '<visible text or symbol>'
```

Report each finding with likely source files and approximate lines when possible.

## Report requirements

Use priorities:

- P0: crash, data loss, broken core flow, severe trust issue
- P1: major UX issue in primary flow
- P2: localization, clarity, layout, accessibility, validation gaps
- P3: polish or enhancement

Include:

1. executive summary
2. environment
3. coverage
4. top findings
5. per-screen analysis
6. per-dialog analysis
7. runtime logs
8. source references
9. implementation plan
10. verification checklist
11. screenshot evidence list

Use `references/report-template.md` if a template is useful.

## Privacy rules

Never publish unredacted sensitive data. Redact or avoid committing:

- emails and names
- profile photos
- VINs and license plates
- notes, receipts, purchase URLs
- API keys, tokens, keystores, Firebase files
- production logs
- precise location data

## Final response

Tell the user:

- report path
- screenshots captured
- whether crashes were found
- top recommended fixes
- next implementation slice
