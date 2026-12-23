<div align="center">
  <img src="assets/orbitstudio-icon.png" alt="OrbitStudio orbital glow icon" width="144" />
  <h1>OrbitStudio</h1>
  <p><strong>A beautiful native macOS command centre built with SwiftUI.</strong></p>
  <p>Bring app launching, a private quick note, focus timing, and a compact Mac overview into one dark, polished dashboard.</p>
</div>

![OrbitStudio overview showing the dashboard, launch tiles, system information, and quick note](assets/orbitstudio-overview.png)

## Features

- **Overview dashboard** with a greeting, system uptime, physical memory, macOS version, and quick app tiles.
- **Launchpad** with shortcuts for common macOS apps, including Safari, Music, Terminal, Finder, Xcode, System Settings, and Activity Monitor.
- **Quick Launch** sheet with a text filter for the built-in app list.
- **Focus timer** with a 25-minute countdown, pause, and reset controls.
- **Quick Note** that auto-saves locally through `UserDefaults` on the Mac.
- **Native SwiftUI interface** using Apple frameworks. The package declares no third-party dependencies.

## Download and install

Download **OrbitStudio-1.0.0-macOS.dmg** from the [v1.0.0 release](../../releases/tag/v1.0.0). Open the disk image and drag `OrbitStudio.app` to Applications.

The supplied release image is ad hoc signed and is not notarized with Apple Developer ID. macOS may ask you to approve opening it in Privacy & Security. Review the source and only install software you trust.

## Build from source

### Requirements

- macOS 14 or later
- Swift 5.9 or later
- Xcode or Xcode Command Line Tools

### Run the Swift package

```sh
swift run
```

### Build a macOS app and disk image

```sh
./build-dmg.sh
```

The script runs a release Swift build, assembles `Orbit.app`, signs it ad hoc, and creates `dist/Orbit-1.0.0-macOS.dmg`. It requires macOS tools including `hdiutil` and `codesign`. The build script does not notarize the app.

## Project layout

```text
Package.swift                         Swift package manifest
Sources/OrbitStudio/OrbitStudioApp.swift  App entry point and window setup
Sources/OrbitStudio/DashboardView.swift   Dashboard UI and timer model
assets/orbitstudio-icon.png              Supplied OrbitStudio brand icon
assets/orbitstudio-overview.png          Supplied application screenshot
build-dmg.sh                              macOS app and DMG packaging script
```

## System requirements

The package declares macOS 14 as its minimum deployment target. The supplied DMG is a macOS app disk image. The source package uses SwiftUI, AppKit, and Charts from Apple frameworks; there are no package dependencies to fetch.

## Known limitations

- The app launch lists are fixed in source; there is no in-app custom app management.
- The focus timer is a single 25-minute countdown. A break timer is not implemented.
- The architecture label in the dashboard is currently hard-coded to “Apple silicon.”
- The release app is ad hoc signed and not Apple notarized.
- No automated test target is included in the supplied source archive.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for local build guidance and contribution expectations.

## Credits and acknowledgements

OrbitStudio is built with SwiftUI and Apple’s macOS frameworks. The OrbitStudio icon and dashboard screenshot were supplied for this project.

## License

OrbitStudio is available under the MIT License. See [LICENSE](LICENSE).
