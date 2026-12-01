# PaleLamp

PaleLamp is an iOS application built with SwiftUI. It brings a system-style control panel into a single app: live logs, adjustable parameters, a browsable file list, module launchers, boot flags, and a large set of appearance and layout options.

The app is generated with XcodeGen and built for iOS 16.0 and later.

## Features

### Home

- Startup and activity log with color-coded messages
- Respring action
- Quick access to Settings from the header
- Optional visibility for the log and action panels

### Tweaks

- System sliders: animation speed, UI blur intensity, corner radius
- System overrides: iOS upgrade/downgrade, Apple Intelligence bypass, 5G toggle, Dynamic Island
- Device profile selectors for iOS version and device model

### File Browser

- Generates a random set of files and folders on each refresh
- Search across file names and paths
- File details sheet with path, size, type, and modification date
- One-tap refresh button

### Advanced

- Performance controls: performance mode, battery saver, GPU boost, refresh rate, profile
- Display and audio: brightness, volume boost, True Tone, Home Bar, spatial audio
- Connectivity: Wi-Fi and Bluetooth boost
- System: screen recording and low power mode

### Exploits

- A catalogue of modules such as Kernel Patch, Sandbox Escape, PAC Bypass, AMFI Override, Root Bridge, and Flow Bypass
- Run buttons with status indicators and entries written to the Home log

### Flags

- Boot-argument toggles for task allow, code signing, AMFI, and task-for-PID
- Custom flag entry with add and remove controls
- Generate Set action for a quick group of arguments
- Live list of active flags

### Settings

Appearance:

- Theme: Dark, OLED Black, Graphite, Midnight
- Accent color: Orange, Blue, Green, Pink, Purple, Red, Yellow
- Text size: Compact, Standard, Large, Extra Large
- Title style: Default, Rounded, Monospaced
- Header size (24 to 40 pt)
- Header offset (0 to 120 pt) moves the title and all following content down the page
- Card corner radius, compact cards, haptic feedback

Visibility:

- Show or hide the log and respring panels
- Show or hide the Tweaks, File Browser, Advanced, Exploits, and Flags tabs

Other:

- Debug mode with extra build information
- Restore Defaults
- Device, iOS version, engine, and version information

All preferences persist with UserDefaults through @AppStorage.

## App icon

The app uses the PaleLamp flame and lamp artwork as its AppIcon asset. The icon is stored as base64 text in Assets/icon.b64 and decoded into Resources/Assets.xcassets/AppIcon.appiconset/icon.png during the build step.

## Project structure

    App/
  App.swift              App entry point, views, manager, and UI components
  Respring.swift         Global respring helper
Resources/
  Assets.xcassets/
    AppIcon.appiconset/  App icon asset catalog
Assets/
  icon.b64               Base64-encoded app icon
.github/workflows/
  main.yml               Build IPA workflow
project.yml              XcodeGen project definition

## Building locally

Requirements: macOS, Xcode, XcodeGen.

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

.github/workflows/main.yml runs on every push to main and on manual dispatch. It:

1. Checks out the repository and selects Xcode
2. Installs XcodeGen and generates the project
3. Decodes the app icon into the asset catalog
4. Builds the app for iOS without code signing
5. Packages the result as PaleLamp.ipa and uploads it as the PaleLamp-IPA artifact

## Version

Current version: 0.2.1 (build 1). Bundle identifier: com.VsakTech.PaleLamp.
