import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class UserService {
  static const String _userNameKey = 'user_name';
  static const String _deviceIdKey = 'device_id';
  static const String _userInitializedKey = 'user_initialized';

  static UserService? _instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  late SharedPreferences _prefs;

  UserService._internal();

  /// Singleton factory constructor
  factory UserService() {
    _instance ??= UserService._internal();
    return _instance!;
  }

  /// Get the singleton instance directly
  static UserService get instance {
    _instance ??= UserService._internal();
    return _instance!;
  }

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Check if user is already initialized (has entered name before)
  bool get isUserInitialized => _prefs.getBool(_userInitializedKey) ?? false;

  /// Get stored user name
  String? get userName => _prefs.getString(_userNameKey);

  /// Get stored device ID
  String? get deviceId => _prefs.getString(_deviceIdKey);

  /// Save user data for first time login
  Future<bool> saveUserData(String name) async {
    try {
      // Generate unique device ID if not exists
      String? deviceId = _prefs.getString(_deviceIdKey);
      if (deviceId == null) {
        deviceId = const Uuid().v4();
        await _prefs.setString(_deviceIdKey, deviceId);
      }

      // Save user name locally
      await _prefs.setString(_userNameKey, name);
      await _prefs.setBool(_userInitializedKey, true);

      // Save to Firebase Realtime Database
      await _saveToFirebase(name, deviceId);

      return true;
    } catch (e) {
      print('Error saving user data: $e');
      return false;
    }
  }

  /// Save user data to Firebase Realtime Database
  Future<void> _saveToFirebase(String name, String deviceId) async {
    try {
      final ref = _database.ref('users/$deviceId');
      await ref.set({
        'name': name,
        'deviceId': deviceId,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error saving to Firebase: $e');
      rethrow;
    }
  }

  /// Update user name (and Firebase)
  Future<bool> updateUserName(String newName) async {
    try {
      await _prefs.setString(_userNameKey, newName);

      final deviceId = _prefs.getString(_deviceIdKey);
      if (deviceId != null) {
        await _saveToFirebase(newName, deviceId);
      }

      return true;
    } catch (e) {
      print('Error updating user name: $e');
      return false;
    }
  }

  /// Clear all user data
  Future<bool> clearUserData() async {
    try {
      await _prefs.remove(_userNameKey);
      await _prefs.remove(_deviceIdKey);
      await _prefs.remove(_userInitializedKey);
      return true;
    } catch (e) {
      print('Error clearing user data: $e');
      return false;
    }
  }
}

