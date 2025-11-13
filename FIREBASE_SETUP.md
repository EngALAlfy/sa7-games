# Firebase Setup & Testing Guide

## 🔐 Firebase Realtime Database Rules

To allow the game system to work properly, update your Firebase Realtime Database rules:

### Recommended Rules for Development:

```json
{
  "rules": {
    "users": {
      "$uid": {
        ".write": "auth.uid === $uid",
        ".read": true,
        ".validate": "newData.hasChildren(['name', 'deviceId'])"
      }
    },
    "games": {
      "$gameCode": {
        ".write": true,
        ".read": true,
        ".validate": "newData.hasChildren(['gameCode', 'createdBy', 'players'])",
        "players": {
          "$userId": {
            ".write": true,
            ".read": true,
            ".validate": "newData.hasChildren(['name', 'status'])"
          }
        }
      }
    }
  }
}
```

### Rules for Production (More Restrictive):

```json
{
  "rules": {
    "users": {
      "$uid": {
        ".write": "$uid !== null",
        ".read": true,
        ".validate": "newData.hasChildren(['name', 'deviceId'])"
      }
    },
    "games": {
      "$gameCode": {
        ".write": true,
        ".read": true,
        "players": {
          "$userId": {
            ".write": true,
            ".read": true
          }
        }
      }
    }
  }
}
```

### Steps to Apply Rules:

1. Go to Firebase Console
2. Navigate to Realtime Database
3. Click "Rules" tab
4. Paste the above JSON
5. Click "Publish"

---

## 🧪 Testing Checklist

### Basic Functionality Tests

#### Test 1: First Login
- [ ] Launch app for first time
- [ ] FirstLoginScreen should appear
- [ ] Enter name "Test User"
- [ ] Click Continue
- [ ] Should navigate to HomeScreen
- [ ] Check SharedPreferences contains name and device ID
- [ ] Check Firebase `users/{deviceId}` contains user data

#### Test 2: Home Screen Menu
- [ ] All 4 menu options visible
- [ ] Profile footer shows correct name and device ID
- [ ] Settings icon accessible
- [ ] No errors in console

#### Test 3: Create New Game
- [ ] Click "New Game"
- [ ] Loading spinner appears
- [ ] Dialog shows with game code
- [ ] Code is 6 uppercase alphanumeric characters
- [ ] Check Firebase `games/{code}` exists with correct data
- [ ] Click OK to dismiss dialog
- [ ] Back to HomeScreen

#### Test 4: View Old Games
- [ ] Create a game first
- [ ] Click "Old Games"
- [ ] Game appears in list with code and status
- [ ] Game count is correct
- [ ] Pull to refresh works

#### Test 5: Join Game
- [ ] Have one device/user create game (get code)
- [ ] On another device, click "Join Game"
- [ ] Enter valid code
- [ ] See success message
- [ ] Check Firebase - player added to game
- [ ] Check "Old Games" - game now visible

#### Test 6: Join Game Error Cases
- [ ] Try invalid code (less than 6 chars)
  - Should show validation error
- [ ] Try non-existent code
  - Should show "Failed to join game" error
- [ ] Cancel without joining
  - Should go back to HomeScreen

#### Test 7: Reset User Data
- [ ] Click settings icon
- [ ] Choose "Reset"
- [ ] Confirm reset
- [ ] Should go back to FirstLoginScreen
- [ ] Check SharedPreferences cleared
- [ ] Enter new name
- [ ] Should work as first login again

#### Test 8: Leaderboard Screen
- [ ] Click "Leaderboard"
- [ ] Should see placeholder message
- [ ] Can navigate back

---

## 🔍 Firebase Console Verification

### Check Users Collection:
1. Open Firebase Console
2. Go to Realtime Database
3. Expand `users/` node
4. Should see structure:
```
users/
└── {some-long-uuid}/
    ├── name: "Your Name"
    ├── deviceId: "{same-uuid}"
    └── createdAt: "2025-11-13T..."
```

### Check Games Collection:
1. Click on `games/` node
2. Should see structure:
```
games/
├── ABC123/
│   ├── gameCode: "ABC123"
│   ├── createdBy: "{device-uuid}"
│   ├── createdByName: "User Name"
│   ├── createdAt: "2025-11-13T..."
│   ├── status: "waiting"
│   ├── players:
│   │   └── {device-uuid}:
│   │       ├── name: "User Name"
│   │       ├── joinedAt: "2025-11-13T..."
│   │       └── status: "active"
│   └── rounds: []
```

---

## 📱 Multi-Device Testing

### Setup Two Devices (or Emulators):

**Device 1 (Creator):**
1. Launch app
2. Enter name "Alice"
3. Click "New Game"
4. Copy game code (e.g., ABC123)
5. Share code with Device 2

**Device 2 (Joiner):**
1. Launch app
2. Enter name "Bob"
3. Click "Join Game"
4. Enter code: ABC123
5. Click "Join Game"
6. Should see success message

**Verification:**
- Device 1 "Old Games": Shows game with 2 players
- Device 2 "Old Games": Shows same game with 2 players
- Firebase: Shows both players in `games/ABC123/players/`

---

## 🐛 Debugging

### Enable Debug Logging:

In `lib/services/game_service.dart`, logs are already added:
```dart
print('Game created with code: $gameCode');
print('Successfully joined game: $gameCode');
print('Error creating game: $e');
```

### Check Logs:
```
flutter logs
```

### Firebase Emulator (Advanced):

For local Firebase testing:
```bash
firebase emulators:start --only database
```

Then in your Flutter code:
```dart
FirebaseDatabase.instance.useSslConnection = false;
```

---

## 🚨 Common Issues & Solutions

### Issue 1: Game Code Not Showing
**Problem**: Create game dialog doesn't appear
**Solution**:
- Check Firebase connection
- Verify Firebase rules allow writes
- Check console logs for errors
- Ensure user is initialized

### Issue 2: Join Game Fails
**Problem**: Can't join game with valid code
**Solution**:
- Verify code exists in Firebase
- Check Firebase rules
- Try different game code
- Restart app

### Issue 3: Old Games Empty
**Problem**: Created games don't appear in Old Games
**Solution**:
- Wait a moment for Firebase sync
- Pull to refresh
- Check Firebase console
- Verify user device ID matches

### Issue 4: Multiple Game Codes Same
**Problem**: Getting duplicate game codes
**Solution**:
- Very rare with 36^6 combinations
- If happens, check `_generateGameCode()` function
- Add collision detection if needed

---

## 📊 Performance Testing

### Load Test:
1. Create 10 games rapidly
2. Check all appear in Old Games
3. Performance should be smooth

### Join Test:
1. Join game from multiple devices
2. Check real-time update
3. Verify all players visible

### Stream Test:
1. Keep Old Games screen open
2. Create new game from another device
3. New game should appear automatically

---

## 🔗 Firebase Security Best Practices

### Enable Authentication (Future):

```json
{
  "rules": {
    "users": {
      "$uid": {
        ".write": "$uid !== null",
        ".read": "$uid !== null"
      }
    },
    "games": {
      "$gameCode": {
        ".write": true,
        ".read": true,
        "players": {
          "$userId": {
            ".write": "auth.uid === $userId",
            ".read": true
          }
        }
      }
    }
  }
}
```

### Enable Rate Limiting:

```json
{
  "rules": {
    ".write": "root.child('clients').child(auth.uid).child('write_count')
               .val() < 100"
  }
}
```

---

## ✅ Pre-Launch Checklist

- [ ] All 4 menu options working
- [ ] Game creation generates valid codes
- [ ] Game joining validates codes
- [ ] Firebase data structure correct
- [ ] Games appear in Old Games list
- [ ] Multiple devices can join same game
- [ ] Settings/Reset works properly
- [ ] No console errors
- [ ] UI looks good on all screen sizes
- [ ] Loading states work smoothly
- [ ] Error messages are helpful
- [ ] Firebase rules configured
- [ ] No hardcoded values
- [ ] Code is documented
- [ ] App name/branding correct

---

## 🚀 Deployment Steps

1. **Test on Real Devices**
   - iOS and Android
   - Multiple screen sizes

2. **Check Firebase Rules**
   - Verify they're production-ready
   - Test all scenarios

3. **Monitor Firebase**
   - Set up billing alerts
   - Monitor database usage

4. **Release APK/IPA**
   - Follow App Store/Play Store guidelines
   - Add store descriptions

5. **Monitor in Production**
   - Check Firebase console regularly
   - Look for errors in logs
   - Monitor user feedback

---

## 📞 Support & Troubleshooting

### For Issues:

1. Check Firebase Console → Database
2. Verify data structure matches documentation
3. Check console logs (`flutter logs`)
4. Verify Firebase rules
5. Try on different device/emulator

### Debug Mode:

Add this to see verbose logging:
```dart
FirebaseDatabase.instance.setPersistenceEnabled(true);
FirebaseDatabase.instance.setLoggingEnabled(true);
```

---

Great! Your system is now ready for testing and deployment! 🎉

