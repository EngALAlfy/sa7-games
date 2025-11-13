# Pre-Game Screen - Visual Guide

## 🎨 Screen Layout

```
┌──────────────────────────────────────────┐
│ Game 123456                         [←]  │  ← AppBar
├──────────────────────────────────────────┤
│                                          │
│      Choose Your Team & Role             │  ← Header
│                                          │
│  ┌────────────────────────────────────┐  │
│  │  🔵 BLUE TEAM         [3 Players]  │  │
│  │                                    │  │
│  │  ┌──────────────────────────────┐  │  │
│  │  │ 👑 Master                    │  │  │  ← Master Slot
│  │  │ [John Doe]       [✓ You]    │  │  │
│  │  └──────────────────────────────┘  │  │
│  │                                    │  │
│  │  ┌──────────────────────────────┐  │  │
│  │  │ 🎮 Players              (2)  │  │  │  ← Player Slot
│  │  │ Tap to join as Player        │  │  │
│  │  └──────────────────────────────┘  │  │
│  │                                    │  │
│  └────────────────────────────────────┘  │
│                                          │
│  ┌────────────────────────────────────┐  │
│  │  🔴 RED TEAM          [2 Players]  │  │
│  │                                    │  │
│  │  ┌──────────────────────────────┐  │  │
│  │  │ 👑 Master                    │  │  │  ← Master Slot
│  │  │ [Alice Johnson]              │  │  │
│  │  └──────────────────────────────┘  │  │
│  │                                    │  │
│  │  ┌──────────────────────────────┐  │  │
│  │  │ 🎮 Players              (1)  │  │  │  ← Player Slot
│  │  │ Tap to join as Player        │  │  │
│  │  └──────────────────────────────┘  │  │
│  │                                    │  │
│  └────────────────────────────────────┘  │
│                                          │
│  Players (5)                             │  ← Player List Header
│  ┌────────────────────────────────────┐  │
│  │ 👑 John Doe        🔵 BLUE Team   │  │  ← Player Item
│  │                    Master          │  │
│  ├────────────────────────────────────┤  │
│  │ 🎮 Jane Smith      🔵 BLUE Team   │  │  ← Player Item
│  │ [✓ You]            Player          │  │
│  ├────────────────────────────────────┤  │
│  │ 🎮 Bob Jones       🔵 BLUE Team   │  │  ← Player Item
│  │                    Player          │  │
│  ├────────────────────────────────────┤  │
│  │ 👑 Alice Johnson   🔴 RED Team    │  │  ← Player Item
│  │                    Master          │  │
│  ├────────────────────────────────────┤  │
│  │ 🎮 Charlie Brown   🔴 RED Team    │  │  ← Player Item
│  │                    Player          │  │
│  └────────────────────────────────────┘  │
│                                          │
└──────────────────────────────────────────┘
```

---

## 🔄 User Interactions

### Selecting a Role

```
User taps "👑 Master" on Blue Team
        ↓
System checks: "Is Blue Team already master?"
        ├─ YES → Show error: "Team already has a master!"
        └─ NO → 
             ├─ Update Firebase
             ├─ Update UI
             └─ Show "✓ You" badge
                     ↓
             All other devices see update in real-time
```

### Changing Teams

```
User currently: Blue Team, Master
User taps: "🎮 Players" on Red Team
        ↓
System updates in Firebase:
  ├─ Remove from Blue Team
  ├─ Add to Red Team as Player
  └─ Notify all devices
        ↓
All devices show updated team assignments
```

---

## 🎯 Visual Indicators

### Team Colors
```
Blue Team:     🔵 Blue color (#2196F3)
Red Team:      🔴 Red color (#F44336)
```

### Role Icons
```
Master:        👑 Crown emoji + Bold text
Player:        🎮 Game controller emoji + Regular text
```

### Status Badges
```
Your Player:   [✓ You] Green badge
Player Count:  [3] Gray number badge
Team Count:    [3 Players] Blue/Red badge
```

### Card States

**Master Slot:**
```
Available:
┌─────────────────────┐
│ 👑 Master           │
│ Tap to join         │
└─────────────────────┘

Taken by You:
┌─────────────────────┐
│ 👑 Master           │
│ [Your Name]  [You] │
└─────────────────────┘

Taken by Someone Else:
┌─────────────────────┐
│ 👑 Master           │
│ [Their Name]        │
└─────────────────────┘
```

**Player Slot:**
```
Selectable:
┌─────────────────────┐
│ 🎮 Players     (2)  │
│ Tap to join         │
└─────────────────────┘
```

---

## 🎨 Color Scheme

```
Primary Colors:
  Teal:        #00897B (Headers, AppBar)
  Light Teal:  #26A69A (Secondary)
  Bg Teal:     #E0F2F1 (Backgrounds)

Team Colors:
  Blue:        #2196F3
  Blue Light:  rgba(33, 150, 243, 0.1)
  Red:         #F44336
  Red Light:   rgba(244, 67, 54, 0.1)

Status Colors:
  Success:     #4CAF50 (You badge)
  Grey:        #999999 (Counts)
  White:       #FFFFFF (Cards)
```

---

## 🔔 Real-time Update Flow

### Device 1 (John) joins Blue Team as Master
```
Firebase Updated:
  games/123456/players/device-1/
    team: "blue"
    type: "master"

Device 1 Stream:
  ├─ Receives update
  ├─ Rebuilds UI
  └─ Shows John as Blue Master

Device 2 Stream:
  ├─ Receives update
  ├─ Rebuilds UI  
  └─ Shows John as Blue Master

Device 3 Stream:
  ├─ Receives update
  ├─ Rebuilds UI
  └─ Shows John as Blue Master

Result: All devices in sync
```

---

## 📱 Responsive Behavior

### Phone Layout (Vertical)
```
┌────────────────┐
│ Game 123456 ←  │
├────────────────┤
│ Choose Team    │
│                │
│ [BLUE TEAM]    │
│ Master: John   │
│ Players: Jane  │
│                │
│ [RED TEAM]     │
│ Master: Alice  │
│ Players: Charlie
│                │
│ Players (5)    │
│ - John (BLUE)  │
│ - Jane (BLUE)  │
│ - Bob (BLUE)   │
│ - Alice (RED)  │
│ - Charlie (RED)│
└────────────────┘
```

### Tablet Layout (Can scroll)
```
Similar but with more spacing
and larger touch targets
```

---

## 🎭 State Transitions

### Before Selecting Role
```
┌─────────────────────────────────────┐
│ All slots available                 │
│ No "You" badges shown               │
│ Can choose any team/role            │
│ No players in list yet              │
└─────────────────────────────────────┘
```

### After Selecting Blue Master
```
┌─────────────────────────────────────┐
│ Blue Master: You (with ✓ badge)     │
│ Blue Player: Available              │
│ Red Master: Available               │
│ Red Player: Available               │
│ You appear in player list           │
└─────────────────────────────────────┘
```

### After Others Join
```
┌─────────────────────────────────────┐
│ Blue Master: You                    │
│ Blue Player: 2/∞ (count shown)      │
│ Red Master: Someone (taken)         │
│ Red Player: 1/∞                     │
│ Full player list shown              │
└─────────────────────────────────────┘
```

---

## 🔴 Error States

### Master Slot Already Taken
```
User taps "👑 Master" (already has one)
        ↓
┌──────────────────────────┐
│ SNACKBAR ERROR:          │
│ "Team already has a      │
│  master!"                │
└──────────────────────────┘
        ↓
UI unchanged - user stays current role
```

### Firebase Connection Error
```
Stream error received
        ↓
┌──────────────────────────┐
│ Error message displayed  │
│ Retry button shown       │
└──────────────────────────┘
```

---

## 🎬 Animation Flow

### Joining a Role
```
User taps slot
  ↓ (Button visual feedback)
  ↓ Loading spinner shows
  ↓ Firebase updates
  ↓ Stream sends new data
  ↓ UI rebuilds with animation
  ↓ Player appears in list
  ↓ Loading spinner hides
  ✓ Done
```

---

## 📊 Data Flow Diagram

```
User Taps Slot
    ↓
PreGameScreen._selectTeamAndRole()
    ↓
GameService.updatePlayerRole()
    ↓
Firebase: games/{code}/players/{deviceId}
    ↓
Firebase Realtime Database Stream
    ↓
getGamePlayersStream() sends update
    ↓
StreamBuilder receives new List<GamePlayer>
    ↓
UI Rebuilds (setState)
    ↓
All players see update
```

---

## ✨ Polish Features

- Smooth transitions
- Loading states during updates
- Visual feedback on interaction
- Color-coded teams
- Clear role indicators
- Helpful error messages
- "You" badges for identification
- Team statistics
- Player count badges
- Scrollable player list
- Touch-friendly buttons (48px min)

---

## 🎮 Example Scenario

```
Step 1: Game created (Code: 123456)
┌──────────────────────────────┐
│ No players yet               │
│ All slots available          │
│ List empty                   │
└──────────────────────────────┘

Step 2: John (Device 1) joins Blue Master
┌──────────────────────────────┐
│ Blue Master: John [✓ You]    │
│ Blue Player: (available)     │
│ Red Master: (available)      │
│ Red Player: (available)      │
│ Players: John                │
└──────────────────────────────┘

Step 3: Jane (Device 2) joins Blue Player
┌──────────────────────────────┐
│ Blue Master: John            │
│ Blue Player: Jane [✓ You]    │
│ Red Master: (available)      │
│ Red Player: (available)      │
│ Players: John, Jane          │
└──────────────────────────────┘

Step 4: Alice (Device 3) joins Red Master
┌──────────────────────────────┐
│ Blue Master: John            │
│ Blue Player: Jane            │
│ Red Master: Alice [✓ You]    │
│ Red Player: (available)      │
│ Players: John, Jane, Alice   │
└──────────────────────────────┘
```

---

Perfect visual reference! All ready to build and deploy! 🚀

