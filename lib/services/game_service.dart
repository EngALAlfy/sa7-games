import 'package:firebase_database/firebase_database.dart';
import 'dart:math';
import 'package:sa7/services/user_service.dart';

class GameService {
  static GameService? _instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  GameService._internal();

  /// Singleton factory constructor
  factory GameService() {
    _instance ??= GameService._internal();
    return _instance!;
  }

  /// Get the singleton instance directly
  static GameService get instance {
    _instance ??= GameService._internal();
    return _instance!;
  }

  /// Generate a short unique game code (6 characters: uppercase + digits)
  String _generateGameCode() {
    const characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(6, (index) => characters[random.nextInt(characters.length)]).join();
  }

  /// Create a new game and return the game code
  Future<String?> createNewGame() async {
    try {
      final gameCode = _generateGameCode();
      final deviceId = UserService.instance.deviceId;
      final userName = UserService.instance.userName;

      if (deviceId == null || userName == null) {
        print('Error: Device ID or User Name not found');
        return null;
      }

      final gameData = {
        'gameCode': gameCode,
        'createdBy': deviceId,
        'createdByName': userName,
        'createdAt': DateTime.now().toIso8601String(),
        'players': {
          deviceId: {
            'name': userName,
            'joinedAt': DateTime.now().toIso8601String(),
            'status': 'active',
          }
        },
        'status': 'waiting', // waiting, started, completed
        'rounds': [],
      };

      final ref = _database.ref('games/$gameCode');
      await ref.set(gameData);

      print('Game created with code: $gameCode');
      return gameCode;
    } catch (e) {
      print('Error creating game: $e');
      return null;
    }
  }

  /// Join a game using game code
  Future<bool> joinGame(String gameCode) async {
    try {
      final deviceId = UserService.instance.deviceId;
      final userName = UserService.instance.userName;

      if (deviceId == null || userName == null) {
        print('Error: Device ID or User Name not found');
        return false;
      }

      final ref = _database.ref('games/$gameCode');
      final snapshot = await ref.get();

      if (!snapshot.exists) {
        print('Game not found: $gameCode');
        return false;
      }

      // Add player to the game
      await ref.child('players/$deviceId').set({
        'name': userName,
        'joinedAt': DateTime.now().toIso8601String(),
        'status': 'active',
      });

      print('Successfully joined game: $gameCode');
      return true;
    } catch (e) {
      print('Error joining game: $e');
      return false;
    }
  }

  /// Get all games created by current user
  Future<List<Map<String, dynamic>>> getUserGames() async {
    try {
      final deviceId = UserService.instance.deviceId;

      if (deviceId == null) {
        return [];
      }

      final ref = _database.ref('games');
      final snapshot = await ref.get();

      if (!snapshot.exists) {
        return [];
      }

      final games = <Map<String, dynamic>>[];
      final Map<dynamic, dynamic> gamesData = snapshot.value as Map<dynamic, dynamic>;

      gamesData.forEach((gameCode, gameData) {
        final Map<String, dynamic> game = Map<String, dynamic>.from(gameData as Map);
        final players = game['players'] as Map?;

        if (players != null && players.containsKey(deviceId)) {
          game['gameCode'] = gameCode;
          games.add(game);
        }
      });

      return games;
    } catch (e) {
      print('Error fetching user games: $e');
      return [];
    }
  }

  /// Get game details by code
  Future<Map<String, dynamic>?> getGameByCode(String gameCode) async {
    try {
      final ref = _database.ref('games/$gameCode');
      final snapshot = await ref.get();

      if (!snapshot.exists) {
        return null;
      }

      final game = Map<String, dynamic>.from(snapshot.value as Map);
      game['gameCode'] = gameCode;
      return game;
    } catch (e) {
      print('Error fetching game: $e');
      return null;
    }
  }

  /// Stream of user games for real-time updates
  Stream<List<Map<String, dynamic>>> getUserGamesStream() {
    final deviceId = UserService.instance.deviceId;

    if (deviceId == null) {
      return Stream.value([]);
    }

    return _database.ref('games').onValue.map((event) {
      final games = <Map<String, dynamic>>[];

      if (event.snapshot.exists) {
        final Map<dynamic, dynamic> gamesData = event.snapshot.value as Map<dynamic, dynamic>;

        gamesData.forEach((gameCode, gameData) {
          final Map<String, dynamic> game = Map<String, dynamic>.from(gameData as Map);
          final players = game['players'] as Map?;

          if (players != null && players.containsKey(deviceId)) {
            game['gameCode'] = gameCode;
            games.add(game);
          }
        });
      }

      return games;
    });
  }
}

