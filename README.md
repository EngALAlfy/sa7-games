# Pomodoro Timer

A modern Flutter Pomodoro Timer app with simple session count tracking.

## Features

- **25-minute work sessions** followed by **5-minute rest periods**
- **Session tracking** - Completed Pomodoro sessions are saved locally
- **Simple controls** - Start/Pause and Reset buttons
- **Modern flat UI** with beautiful teal color palette
- **Clean architecture** using Model-Service pattern
- **Poppins font** from Google Fonts for a polished look

## How to Use

1. Press the **Play button** to start a 25-minute work session
2. Focus on your task until the timer completes
3. Take a 5-minute rest when prompted
4. Your completed session count is automatically saved and displayed
5. Use **Pause** to temporarily stop the timer
6. Use **Reset** to start over

## Architecture

- **Services**: 
  - `StorageService` - Simple key-value storage for session count
  - `TimerService` - Timer logic and state management
- **Screens**: UI components with Material Design 3

## Dependencies

- `shared_preferences` - Lightweight local storage for session count
- `google_fonts` - Poppins font family

## Color Palette

- Primary: Teal 600 (#00897B)
- Secondary: Teal 300 (#26A69A)
- Background: Teal 50 (#E0F2F1)
