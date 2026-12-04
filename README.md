# PaleLamp

<p align="center">
  <img src="docs/icon.svg" alt="PaleLamp icon" width="180" />
</p>

<p align="center">
  <strong>PaleLamp</strong> — a SwiftUI control panel for iOS, built with XcodeGen and shipped as an IPA by GitHub Actions.
</p>

---

## Overview

PaleLamp puts a full system-style toolkit inside one iOS app. It combines live logging, parameter tuning, a random file browser, module launchers, boot-argument editing, and deep appearance customization. Every preference persists between launches with `@AppStorage` / `UserDefaults`.

The app targets **iOS 16.0+**, uses Swift 5, and is generated from `project.yml`.

<details>
<summary><strong>Table of contents</strong></summary>

- [Features](#features)
- [Icon and builds](#icon-and-builds)
- [Quick start](#quick-start)
- [Building](#building)
- [Continuous integration](#continuous-integration)
- [Settings reference](#settings-reference)
- [Project layout](#project-layout)
- [Roadmap](#roadmap)

</details>

## Features

<details open>
<summary><strong>Home</strong> — session, logs and quick actions</summary>

- Live session uptime counter
- Metrics card: log count, active tab, uptime
- Quick-action grid jumping to Tweaks, Files, Exploits and Flags
- Searchable log console with color-coded messages
- Clear and Copy log actions
- Respring action with optional haptic feedback

</details>

<details>
<summary><strong>Tweaks</strong> — parameters and presets</summary>

- Presets: Balanced, Pro, Compact, plus Randomize and Reset
- Nine sliders: animation speed, blur, corner radius, brightness, font scale, haptics, volume step, animation curve, opacity
- Eleven overrides including upgrade/downgrade, Apple Intelligence bypass, 5G, Dynamic Island, Reduce Motion, Dark Mode Lock, Disable Gestures, Force Rotate, Hide Battery and Show Touches
- Device profile selectors for iOS version and device model
- Live preview of the current animation and display values

</details>

<details>
<summary><strong>File Browser</strong> — generated, searchable file system</summary>

- Generates 10–18 random files and folders per refresh
- Sort by name, size or date; filter by files or folders
- Full-text search across names and paths
- Add a random file, refresh, rename and delete entries
- Detail sheet with path, size, type, modification date and edit controls

</details>

<details>
<summary><strong>Advanced</strong> — modules and profiles</summary>

- Profiles: Power Saver, Balanced, Performance, plus Reset Advanced
- Active-module counter
- Performance controls including CPU limit, screen timeout and cache size
- Display/audio controls including silent mode and orientation lock
- Connectivity controls including airplane mode, hotspot and NFC
- System switches for screen recording, low power mode and flashlight

</details>

<details>
<summary><strong>Exploits</strong> — module catalogue</summary>

- Eleven modules including Kernel Patch, Sandbox Escape, PAC Bypass, AMFI Override, Root Bridge, Flow Bypass, Kernel R/W, Entitlements Fix, dyld Shared Cache, Task Swap and Seatbelt Profile
- Search modules by name or description
- Run, Stop, Run All and Reset controls
- Loaded/available counters and log integration

</details>

<details>
<summary><strong>Flags</strong> — boot arguments</summary>

- Nine built-in flags and unlimited custom flags
- Presets: Default, Developer, Debug
- Copy the active argument string to the clipboard
- Clear All, Generate Set, add/remove custom flags
- Live active-flag list with counters

</details>

<details>
<summary><strong>Settings</strong> — customization</summary>

- Themes: Dark, OLED Black, Graphite, Midnight, Ocean, Forest, Sunset, Neon, Rose
- Eleven accent colors, four text sizes, three title styles, four title weights
- Header size (24–40 pt) and header offset (0–120 pt)
- Card corner radius, borders with adjustable width, shadows, compact cards and haptic feedback
- App icon picker: Default, White, Sun, Blue, Purple and Red
- Visibility switches for Home panels and every tab
- Debug mode, Restore Defaults and device information

</details>

## Icon and builds

The app icon is the PaleLamp flame and lamp artwork:

![PaleLamp icon](docs/icon.svg)

Six icon variants ship with the app. Open Settings → App Icon to switch between Default, White, Sun, Blue, Purple and Red at runtime. Builds are packaged as `PaleLamp.ipa` and uploaded by the workflow as the `PaleLamp-IPA` artifact on every successful push.

## Quick start

1. Open the app and use the gear button to tune appearance and tab visibility.
2. Use the Home quick-action grid to jump between tabs.
3. Pick a Tweaks or Advanced preset, then fine-tune individual controls.
4. In File Browser, refresh to generate a new file set; tap a row to rename or delete it.
5. In Exploits, run modules and watch the Home log for entries.
6. In Flags, choose a preset or add your own arguments, then copy them.
7. In Settings, try a new theme and switch the app icon.

## Building

Requirements: macOS, Xcode, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

    brew install xcodegen
    xcodegen generate
    open PaleLamp.xcodeproj

Command-line build:

    xcodebuild \
      -project PaleLamp.xcodeproj \
      -scheme FakeJailbreak \
      -configuration Release \
      -sdk iphoneos \
      -destination "generic/platform=iOS" \
      -derivedDataPath build \
      GENERATE_INFOPLIST_FILE=YES \
      CODE_SIGNING_ALLOWED=NO

## Continuous integration

`.github/workflows/main.yml` runs on push to `main` and on manual dispatch. It checks out the source, selects Xcode, installs XcodeGen, decodes the app icon into the asset catalog, generates the project, builds without code signing, packages `PaleLamp.ipa`, and uploads the `PaleLamp-IPA` artifact.

## Settings reference

| Group | Keys |
| --- | --- |
| Appearance | `settings_theme`, `settings_accent`, `settings_textSize`, `settings_titleDesign`, `settings_headerSize`, `settings_headerOffset`, `settings_cardRadius`, `settings_compactCards`, `settings_haptics` |
| Visibility | `settings_showLogs`, `settings_showRespring`, `settings_showTweaks`, `settings_showFiles`, `settings_showAdvanced`, `settings_showExploits`, `settings_showFlags` |
| Tweaks | `tweak_*` |
| Advanced | `adv_*` |
| Exploits | in-memory module statuses |
| Flags | `flag_*` |

## Project layout

    App/
  App.swift              App entry point, all views, manager and UI components
  Respring.swift         Global respring helper
Resources/
  Assets.xcassets/       AppIcon plus five alternate app icon sets
Assets/
  icon.b64               Base64-encoded default icon
  icons/                 Base64-encoded alternate icons
docs/
  icon.svg               Icon shown in this README
.github/workflows/
  main.yml               Build IPA workflow
project.yml              XcodeGen project definition

## Roadmap

- Export and import of complete preference sets
- More module and flag presets
- Additional file operations in the browser
- Localization and accessibility polish
- Per-icon theme presets

## Version

Current version: **0.2.1** (build 1). Bundle identifier: `com.VsakTech.PaleLamp`.
