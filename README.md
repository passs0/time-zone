<p align="center">
  <img src="assets/icon_mac.png" width="160" height="160" alt="Time Zone Icon" />
</p>

<h1 align="center">Time Zone</h1>

<p align="center">
  A minimal macOS menu bar clock that shows the time in other locations with country flags, matching the native system clock format.
</p>

<p align="center">
  <a href="https://github.com/passs0/time-zone/releases/latest"><img src="https://img.shields.io/github/v/release/passs0/time-zone?label=Latest%20Release&color=007AFF" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/macOS-27.0%2B%20%7C%20Apple%20Silicon-black?logo=apple" alt="macOS 27.0+" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License" /></a>
</p>

<p align="center">
  <img src="assets/preview.png" width="340" alt="Time Zone" />
</p>

---

## What it does

- **Matches your native clock:** Mirrors your macOS Clock settings (day of week, date, 12/24-hour, AM/PM, and seconds) automatically.
- **Pin one or more locations:** Show a single city or multiple locations side by side in the menu bar with country flags and optional city names.
- **Quick gestures:** Swipe right on a location to pin or unpin it, swipe left to remove it, or right-click for quick actions.
- **World city search:** Search major cities, countries, or any IANA time zone (including UTC) with relative day and hour offsets.
- **Options & updates:** Toggle **Show City Name** and **Launch at Login** directly in the popover, and check for updates via **Check for Updates…**.

## Install

Download **`Time Zone-v1.2.0.dmg`** from [Releases](https://github.com/passs0/time-zone/releases/latest) and drag `Time Zone.app` to `/Applications`.

Or build from source:
```zsh
git clone https://github.com/passs0/time-zone.git && cd time-zone
./build.sh
```

## Credits

Built with [Google Antigravity](https://antigravity.google) — 100% AI-written code and UI, steered and tested by hand.

## License

[MIT](LICENSE)
