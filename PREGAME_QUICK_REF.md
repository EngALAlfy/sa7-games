# Pre-Game Screen - Quick Reference

## 🎮 What's New

When users create or join a game, they now see a **Pre-Game Screen** where they can:
- Choose their team (Blue or Red)
- Choose their role (Master or Player)
- See all other players in real-time
- Manage team assignments

---

## 📁 Files Added

```
lib/
├── models/
│   └── game.dart                    (NEW - Game models)
├── screens/
│   └── pre_game_screen.dart         (NEW - Pre-game UI)
```

## 📁 Files Modified

```
lib/
├── services/
│   └── game_service.dart            (Updated - Player management)
├── screens/
│   ├── home_screen.dart             (Updated - Navigate to PreGame)
│   └── join_game_screen.dart        (Updated - Navigate to PreGame)
└── main.dart                        (Updated - Add route)
```

---

## 🎯 Key Features

### Teams
- **Blue Team** 🔵
- **Red Team** 🔴
- Each team has Master + Players

### Roles
- **Master 👑** - Team leader (one per team)
- **Player 🎮** - Team member (multiple allowed)

### Real-time
- All players see updates instantly
- Stream-based Firebase integration
- Automatic UI refresh

---

## 🚀 User Flows

### Flow 1: Create Game → PreGame
```
HomeScreen
  ↓ [New Game]
  ↓ (Game created in Firebase)
  ↓ [Success Dialog]
  ↓ [Go to Game button]
  ↓
PreGameScreen
  ↓ [Choose Team]
  ↓ [Choose Role]
  ↓ Ready!
```

### Flow 2: Join Game → PreGame
```
HomeScreen
  ↓ [Join Game]
  ↓ [Enter Code: 123456]
  ↓
PreGameScreen
  ↓ [See existing players]
  ↓ [Choose available role]
  ↓ Ready!
```

---

## 💾 Firebase Updates

Players now stored with team and role:

```
games/123456/players/
  device-id-1/
    name: "John"
    team: "blue"          ← NEW
    type: "master"        ← NEW
    joinedAt: "..."
```

---

## 🎨 UI Structure

### Team Card (Blue/Red):
```
┌─ Blue Team [3 Players] ─┐
│                         │
│ 👑 Master               │
│ [John]      [You]       │
│                         │
│ 🎮 Players          (2) │
│ Tap to join             │
│                         │
└─────────────────────────┘
```

### Player List:
- Shows all players
- Team color indicator
- Role indicator (👑 or 🎮)
- "You" badge on current player

---

## 🔧 Service Methods

```dart
// Update player's team and role
GameService.instance.updatePlayerRole(
  gameCode,
  deviceId,
  team,        // TeamColor.blue or TeamColor.red
  type,        // PlayerType.master or PlayerType.player
)

// Get all players
List<GamePlayer> players = 
  await GameService.instance.getGamePlayers(gameCode)

// Stream of players (real-time)
GameService.instance.getGamePlayersStream(gameCode)
  .listen((players) { ... })

// Check if user is master
bool isMaster = 
  await GameService.instance.isUserMasterOfTeam(gameCode, team)
```

---

## ⚙️ Master Protection

The system ensures **only one master per team**:

```
User tries to be Blue Master
  ↓
System checks if Blue Team has master
  ├─ YES → Show error "Team already has a master!"
  └─ NO → Allow and assign as Master
```

---

## 🧪 Quick Test

1. **Create Game**
   - Home → New Game
   - See game code
   - Click "Go to Game"

2. **Select Role**
   - Click Blue Team Master
   - See yourself in player list

3. **Invite Friend**
   - Share game code
   - Friend joins with code
   - Both see each other in real-time

4. **Try Master Slot**
   - Friend tries to be Blue Master too
   - See error message
   - Choose Player instead

---

## 📊 Models

### GamePlayer
```dart
class GamePlayer {
  final String deviceId;
  final String name;
  final TeamColor team;      // blue or red
  final PlayerType type;     // master or player
  final DateTime joinedAt;
}
```

### TeamColor Enum
```dart
enum TeamColor {
  blue,
  red,
}
```

### PlayerType Enum
```dart
enum PlayerType {
  player,
  master,
}
```

---

## 🎯 Game Status Flow

```
Player creates game
  ↓ status: "waiting"
  ↓
PreGameScreen shown
  ↓
Players select teams/roles
  ↓
Ready to start!
  ↓ (Next: Game screen)
```

---

## 🔗 Navigation

### Routes:
- `/home` → HomeScreen
- `/pre-game` → PreGameScreen (with gameCode argument)

### Navigation Code:
```dart
// From HomeScreen (after create game)
Navigator.of(context).pushReplacement(
  MaterialPageRoute(
    builder: (context) => PreGameScreen(gameCode: gameCode),
  ),
);

// From JoinGameScreen (after join game)
Navigator.of(context).pushReplacementNamed(
  '/pre-game',
  arguments: gameCode,
);
```

---

## ✨ Features Summary

✅ Two teams (Blue, Red)
✅ Two roles (Master, Player)
✅ One master per team (enforced)
✅ Real-time player updates
✅ Beautiful UI
✅ Error handling
✅ Firebase integration
✅ Responsive design
✅ Touch-friendly

---

## 🚀 Ready!

All features implemented and working:
- Create game → Go to PreGame ✅
- Join game → Go to PreGame ✅
- Select team ✅
- Select role ✅
- See other players ✅
- Real-time updates ✅

Build and test! 🎉

