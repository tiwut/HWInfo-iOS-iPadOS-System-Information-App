# HWInfo - iOS/iPadOS System Information App

HWInfo is a premium, neon-themed system information app designed for iPadOS and iOS. It provides real-time telemetry and hardware specs of your Apple Silicon SoC and device hardware, packaged into a gorgeous glassmorphic dashboard interface.

---

## Features

* **CPU & SoC details**: Average load history graph, real-time per-core load gauges, technical chip specs (Cores, GPU cores, architecture, process technology).
* **Memory (RAM)**: Visual circular gauge illustrating RAM usage breakdown (Active, Wired/System, Compressed, Inactive, Free).
* **Storage Capacity**: APFS partition mounts details, total space, and free capacity progress meters.
* **Network Speeds**: Interfaces listings (IPv4/IPv6, WiFi vs. Cellular), active interfaces bytes counters, and upload/download bandwidth trackers.
* **Power Management**: Animated battery health/percentage cell, charging state flags, and thermal throttling state alerts.
* **Telemetry & Sensors**: Display stats (120Hz ProMotion refresh check, pixel layout) and real-time CoreMotion vectors (accelerometer, gyroscope, magnetometer, barometric pressure).

---

## Structure

```
hw-info/
├── Source/
│   ├── App.swift                # App shell (NavigationSplitView sidebar)
│   ├── Theme.swift              # Obsidian design system (GlassCards, Sparklines)
│   ├── SystemInfoHelper.swift   # Low-level Darwin/Mach query logic
│   └── Views/
│       ├── DashboardView.swift  # Summary dashboard widgets
│       ├── CPUView.swift        # Per-core utilization
│       ├── MemoryView.swift     # RAM breakdown page
│       ├── StorageView.swift    # File system stats
│       ├── NetworkView.swift    # Network interfaces details
│       ├── BatteryView.swift    # Thermal constraints & charging cell
│       └── SensorsView.swift    # CoreMotion vectors & display info
├── Resources/
│   ├── Info.plist               # App permissions & properties
│   └── AppIcon*.png             # primary application icon assets
├── Makefile                     # Build targets wrapper
├── build.sh                     # Standalone compiler and package script
└── generate_xcodeproj.py        # Python project generator
```

---

## Building and Packaging

### Requirements
* A macOS computer with Xcode installed.

### Option 1: Using the Bash Script / Makefile (Command-Line IPA)
To compile the app and bundle it as a sideloadable `.ipa` directly from your terminal:

```bash
# Build the .ipa package
./build.sh build
# Or simply:
make ipa

# Clean build folders and output packages
./build.sh clean
# Or simply:
make clean

# Generate/Restore the Xcode project directory
make xcodeproj
```

The compiled package will be generated at `./HWInfo.ipa`.

### Option 2: Sideloading via Xcode IDE
1. Run `make xcodeproj` in the terminal to ensure `HWInfo.xcodeproj` is fully generated.
2. Open `HWInfo.xcodeproj` in Xcode.
3. Connect your iPad to your Mac via USB.
4. Select your connected iPad as the run target in the top bar.
5. Under **Target Settings** > **Signing & Capabilities**, select your **Team** (Apple Developer ID) and ensure a unique **Bundle Identifier** is set.
6. Press the **Play (Run)** button (`Cmd + R`) to compile and deploy.

---

## Deployment & Sideloading Guide

If you build the standalone `HWInfo.ipa` using the CLI toolchain, install it using **AltStore**, **SideStore**, or **Sideloadly**:

1. Transfer `HWInfo.ipa` to your iPad (e.g. via AirDrop or iCloud Drive).
2. Open AltStore/SideStore on your iPad, tap the **+** button under **My Apps**, and choose `HWInfo.ipa`.
3. Enter your Apple ID to sign and install the application.

### Important: Developer Settings on iPadOS 16+
Sideloaded apps require you to activate Apple's developer protections before they can launch:
1. **Enable Developer Mode**: Go to **Settings > Privacy & Security > Developer Mode**, turn it on, and restart your iPad. Tap **Turn On** after rebooting.
2. **Trust Developer Certificate**: Go to **Settings > General > VPN & Device Management**, tap your Apple ID under "Developer App", and choose **Trust**.
