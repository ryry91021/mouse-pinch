<div align="center">
  <img src="assets/banner.png" alt="MousePinch" width="100%">
</div>

[![Release](https://img.shields.io/github/v/release/ryry91021/mouse-pinch)](https://github.com/ryry91021/mouse-pinch/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/ryry91021/mouse-pinch/total)](https://github.com/ryry91021/mouse-pinch/releases)
![macOS](https://img.shields.io/badge/macOS-14%2B-black?logo=apple)
![Architecture](https://img.shields.io/badge/architecture-arm64-blue)
![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange?logo=swift)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A free, native macOS menu bar application that extends the
Apple Magic Mouse with pinch-to-zoom and middle-click gestures.

Built with Swift, SwiftUI, CoreGraphics, and IOKit.

**[Download MousePinch](https://github.com/ryry91021/mouse-pinch/releases/latest)**

## Features

- Two-finger pinch-to-zoom
- One-finger double-tap middle-click
- Adjustable zoom sensitivity
- Magic Mouse battery monitoring
- Live connection status
- Automatic gesture activation and reconnection
- Persistent gesture preferences
- Lightweight menu bar interface

MousePinch is designed to complement existing native 
Magic Mouse gestures rather than replace them.

## Installation

1. Download the latest application ZIP from the repository's
   GitHub Releases page.
2. Extract `MousePinch.app`.
3. Move the application into your Applications folder.
4. Launch MousePinch.
5. Grant Accessibility permission when prompted.

MousePinch will appear in your macOS menu bar.

### Permissions

MousePinch requires Accessibility permission to generate
zoom and mouse-click events.

The application is currently distributed without Apple
notarization, so macOS may display a Gatekeeper warning.

## Usage

| Gesture | Action |
|---------|--------|
| Two-finger pinch | Zoom out |
| Two-finger spread | Zoom in |
| One-finger double-tap | Middle-click at cursor |
| Physical right-click | Native right-click |
| Two-finger double-tap | Native Mission Control |

Disable native Smart Zoom in your macOS mouse settings
to prevent conflicts with MousePinch's double-tap gesture.

Gesture preferences and zoom sensitivity can be adjusted
directly from the menu bar.

## Compatibility

Currently tested on Apple Silicon with a Magic Mouse 2
(Lightning).

The application targets macOS 14 or later, but compatibility
across all supported macOS versions and Magic Mouse models
has not yet been verified.

MousePinch uses Apple's private MultitouchSupport framework.
Future macOS updates may affect functionality.

## Architecture

| Component | Responsibility |
|-----------|----------------|
| MousePinchApp | SwiftUI menu bar interface and application lifecycle |
| MouseMonitor | Connection detection and battery monitoring |
| MultitouchListener | Native multitouch framework integration |
| GestureEngine | Touch event processing and gesture coordination |
| PinchRecognizer | Pinch detection and magnification calculations |
| DoubleTapRecognizer | Double-tap detection |
| EventEmitter | Synthetic macOS event generation |
| GestureSettings | Persistent gesture configuration |

## Building from Source

### Requirements

- macOS
- Swift
- Xcode Command Line Tools

### Build and Run

```bash
git clone https://github.com/YOUR_USERNAME/mouse-pinch.git
cd mouse-pinch
swift build
swift run mouse-pinch
```

### Build an Application Bundle

```bash
bash scripts/package.sh
open dist/MousePinch.app
```

The resulting application bundle is generated inside
the `dist/` directory.

## CI/CD

GitHub Actions automates build verification and release
distribution.

- Pushes and pull requests trigger compilation checks.
- Version tags trigger application packaging.
- Release artifacts are published to GitHub Releases.

## Roadmap

- [ ] Launch at login
- [ ] Custom application icon
- [ ] Additional configurable gestures
- [ ] Gesture recognition unit tests
- [ ] Expanded macOS and hardware compatibility

## Contributing

Bug reports, feature requests, and pull requests are welcome.

When reporting an issue, please include your macOS version,
Mac architecture, and Magic Mouse model.

## License

MIT License.

## Author

Ryan Davis

MousePinch is an independent project and is not affiliated
with Apple Inc.
