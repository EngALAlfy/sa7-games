# System Architecture & Flow Diagrams

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Flutter App                            │
│                                                             │
│  ┌────────────────────────────────────────────────────┐   │
│  │              UI Layer (Screens)                    │   │
│  │                                                   │   │
│  │  ┌──────────────┐  ┌──────────────────────────┐  │   │
│  │  │ HomeScreen   │  │  Navigation Manager       │  │   │
│  │  │ (4 options)  │  │  - Rank                   │  │   │
│  │  └──────────────┘  │  - Old Games              │  │   │
│  │         ↓          │  - New Game               │  │   │
│  │  ┌──────────────────────────────────────────┐  │   │
│  │  │  RankScreen │ OldGamesScreen │ JoinScreen   │  │   │
│  │  └──────────────────────────────────────────┘  │   │
│  │                                                   │   │
│  └────────────────────────────────────────────────────┘   │
│                         ↓                                  │
│  ┌────────────────────────────────────────────────────┐   │
│  │            Service Layer (Singletons)             │   │
│  │                                                   │   │
│  │  ┌──────────────────┐    ┌──────────────────┐   │   │
│  │  │  UserService     │    │  GameService     │   │   │
│  │  │  - User data     │    │  - Game CRUD     │   │   │
│  │  │  - Device ID     │    │  - Code gen      │   │   │
│  │  │  - SharedPref    │    │  - Players mgmt  │   │   │
│  │  └──────────────────┘    └──────────────────┘   │   │
│  │                                                   │   │
│  └────────────────────────────────────────────────────┘   │
│                         ↓                                  │
│  ┌────────────────────────────────────────────────────┐   │
│  │          Data Layer (Firebase)                    │   │
│  │                                                   │   │
│  │  ┌──────────────┐       ┌──────────────────┐    │   │
│  │  │   Users DB   │       │    Games DB      │    │   │
│  │  │ (names, IDs) │       │ (codes, players) │    │   │
│  │  └──────────────┘       └──────────────────┘    │   │
│  │                                                   │   │
│  └────────────────────────────────────────────────────┘   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 📱 Home Screen Navigation Structure

```
┌─────────────────────────────────────────┐
│        Home Screen (Main Menu)          │
│                                         │
│   Welcome, [User Name]!       [⚙️]     │
│                                         │
│  What would you like to do?             │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │ 📊 Leaderboard                   │   │
│  │ View your rank and statistics    │   │
│  └─────────────────────────────────┘   │
│           ↓                             │
│    ┌─────────────────┐                 │
│    │   RankScreen    │                 │
│    │  (Coming Soon)  │                 │
│    └─────────────────┘                 │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │ 🕐 Old Games                     │   │
│  │ View your game history           │   │
│  └─────────────────────────────────┘   │
│           ↓                             │
│    ┌─────────────────┐                 │
│    │ OldGamesScreen  │                 │
│    │  [Game List]    │                 │
│    └─────────────────┘                 │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │ ➕ New Game                      │   │
│  │ Create and host a new game       │   │
│  └─────────────────────────────────┘   │
│           ↓ (Loading)                   │
│    Generate Code → Save to Firebase    │
│           ↓                             │
│    ┌─────────────────┐                 │
│    │  [Code: ABC123] │ (Dialog)        │
│    │  Share code!    │                 │
│    └─────────────────┘                 │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │ 🔓 Join Game                     │   │
│  │ Join a game using a code         │   │
│  └─────────────────────────────────┘   │
│           ↓                             │
│    ┌─────────────────┐                 │
│    │  JoinGameScreen │                 │
│    │ [Input: ABC123] │                 │
│    └─────────────────┘                 │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │ Profile                          │   │
│  │ Name: John Doe                   │   │
│  │ Device ID: xxx...                │   │
│  └─────────────────────────────────┘   │
│                                         │
└─────────────────────────────────────────┘
```

---

## 🎮 Game Creation Flow

```
User Taps "New Game"
        ↓
   ┌─────────────────────┐
   │   Start Loading     │
   │  Show Spinner       │
   └─────────────────────┘
        ↓
   GameService.createNewGame()
        ↓
   ┌────────────────────────────┐
   │ Get User Data              │
   │ - Device ID from SharedPref│
   │ - User name from SharedPref│
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Generate 6-Char Code       │
   │ Random from A-Z0-9         │
   │ Example: ABC123            │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Create Game Object         │
   │ {                          │
   │   gameCode: "ABC123"       │
   │   createdBy: deviceId      │
   │   createdByName: "John"    │
   │   createdAt: timestamp     │
   │   players: {...}           │
   │   status: "waiting"        │
   │ }                          │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Save to Firebase           │
   │ games/ABC123/{data}        │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Return Code: "ABC123"      │
   │ Stop Loading               │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Show Success Dialog        │
   │ Game Code: ABC123          │
   │ "Share with friends!"      │
   └────────────────────────────┘
        ↓
   User Shares Code with Friends
        ↓
   Friends Use "Join Game" Screen
   and enter: ABC123
```

---

## 👥 Game Joining Flow

```
User Opens "Join Game"
        ↓
   ┌──────────────────────┐
   │  JoinGameScreen      │
   │  Input: [________]   │
   │  Button: [Join Game] │
   └──────────────────────┘
        ↓
User Enters Code: ABC123
        ↓
   ┌────────────────────┐
   │ Validate Input     │
   │ - Not empty        │
   │ - Exactly 6 chars  │
   │ - Uppercase        │
   └────────────────────┘
        ✓ Valid
        ↓
   ┌────────────────────────────┐
   │ GameService.joinGame()     │
   │ Start Loading              │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Check Game Exists          │
   │ Query: games/ABC123        │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Get User Data              │
   │ - Device ID                │
   │ - User Name                │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Add Player to Game         │
   │ games/ABC123/players/     │
   │   {deviceId}: {            │
   │     name, joinedAt         │
   │   }                        │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Return success: true       │
   │ Stop Loading               │
   └────────────────────────────┘
        ↓
   ┌────────────────────────────┐
   │ Show Success Message       │
   │ "Successfully joined!"     │
   │ Pop Screen                 │
   └────────────────────────────┘
        ↓
User Back to HomeScreen
Can View in "Old Games"
```

---

## 💾 Firebase Data Structure

### Before Game Created:
```
Firebase Root
├── users/
│   └── device-id-1/
│       ├── name: "John Doe"
│       └── deviceId: "device-id-1"
└── games/
    └── (empty)
```

### After Creating Game ABC123:
```
Firebase Root
├── users/
│   └── device-id-1/
│       ├── name: "John Doe"
│       └── deviceId: "device-id-1"
└── games/
    └── ABC123/
        ├── gameCode: "ABC123"
        ├── createdBy: "device-id-1"
        ├── createdByName: "John Doe"
        ├── createdAt: "2025-11-13T10:30:00Z"
        ├── status: "waiting"
        ├── players:
        │   └── device-id-1:
        │       ├── name: "John Doe"
        │       ├── joinedAt: "2025-11-13T10:30:00Z"
        │       └── status: "active"
        └── rounds: []
```

### After Player 2 Joins:
```
Firebase Root
└── games/
    └── ABC123/
        ├── gameCode: "ABC123"
        ├── createdBy: "device-id-1"
        ├── createdByName: "John Doe"
        ├── createdAt: "2025-11-13T10:30:00Z"
        ├── status: "waiting"
        ├── players:
        │   ├── device-id-1:
        │   │   ├── name: "John Doe"
        │   │   ├── joinedAt: "2025-11-13T10:30:00Z"
        │   │   └── status: "active"
        │   └── device-id-2:  ← NEW PLAYER
        │       ├── name: "Jane Smith"
        │       ├── joinedAt: "2025-11-13T10:35:00Z"
        │       └── status: "active"
        └── rounds: []
```

---

## 🔄 Real-time Updates Pattern

```
User A (Device 1)           Firebase DB          User B (Device 2)
                           (Realtime)
  Creates Game ABC123
       ↓                        ↓
  Saves Data ──────────→ games/ABC123 ←────── Listening
                              │
                              ↓ (Real-time listener)
                         [Data Updated] ────→ Show notification
                              ↓                    ↓
                         Other devices      "New game available"
                         get notified


  User B joins with code
       ↓
  ABC123 ─────────→ Validate ──────→ Add to players
                       ↓
                   Update players list
                       ↓ (Real-time listener)
                   Notify all devices ────→ User A sees
                       ↓                    player joined
                   Sync complete
```

---

## 🎯 Service Layer (Singleton Pattern)

```
┌────────────────────────────────────┐
│       GameService (Singleton)      │
│                                    │
│  Private static _instance          │
│  Private constructor               │
│                                    │
│  Public factory:                   │
│    factory GameService() {}         │
│                                    │
│  Public static getter:             │
│    static get instance {}           │
│                                    │
│  Public Methods:                   │
│    ├─ createNewGame()              │
│    ├─ joinGame(code)               │
│    ├─ getUserGames()               │
│    ├─ getGameByCode()              │
│    └─ getUserGamesStream()         │
│                                    │
│  Private Methods:                  │
│    └─ _generateGameCode()          │
│                                    │
└────────────────────────────────────┘

Access from anywhere:
  GameService.instance.createNewGame()
```

---

## 📊 Component Dependencies

```
HomeScreen
├── Depends On:
│   ├── GameService
│   ├── UserService
│   ├── RankScreen
│   ├── OldGamesScreen
│   └── JoinGameScreen
│
├── Uses GameService for:
│   ├── Creating new games
│   └── Error handling
│
└── Uses UserService for:
    ├── User name
    ├── Device ID
    └── Reset functionality


OldGamesScreen
├── Depends On:
│   └── GameService
│
└── Uses for:
    ├── Fetching games
    ├── Formatting display
    └── Status indicators


JoinGameScreen
├── Depends On:
│   └── GameService
│
└── Uses for:
    ├── Joining games
    ├── Code validation
    └── Error handling
```

---

## 🎨 UI Component Tree

```
MyApp (Main Widget)
├── MaterialApp
│   ├── Home: HomeScreen
│   └── Routes:
│       └── /home: HomeScreen
│
HomeScreen (StatefulWidget)
├── Scaffold
│   ├── AppBar
│   │   ├── Title
│   │   └── Settings Icon
│   │
│   └── Body: SafeArea
│       └── Padding
│           └── Column
│               ├── Header Text
│               │
│               ├── Menu List
│               │   ├── MenuCard (Rank)
│               │   ├── MenuCard (Old Games)
│               │   ├── MenuCard (New Game)
│               │   └── MenuCard (Join Game)
│               │
│               └── Profile Footer
│                   └── User Info Box


MenuCard Widget (Reusable)
├── InkWell (Touch)
│   └── Container
│       ├── Icon Box
│       ├── Text Area
│       │   ├── Title
│       │   └── Description
│       └── Arrow Icon
```

---

## ✨ State Management Flow

```
User Interaction
    ↓
setState() called
    ↓
Widget rebuilds
    ↓
Service methods called (async)
    ↓
Firebase updated
    ↓
Response received
    ↓
setState() called again
    ↓
UI updated with result
    ↓
User sees result
```

---

This system is scalable and ready for:
- ✅ Adding game logic
- ✅ Implementing scoring
- ✅ Adding notifications
- ✅ Real-time player tracking
- ✅ Chat/messaging features

