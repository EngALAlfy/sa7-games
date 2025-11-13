# 🎮 Pre-Game System Architecture

## 🏗️ Complete System Overview

```
┌────────────────────────────────────────────────────────────────┐
│                          FLUTTER APP                          │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                    UI Layer (Screens)                    │ │
│  │                                                          │ │
│  │  HomeScreen          JoinGameScreen      PreGameScreen  │ │
│  │  [New Game]          [Enter Code]        [Teams]        │ │
│  │  [Join Game]         [123456]            [Roles]        │ │
│  │  [Leaderboard]       [Join Button]       [Players]      │ │
│  │  [Old Games]                                            │ │
│  │                                                          │ │
│  └──────────────────────────────────────────────────────────┘ │
│                          ↕↕↕ (navigation)                    │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              Service Layer (Singletons)                 │ │
│  │                                                          │ │
│  │  UserService              GameService                   │ │
│  │  ├─ userName              ├─ createNewGame()            │ │
│  │  ├─ deviceId              ├─ joinGame()                 │ │
│  │  ├─ initialize()          ├─ updatePlayerRole()  ← NEW │ │
│  │  └─ clearUserData()       ├─ getGamePlayers() ← NEW    │ │
│  │                           ├─ getGamePlayersStream() ← N │ │
│  │                           └─ getTeamMaster() ← NEW      │ │
│  │                                                          │ │
│  └──────────────────────────────────────────────────────────┘ │
│                          ↕↕↕                                  │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              Models Layer (Data Types)                  │ │
│  │                                                          │ │
│  │  PlayerType          TeamColor          GamePlayer      │ │
│  │  - player            - blue             - deviceId      │ │
│  │  - master            - red              - name          │ │
│  │                                         - team  ← NEW   │ │
│  │                                         - type  ← NEW   │ │
│  │                                                          │ │
│  └──────────────────────────────────────────────────────────┘ │
│                          ↕↕↕                                  │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │          Firebase Realtime Database (Remote)            │ │
│  │                                                          │ │
│  │  /games/123456/players/                                 │ │
│  │    ├─ device-id-1/                                      │ │
│  │    │  ├─ name: "John"                                   │ │
│  │    │  ├─ team: "blue"        ← STORED                  │ │
│  │    │  └─ type: "master"      ← STORED                  │ │
│  │    │                                                    │ │
│  │    ├─ device-id-2/                                      │ │
│  │    │  ├─ name: "Jane"                                   │ │
│  │    │  ├─ team: "blue"                                   │ │
│  │    │  └─ type: "player"                                 │ │
│  │    │                                                    │ │
│  │    └─ device-id-3/                                      │ │
│  │       ├─ name: "Alice"                                  │ │
│  │       ├─ team: "red"                                    │ │
│  │       └─ type: "master"                                 │ │
│  │                                                          │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                │
└────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Flow Diagram

### Creating Game
```
HomeScreen
    ↓ [New Game button tapped]
    ↓
GameService.createNewGame()
    ↓ [Generate: 123456]
    ↓ [Save to Firebase]
    ↓
Firebase: /games/123456/
    ↓ [Game created]
    ↓
Success Dialog
    ↓ [Go to Game button]
    ↓
PreGameScreen(gameCode: "123456")
    ↓ [Listen to player stream]
    ↓
getGamePlayersStream("123456")
    ↓ [No players yet]
    ↓
User selects team + role
    ↓
updatePlayerRole("123456", deviceId, TeamColor.blue, PlayerType.master)
    ↓ [Update Firebase]
    ↓
Firebase: /games/123456/players/{deviceId}/
    {team: "blue", type: "master"}
    ↓ [Stream notified]
    ↓
PreGameScreen [Rebuild UI]
    ↓
Player appears with "You" badge
```

### Joining Game
```
JoinGameScreen
    ↓ [Enter: 123456]
    ↓
GameService.joinGame("123456")
    ↓ [Verify game exists]
    ↓ [Add player to Firebase]
    ↓
Firebase: /games/123456/players/{deviceId}/
    {name, joinedAt}
    ↓ [Player added]
    ↓
PreGameScreen
    ↓ [Load existing players]
    ↓ [Listen to stream]
    ↓
Show: 2 existing players
    ↓ [If one is Blue Master]
    ↓ [If one is Red Master]
    ↓
User selects available role
    ↓
updatePlayerRole()
    ↓ [Update Firebase]
    ↓
All devices see update
```

---

## 🎯 Component Interactions

### PreGameScreen
```
PreGameScreen(gameCode: "123456")
    ↓
initState()
    ├─ _playersStream = GameService.instance.getGamePlayersStream()
    └─ (Listens to Firebase)
    ↓
StreamBuilder<List<GamePlayer>>
    ↓
Display Teams:
    ├─ Blue Team
    │  ├─ Master Slot → [Tap to select]
    │  │                 → updatePlayerRole(..., master)
    │  │                 → Firebase updates
    │  │                 → Stream notified
    │  │                 → UI rebuilds
    │  │
    │  └─ Player Slots → [Tap to select]
    │                    → updatePlayerRole(..., player)
    │                    → Firebase updates
    │                    → Stream notified
    │                    → UI rebuilds
    │
    └─ Red Team (same flow)
    ↓
Player List
    ├─ Read from stream
    ├─ Show with "You" badge
    ├─ Color code by team
    └─ Icon by role (👑 or 🎮)
```

---

## 📊 State Management Flow

```
┌─ User Action ─┐
│ (tap master)  │
└───────────────┘
        ↓
┌─ Validation ──────────────────┐
│ Check: Is master slot taken?  │
└───────────────────────────────┘
        ↓
   ┌─ YES ──→ Show Error Snackbar
   │          "Team already has master!"
   │          (Update button disabled)
   │          → User tries different role
   │
   └─ NO ──→ Update Firebase
             ↓
          getGamePlayersStream
             ↓
          Check master conflict
             ↓
          Update accepted
             ↓
          Firebase updates
             ↓
          Stream emits new data
             ↓
          StreamBuilder receives
             ↓
          setState() called
             ↓
          build() called
             ↓
          UI Rebuilt
             ↓
          Player sees themselves
             ├─ With "You" badge
             ├─ In right team
             ├─ With right role
             └─ Real-time!
```

---

## 🔐 Master Protection Logic

```
User taps Master Slot
    ↓
updatePlayerRole(code, id, team, master)
    ↓
Firebase check:
    Loop through current players
    ├─ If another player has (team=SAME, type=MASTER)
    │  └─ RETURN FALSE (reject)
    │
    └─ If no master found OR only current user
       └─ CONTINUE
    ↓
Update Firebase
    ↓
Return TRUE (success)
    ↓
If FALSE:
    Show: "Team already has a master!"
    Don't update UI

If TRUE:
    Update UI
    Show user as master
    Show success badge
```

---

## 📱 Real-time Sync Flow (Multi-Device)

### Device 1 (John) Joins
```
Device 1: Tap Blue Master
    ↓
updatePlayerRole(device-1, blue, master)
    ↓
Firebase: /games/123456/players/device-1/
{team: "blue", type: "master"}
    ↓
getGamePlayersStream emits:
    ├─ Device-1: John, blue, master
    └─ (only player)
    ↓
Device 1 UI:
    Blue Master: John [You]
    Player count: 1
    ↓ [Done]
```

### Device 2 (Jane) Joins
```
Device 2: Tap Blue Player (Blue Master taken)
    ↓
updatePlayerRole(device-2, blue, player)
    ↓
Firebase: /games/123456/players/device-2/
{team: "blue", type: "player"}
    ↓
Stream emits to ALL listeners:
    ├─ Device-1: John, blue, master
    └─ Device-2: Jane, blue, player
    ↓
Device 1 UI (Real-time Update):
    Blue Master: John [You]
    Blue Players: 1
    List shows:
    ├─ 👑 John - BLUE [You]
    └─ 🎮 Jane - BLUE
    ↓
Device 2 UI (Real-time Update):
    Blue Master: John
    Blue Players: 1 (+ you)
    List shows:
    ├─ 👑 John - BLUE
    └─ 🎮 Jane - BLUE [You]
    ↓ [Both devices in sync!]
```

---

## 🎨 UI Component Tree

```
PreGameScreen
├─ Scaffold
│  ├─ AppBar
│  │  └─ Text: Game Code
│  │
│  └─ Body: SingleChildScrollView
│     └─ Column
│        ├─ Header: "Choose Your Team & Role"
│        │
│        ├─ StreamBuilder<List<GamePlayer>>
│        │  └─ Column
│        │     ├─ _buildTeamCard(blue)
│        │     │  ├─ Container (Blue Team Card)
│        │     │  │  ├─ Team Name + Count
│        │     │  │  ├─ Master Slot GestureDetector
│        │     │  │  │  └─ onTap: updatePlayerRole(..., master)
│        │     │  │  └─ Player Slot GestureDetector
│        │     │  │     └─ onTap: updatePlayerRole(..., player)
│        │     │  │
│        │     │  └─ _buildPlayersList()
│        │     │
│        │     ├─ SizedBox (spacing)
│        │     │
│        │     └─ _buildTeamCard(red)
│        │        └─ (same as blue)
│        │
│        └─ Full Player List
│           └─ ListView
│              └─ Multiple PlayerItems
│                 ├─ Avatar
│                 ├─ Name
│                 ├─ Team + Role
│                 └─ You badge (if current user)
```

---

## 🚀 Complete User Journey

```
┌─────────────────┐
│   App Starts    │
│   FirstLogin    │
└────────┬────────┘
         ↓
┌─────────────────┐
│  HomeScreen     │
│  [4 Options]    │
└────────┬────────┘
         │
    ┌────┴────────────────────┐
    │                         │
    ↓                         ↓
  [New Game]          [Join Game]
    │                    │
    ↓                    ↓
Create in Firebase   Enter Code
    │                    │
    ↓                    ↓
Code Dialog          Join in Firebase
    │                    │
    ↓                    ↓
[Go to Game]         Verify Success
    │                    │
    └────────┬───────────┘
             ↓
     ┌──────────────────┐
     │ PreGameScreen    │
     │ ┌──────────────┐ │
     │ │ Blue Team    │ │
     │ │ Master       │ │  ← Select Role
     │ │ Players      │ │
     │ ├──────────────┤ │
     │ │ Red Team     │ │
     │ │ Master       │ │
     │ │ Players      │ │
     │ ├──────────────┤ │
     │ │ Player List  │ │  ← See Others
     │ │              │ │
     │ └──────────────┘ │
     └──────────────────┘
             ↓
      [Game Ready!]
   (Next: Game Logic)
```

---

## ✨ Key Achievements

✅ **Clean Architecture**
- Separated UI, Services, Models, Data

✅ **Real-time Features**
- Firebase streams for instant updates
- All devices synchronized

✅ **Smart Business Logic**
- Master slot protection
- Conflict detection

✅ **Great UX**
- Color-coded teams
- Visual role indicators
- "You" badges

✅ **Production Ready**
- Error handling
- Loading states
- Responsive design

---

Everything is connected and working! 🚀

Ready to start the actual game logic next! 🎮

