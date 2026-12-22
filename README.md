# Sa7 - Multiplayer Team Word Game

> [!NOTE]
> This is an older personal project, shared publicly as-is and free for anyone to use or learn from. It is no longer updated or maintained, and it does not reflect my current skills or the standard of my professional work, so please do not use it to evaluate me.

A real-time multiplayer word game built with Flutter and Firebase Realtime Database. Two teams (blue and red) play on a shared 25-word grid: each team's hint giver sends a one-word hint with a number, and teammates try to reveal their team's words.

## Tech stack
- Flutter / Dart (SDK `^3.8.0`, FVM stable channel)
- State management: Provider
- Firebase Realtime Database
- SharedPreferences, `google_fonts`, `uuid`
- GitHub Actions workflow that builds release and debug APKs and an AAB

## Features
- First-run name setup with a device ID stored locally and in Firebase
- Create a game with a 6-digit numeric code, or join one by code
- Pre-game lobby: pick a team and a role (player or team hint giver), synced live
- Random 25-word grid from a word list in Firebase (8 blue, 8 red, 9 neutral)
- Turn flow: hint phase, guessing with a remaining-guesses counter, end turn
- Past games list; leaderboard screen is a placeholder ("Coming soon")

## Getting started
```bash
flutter pub get
flutter run
```
A Firebase project configuration is required.
