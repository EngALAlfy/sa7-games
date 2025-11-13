# Game Screen - Visual Implementation Guide

## 🎮 GameScreen UI Layout

### Header Section:
```
┌─────────────────────────────────────┐
│  Game 123456                    [←] │  ← AppBar
├─────────────────────────────────────┤
│                                     │
│  🔵 Blue   ⚪ Neutral   🔴 Red    │  ← Word Counter
│   8         9           8          │
│                                     │
└─────────────────────────────────────┘
```

### Game Grid (5x5):
```
┌─────────────────────────────────────────┐
│  ┌──────┐ ┌──────┐ ┌──────┐ ... (5x)   │
│  │ 🍎   │ │ 🚀   │ │ 🎵   │           │
│  │ apple│ │rocket│ │ music│           │
│  └──────┘ └──────┘ └──────┘           │
│                                       │
│  ┌──────┐ ┌──────┐ ┌──────┐ ...      │
│  │ ☀️   │ │ 🌊   │ │ 🏔️   │         │
│  │ sun  │ │ ocean│ │mountain│         │
│  └──────┘ └──────┘ └──────┘           │
│                                       │
│  ... (5 rows total)                   │
│                                       │
└─────────────────────────────────────────┘
```

### Card States:

**Hidden (Tan/Beige):**
```
┌──────┐
│      │
│ 🍎   │
│apple │
└──────┘
```

**Revealed Blue (Blue background, white text):**
```
┌──────┐
│ • ∘  │
│ 🍎   │
│apple │
└──────┘
```

**Revealed Red (Red background, white text):**
```
┌──────┐
│ • ∘  │
│ 🚀   │
│rocket│
└──────┘
```

**Revealed Neutral (Grey background, white text):**
```
┌──────┐
│ • ∘  │
│ 🎵   │
│music │
└──────┘
```

---

## 🎯 Start Game Flow

### PreGameScreen (Before Start):
```
┌─────────────────────────────────┐
│ Game 123456              [←]    │
├─────────────────────────────────┤
│                                 │
│ Choose Your Team & Role         │
│                                 │
│ ┌──────────────────────────────┐│
│ │ ▶ START GAME (Creator only)  ││ ← Only visible to creator
│ └──────────────────────────────┘│
│                                 │
│ ┌─ BLUE TEAM [2 Players] ──┐   │
│ │ 👑 Master: John [You]     │   │
│ │ 🎮 Players: 1             │   │
│ └───────────────────────────┘   │
│                                 │
│ ┌─ RED TEAM [2 Players] ───┐   │
│ │ 👑 Master: Alice          │   │
│ │ 🎮 Players: 1             │   │
│ └───────────────────────────┘   │
│                                 │
│ Players (4)                     │
│ 👑 John - BLUE [You]           │
│ 👑 Alice - RED                 │
│ 🎮 Jane - BLUE                 │
│ 🎮 Bob - RED                   │
│                                 │
└─────────────────────────────────┘
```

### Tap "Start Game":
```
Loading indicator appears:
┌──────────────────────────────────┐
│  ⏳ Starting...                   │
└──────────────────────────────────┘

Process:
1. Fetch 25 random words ✓
2. Split: 8 blue, 8 red, 9 neutral ✓
3. Save to Firebase ✓
4. Update status ✓
5. Navigate to GameScreen ✓
```

### GameScreen (After Start):
```
┌─────────────────────────────────┐
│ Game 123456              [←]    │
├─────────────────────────────────┤
│                                 │
│ 🔵 Blue  ⚪ Neutral  🔴 Red    │
│  8        9          8         │
│                                 │
│ ┌─────────────────────────────┐ │
│ │ ┌──┐ ┌──┐ ┌──┐ ┌──┐ ┌──┐   │ │
│ │ │  │ │  │ │  │ │  │ │  │   │ │
│ │ │🍎│ │🚀│ │🎵│ │☀ │ │🌊│   │ │
│ │ └──┘ └──┘ └──┘ └──┘ └──┘   │ │
│ │                             │ │
│ │ ┌──┐ ┌──┐ ┌──┐ ┌──┐ ┌──┐   │ │
│ │ │🏔│ │🎭│ │🌙│ │📚│ │🎨│   │ │
│ │ └──┘ └──┘ └──┘ └──┘ └──┘   │ │
│ │                             │ │
│ │ ┌──┐ ┌──┐ ┌──┐ ┌──┐ ┌──┐   │ │
│ │ │🌺│ │🌻│ │🎸│ │🎯│ │🚂│   │ │
│ │ └──┘ └──┘ └──┘ └──┘ └──┘   │ │
│ │                             │ │
│ │ ┌──┐ ┌──┐ ┌──┐ ┌──┐ ┌──┐   │ │
│ │ │🏖│ │🍕│ │⚽│ │🎪│ │🌳│   │ │
│ │ └──┘ └──┘ └──┘ └──┘ └──┘   │ │
│ │                             │ │
│ │ ┌──┐ ┌──┐ ┌──┐ ┌──┐ ┌──┐   │ │
│ │ │🎓│ │🔥│ │❄ │ │⚡│ │💎│   │ │
│ │ └──┘ └──┘ └──┘ └──┘ └──┘   │ │
│ │                             │ │
│ └─────────────────────────────┘ │
│                                 │
└─────────────────────────────────┘
```

---

## 📊 Card Reveal Animation

### User taps card:
```
Before (Hidden):
┌──────┐
│      │
│ 🍎   │
│apple │
└──────┘
(Tan background)

↓ [TAP]

After (Revealed):
┌──────┐
│ •    │
│ 🍎   │
│apple │
└──────┘
(Blue background)
```

---

## 🔄 Real-time Updates

### Device 1 (Creator) starts game:
```
Firebase Update:
games/123456/
  status: "waiting" → "started"
  words: {
    all: [25 random words],
    blue: [8 words],
    red: [8 words],
    neutral: [9 words]
  }
  grid: [shuffled 25 words]
```

### Both devices receive update:
```
Device 1:
getGameStream() emits new data
  → Rebuild GameScreen
  → Display grid

Device 2:
getGameStream() emits new data
  → Rebuild GameScreen
  → Display same grid
  → Both show identical layout
```

---

## 🎨 Color Mapping

```
Card Type    Color         Hex       Usage
─────────────────────────────────────────
Hidden       Tan/Beige     #FAE5D3   Not revealed
Blue         Blue          #2196F3   Team 1 answers
Red          Red           #F44336   Team 2 answers
Neutral      Grey          #808080   Neutral cards
```

---

## 📱 Responsive Behavior

### Phone (Vertical):
```
5x5 grid fits on screen
Cards: ~60px each
Spacing: 8px between cards
Scrollable if needed
```

### Tablet (Larger):
```
5x5 grid has more space
Cards: ~80px each
Spacing: 12px between cards
All visible without scroll
```

---

## 🎯 Interaction Flow

```
User Action          System Response
─────────────────────────────────
Tap Hidden Card   → Reveal color
Tap Revealed      → Toggle reveal
                    (hide again)
Long press        → (Optional)
                    Show word info
```

---

## 📊 Firebase Data Flow

```
Start Game
    ↓
GameService.startGame()
    ├─ getAllWords()
    │  └─ Fetch from: words/[]
    │
    ├─ _selectRandomWords()
    │  └─ Shuffle & take first 25
    │
    ├─ Split into teams
    │  ├─ [0:8]   → blue
    │  ├─ [8:16]  → red
    │  └─ [16:25] → neutral
    │
    └─ Update Firebase
       └─ games/123456/
          ├─ status: "started"
          ├─ startedAt: now()
          └─ words: {...}
    ↓
All devices
    └─ getGameStream()
       └─ Receive updated data
          └─ Rebuild UI
             └─ Display grid
```

---

## ✨ Summary

**GameScreen provides:**
✅ 5x5 interactive word grid
✅ Color-coded team assignments
✅ Real-time synchronization
✅ Beautiful card reveal animation
✅ Word counter display
✅ Responsive design
✅ Professional UI

**Perfect for Codenames gameplay!** 🎮

---

Generated: November 13, 2025

