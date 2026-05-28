# Sudoku No Ads

**365 Days App Challenge — Day 4**
Created by: Ir. Riovan Styx Roring — Institut Teknologi Kalimantan, Indonesia.

Infinite-level Sudoku. Free. No Ads. Forever. Offline-first with optional online leaderboard.

## Core idea

The **level number IS the puzzle seed**. Level 1 always produces the same
puzzle, level 999,999 always the same — truly infinite, fully reproducible,
fully offline.

| Level range  | Grid size |
|--------------|-----------|
| 1 – 49       | 4 × 4     |
| 50 – 499     | 9 × 9     |
| 500+         | 16 × 16   |

Clue count: `max(17, 58 - floor(level / 10))` — higher level = fewer clues = harder.

## Features

- Pure-Dart seeded puzzle generator (no native code)
- Number pad input, highlight matching numbers / row / col / box
- Notes / pencil mode, undo, auto-check toggle, mistake counter
- Per-puzzle timer + per-level local best time (SQLite)
- Optional online leaderboard at `bisdig.xyz` (graceful offline fallback)
- Continue last unfinished level, level picker, random level, recent levels
- Splash language picker: English / Bahasa Indonesia
- Material 3, bottom credits bar on every screen
- Android only, min SDK 21, target SDK 35

## Build (local)

```bash
flutter pub get
flutter build apk --release
flutter build appbundle --release
```

## CI

GitHub Actions builds APK + AAB on every push to `main` / tag, attaches both
to a GitHub Release. See `.github/workflows/build.yml`.

To set up signing once: run the `generate-keystore` workflow manually — it
prints 4 secrets you copy into the repo's Actions secrets.

## Socials

- TikTok:    https://www.tiktok.com/@ir.riovansroring
- Instagram: https://www.instagram.com/ir.riovansroring/
- YouTube:   https://youtube.com/@ir.riovanroring
