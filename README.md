# YatzPad

A clean, dark-mode **digital scorecard** for the classic five-dice game. You roll the real dice — YatzPad keeps score for 2–6 players, does the math, and calls the winner.

It's a scorekeeper, **not** the game: no dice simulation, no ads, no accounts. Just the pad.

## Screenshots

<p align="center">
  <img src="docs/screenshots/01-newgame.png" width="270" alt="New game setup">
  &nbsp;&nbsp;
  <img src="docs/screenshots/02-scorecard.png" width="270" alt="Live scorecard">
</p>

## Features

- 2–6 players, pass-and-play
- Full upper/lower scorecard with automatic totals and the upper-section bonus
- Five-of-a-Kind bonus tracking (+100 each)
- Auto-saved in-progress game and a winner screen
- Native SwiftUI, iPhone + iPad, midnight dark theme

## Build

Uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) — the `.xcodeproj` is generated, not committed.

```bash
brew install xcodegen
xcodegen generate      # produces YatzPad.xcodeproj
open YatzPad.xcodeproj
```

Then set your own signing team in Xcode (Signing & Capabilities → Team) and build. Requires iOS 17+.

## Support

Like this project? [Toss me a tip over at Ko-fi](https://ko-fi.com/pargee) — any support is appreciated! ☕

## Trademark

*Yahtzee* is a registered trademark of Hasbro, Inc. YatzPad is an **unofficial**, independent scorekeeper for a traditional five-dice game and is not affiliated with, endorsed by, or sponsored by Hasbro.

## License

[AGPL-3.0](LICENSE) © 2026 Pargee. Free to use, modify, and self-host; derivative or hosted versions must also be open-sourced under the AGPL.
