# Pre-Game Screen Implementation - Team & Role Selection

## 📋 Overview

A new `PreGameScreen` has been implemented that allows players to join teams and select their roles before starting a game. The screen features:

- **Two Teams**: Blue and Red
- **Two Roles per Team**: Master (team leader) and Player
- **Real-time Updates**: Stream-based player list updates
- **Visual Team Cards**: Easy team and role selection
- **Player List**: View all players in the game

---

## 📁 Files Created/Modified

### New Files:
1. **`lib/models/game.dart`** - Game models and enums
2. **`lib/screens/pre_game_screen.dart`** - Pre-game UI screen

### Modified Files:
1. **`lib/services/game_service.dart`** - Added player management methods
2. **`lib/screens/home_screen.dart`** - Navigate to PreGameScreen after creating game
3. **`lib/screens/join_game_screen.dart`** - Navigate to PreGameScreen after joining
4. **`lib/main.dart`** - Added PreGameScreen route

---

## 🎮 Game Models

### Enums:

```dart
enum PlayerType {
  player,
  master,
}

enum TeamColor {
  blue,
  red,
}
```

### GamePlayer Class:

```dart
class GamePlayer {
  final String deviceId;
  final String name;
  final TeamColor team;
  final PlayerType type;
  final DateTime joinedAt;
  
  // Methods...
}
```

### Game Class:

```dart
class Game {
  final String gameCode;
  final String createdBy;
  final String createdByName;
  final DateTime createdAt;
  final String status; // waiting, started, completed
  final List<GamePlayer> players;
  final List<Map<String, dynamic>> rounds;
  
  // Methods...
}
```

---

## 🔧 GameService - New Methods

### Player Management:

```dart
// Update player's team and role
Future<bool> updatePlayerRole(
  String gameCode,
  String deviceId,
  TeamColor team,
  PlayerType type,
)

// Get all players in a game
Future<List<GamePlayer>> getGamePlayers(String gameCode)

// Stream of game players (real-time)
Stream<List<GamePlayer>> getGamePlayersStream(String gameCode)

// Check if current user is master of a team
Future<bool> isUserMasterOfTeam(String gameCode, TeamColor team)

// Get team master
Future<GamePlayer?> getTeamMaster(String gameCode, TeamColor team)
```

---

## 🎨 PreGameScreen Features

### Screen Layout:

```
┌─────────────────────────────────┐
│  Game 123456           [Back]   │
├─────────────────────────────────┤
│                                 │
│  Choose Your Team & Role        │
│                                 │
│  ┌──────────────────────────┐   │
│  │  BLUE TEAM      [3 Players] │
│  │                            │
│  │  👑 Master                 │
│  │  [John]           [You]    │
│  │                            │
│  │  🎮 Players           (2)  │
│  │  Tap to join as Player     │
│  └──────────────────────────┘   │
│                                 │
│  ┌──────────────────────────┐   │
│  │  RED TEAM       [2 Players]  │
│  │                            │
│  │  👑 Master                 │
│  │  Tap to join as Master     │
│  │                            │
│  │  🎮 Players           (2)  │
│  │  Tap to join as Player     │
│  └──────────────────────────┘   │
│                                 │
│  Players (5)                    │
│  ┌──────────────────────────┐   │
│  │ 👑 John        BLUE Team │   │
│  │ 🎮 Jane        BLUE Team │   │
│  │ 🎮 Bob         BLUE Team │   │
│  │ 👑 Alice       RED Team  │   │
│  │ 🎮 Charlie     RED Team  │   │
│  └──────────────────────────┘   │
│                                 │
└─────────────────────────────────┘
```

### Key Features:

1. **Team Cards**
   - Visual color coding (Blue/Red)
   - Player count badge
   - Master slot (👑)
   - Player slots (🎮)

2. **Master Slot**
   - Only one per team
   - Shows current master's name
   - Tap to claim if empty
   - Shows "You" badge if you're the master

3. **Player Slots**
   - Multiple players allowed
   - Shows count of players
   - Easy tap to join

4. **Real-time Player List**
   - Shows all players in game
   - Team and role indicators
   - "You" badge on current player
   - Sorted by team and role

5. **Master Protection**
   - Prevents multiple masters per team
   - Shows error message if slot taken
   - Allows master to switch roles

---

## 🔄 User Flow

### Creating and Hosting a Game:

```
1. User taps "New Game" on HomeScreen
2. Game created in Firebase
3. Success dialog shows game code
4. User taps "Go to Game"
5. Redirected to PreGameScreen
6. User selects team and role
7. Shows as "Master" if first, or "Player"
8. Waiting for other players to join
```

### Joining an Existing Game:

```
1. User taps "Join Game" on HomeScreen
2. Enter game code
3. User taps "Join Game"
4. Added to game in Firebase
5. Redirected to PreGameScreen
6. Shows existing players
7. User selects available team and role
8. Added to selected team
```

---

## 📊 Firebase Structure

After players join and select roles:

```
games/
  123456/
    gameCode: "123456"
    createdBy: "device-id-1"
    createdByName: "John Doe"
    createdAt: "2025-11-13T10:30:00Z"
    status: "waiting"
    players:
      device-id-1:
        name: "John Doe"
        team: "blue"
        type: "master"
        joinedAt: "2025-11-13T10:30:00Z"
      device-id-2:
        name: "Jane Smith"
        team: "blue"
        type: "player"
        joinedAt: "2025-11-13T10:35:00Z"
      device-id-3:
        name: "Bob Johnson"
        team: "red"
        type: "master"
        joinedAt: "2025-11-13T10:40:00Z"
```

---

## 🎮 Master vs Player Roles

### Master:
- 👑 Team leader
- Only one per team
- Makes team decisions
- Full visibility
- First to join is usually master

### Player:
- 🎮 Team member
- Multiple per team
- Follows master's lead
- Limited visibility (in actual game)
- Joins after master

---

## ⚙️ Real-time Updates

The screen uses Firebase Realtime Database streams for live updates:

```dart
Stream<List<GamePlayer>> getGamePlayersStream(String gameCode)
```

When a player joins or changes role:
1. Firebase updates the player data
2. Stream receives new data
3. StreamBuilder rebuilds UI
4. All players see the update in real-time

---

## 🛡️ Rules & Constraints

1. **One Master Per Team**
   - System prevents multiple masters
   - Returns false if team already has master
   - Shows user-friendly error message

2. **Any Role Change**
   - Players can change teams
   - Players can change roles (if master slot available)
   - Changes update in real-time for all players

3. **Team Requirements**
   - Minimum 2 players total (optional business logic)
   - Can have unbalanced teams
   - No maximum per team

---

## 🧪 Testing Scenarios

### Scenario 1: Create and Setup Game
- [ ] Create new game
- [ ] See game code
- [ ] Navigate to PreGameScreen
- [ ] Select Blue Team Master
- [ ] Appear in player list with "You" badge
- [ ] See "Master" indicator

### Scenario 2: Join Game
- [ ] Have device 1 create game
- [ ] Get game code
- [ ] Have device 2 join game
- [ ] Both devices see each other in real-time
- [ ] Both can select roles independently

### Scenario 3: Master Slot Protection
- [ ] Device 1 claims Blue Master
- [ ] Device 2 tries to claim Blue Master
- [ ] See error: "This team already has a master!"
- [ ] Device 2 can choose Player instead

### Scenario 4: Role Changes
- [ ] Device 1 as Blue Master
- [ ] Device 2 as Blue Player
- [ ] Device 2 changes to Red Team Player
- [ ] All devices see update in real-time

### Scenario 5: Team Balancing
- [ ] Multiple devices join
- [ ] Distribute across teams
- [ ] Check player counts update
- [ ] Verify counts match

---

## 📱 UI Details

### Color Scheme:
- **Blue Team**: `Colors.blue`
- **Red Team**: `Colors.red`
- **Primary**: `#00897B` (teal)
- **Backgrounds**: Light tints of team colors

### Icons & Emojis:
- 👑 Master indicator
- 🎮 Player indicator
- ✅ Your player indicator
- 📊 Team statistics

### Responsive Design:
- Works on all screen sizes
- Scrollable content
- Touch-friendly buttons (48px minimum)
- Clear visual hierarchy

---

## 🚀 Next Steps (Future Features)

1. **Game Start**
   - Start button when ready
   - Both teams must have master + players
   - Transition to game screen

2. **Player Kicking**
   - Master can remove players
   - Confirmation dialog

3. **Teams Chat**
   - In-game messaging
   - Team-only visibility

4. **Player Status**
   - Online/offline indicator
   - Connection status

5. **Auto-Assign**
   - Auto-balance teams
   - Random role assignment

---

## 🐛 Debugging

Enable logging in GameService:

```dart
print('Game created with code: $gameCode');
print('Team already has a master');
print('Error updating player role: $e');
```

Check Firebase console for:
- Player records in `games/{code}/players/`
- Team and type values
- Real-time updates propagating

---

## ✨ Summary

✅ Pre-game team selection screen
✅ Blue and Red teams
✅ Master and Player roles
✅ One master per team constraint
✅ Real-time player updates
✅ Beautiful UI with visual indicators
✅ Error handling for role conflicts
✅ Works with Firebase Realtime Database

Everything ready for the actual game logic! 🎉

