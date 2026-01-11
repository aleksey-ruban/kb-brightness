
# Keyboard Brightness CLI

[![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange.svg?style=flat)](https://swift.org)
[![macOS 12+](https://img.shields.io/badge/macOS-12%2B-blue.svg?style=flat)](https://developer.apple.com/macos/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A lightweight macOS command-line utility to control keyboard backlight brightness on MacBooks with backlit keyboards. Supports getting current brightness, setting specific values, and smooth pulsing effects.

## ✨ Features

- **Get current brightness** - Retrieve current keyboard backlight level (0.0 - 1.0)
- **Set brightness** - Set specific brightness value with precision
- **Pulse effect** - Smooth breathing/pulsing animation with customizable cycle duration
- **Signal handling** - Gracefully stops pulse on Ctrl+C and restores auto-brightness
- **Zero dependencies** - Pure Swift, no external frameworks required

## 📋 Requirements

- macOS 12.0+ (Monterey)
- Swift 5.9+
- MacBook with backlit keyboard (2016+ models typically supported)

## 🚀 Installation

### Manual Binary

Download pre-built binary from [Releases](https://github.com/aleksey-ruban/kb-brightness/releases) and add to your PATH.


```bash
cd kb-brightness-release
cp kb-brightness /usr/local/bin/
```

If you downloaded the binary from GitHub, macOS may block it because it is not signed with an Apple Developer ID.
To allow it to run, open a Terminal and run:

```bash
xattr -d com.apple.quarantine /usr/local/bin/kb-brightness
```

### 🛠️ Building from Source

```bash
git clone https://github.com/aleksey-ruban/kb-brightness
cd kb-brightness
swift build -c release
cp .build/release/kb-brightness /usr/local/bin/
```

## 💡 Usage

```bash
kb-brightness get
# Output: 0.750

kb-brightness set 0.3
# Output: ✅ Set to 0.3

kb-brightness pulse
# Starts 2-second pulse cycle (default)

kb-brightness pulse --cycle 4.0
# Starts 4-second pulse cycle
```

### Pulse Mode Details

- **Default cycle**: 2 seconds (1s up → 1s down)
- **Customizable**: Use `--cycle <seconds>` for different timing
- **Graceful exit**: Press **Ctrl+C** to stop and restore auto-brightness

## 📄 License

MIT License - see [LICENSE](LICENSE) file.

---

*Created by Aleksey Ruban · [GitHub](https://github.com/aleksey-ruban)*
