import 'package:firebase_database/firebase_database.dart';
import 'dart:math';
import 'package:sa7/models/game.dart';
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

  /// Generate a short unique game code (6 digits: numbers only)
  String _generateGameCode() {
    const characters = '0123456789';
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

  /// Update player's team and role
  Future<bool> updatePlayerRole(
    String gameCode,
    String deviceId,
    TeamColor team,
    PlayerType type,
  ) async {
    try {
      // Check if trying to be master
      if (type == PlayerType.master) {
        // Check if team already has a master
        final gameRef = _database.ref('games/$gameCode/players');
        final snapshot = await gameRef.get();

        if (snapshot.exists) {
          final Map<dynamic, dynamic> playersData = snapshot.value as Map<dynamic, dynamic>;

          for (var entry in playersData.entries) {
            final player = entry.value as Map?;
            if (player != null) {
              final playerTeam = player['team'] as String?;
              final playerType = player['type'] as String?;

              // If another player is already master of this team, deny
              if (playerTeam == team.toString().split('.').last &&
                  playerType == 'master' &&
                  entry.key != deviceId) {
                print('Team already has a master');
                return false;
              }
            }
          }
        }
      }

      // Update the player
      final ref = _database.ref('games/$gameCode/players/$deviceId');
      await ref.update({
        'team': team.toString().split('.').last,
        'type': type.toString().split('.').last,
      });

      return true;
    } catch (e) {
      print('Error updating player role: $e');
      return false;
    }
  }

  /// Get game players as a list
  Future<List<GamePlayer>> getGamePlayers(String gameCode) async {
    try {
      final ref = _database.ref('games/$gameCode/players');
      final snapshot = await ref.get();

      if (!snapshot.exists) {
        return [];
      }

      final players = <GamePlayer>[];
      final Map<dynamic, dynamic> playersData = snapshot.value as Map<dynamic, dynamic>;

      playersData.forEach((deviceId, playerData) {
        final player = GamePlayer.fromMap(deviceId as String, playerData as Map);
        players.add(player);
      });

      return players;
    } catch (e) {
      print('Error fetching game players: $e');
      return [];
    }
  }

  /// Get game players stream for real-time updates
  Stream<List<GamePlayer>> getGamePlayersStream(String gameCode) {
    return _database.ref('games/$gameCode/players').onValue.map((event) {
      final players = <GamePlayer>[];

      if (event.snapshot.exists) {
        final Map<dynamic, dynamic> playersData = event.snapshot.value as Map<dynamic, dynamic>;

        playersData.forEach((deviceId, playerData) {
          final player = GamePlayer.fromMap(deviceId as String, playerData as Map);
          players.add(player);
        });
      }

      return players;
    });
  }

  /// Check if current user is master of a team
  Future<bool> isUserMasterOfTeam(String gameCode, TeamColor team) async {
    try {
      final deviceId = UserService.instance.deviceId;
      if (deviceId == null) return false;

      final ref = _database.ref('games/$gameCode/players/$deviceId');
      final snapshot = await ref.get();

      if (!snapshot.exists) return false;

      final playerData = snapshot.value as Map?;
      return playerData?['team'] == team.toString().split('.').last &&
          playerData?['type'] == 'master';
    } catch (e) {
      return false;
    }
  }

  /// Get team master
  Future<GamePlayer?> getTeamMaster(String gameCode, TeamColor team) async {
    try {
      final players = await getGamePlayers(gameCode);
      final teamPlayers = players.where((p) => p.team == team).toList();
      final masters = teamPlayers.where((p) => p.type == PlayerType.master).toList();

      if (masters.isEmpty) return null;
      return masters.first;
    } catch (e) {
      print('Error getting team master: $e');
      return null;
    }
  }

  /// Fetch all words from Firebase
  Future<List<String>> getAllWords() async {
    try {
      final ref = _database.ref('words');
      final snapshot = await ref.get();

      if (!snapshot.exists) {
        print('No words collection found');
        return [];
      }

      final wordsList = List<String>.from(snapshot.value as List);
      return wordsList;
    } catch (e) {
      print('Error fetching words: $e');
      return [];
    }
  }

  /// Select random words for the game (25 total: 8 blue, 8 red, 9 neutral)
  List<String> _selectRandomWords(List<String> allWords) {
    final random = Random();
    final shuffled = List<String>.from(allWords)..shuffle(random);
    return shuffled.take(25).toList();
  }

  /// Start a game and set up the word grid
  Future<bool> startGame(String gameCode) async {
    try {
      // Fetch all available words from Firebase
      final allWords = await getAllWords();
      if (allWords.isEmpty) {
        print('No words available to start game');
        return false;
      }

      // Select 25 random words
      final gameWords = _selectRandomWords(allWords);

      // Split words: 8 blue, 8 red, 9 neutral
      final blueWords = gameWords.sublist(0, 8);
      final redWords = gameWords.sublist(8, 16);
      final neutralWords = gameWords.sublist(16, 25);

      // Initialize revealed flags (all false)
      final revealed = List<bool>.filled(gameWords.length, false);

      // Set initial turn to blue and phase to 'hint'
      final initialTurn = 'blue';

      // Update game status and save words to Firebase
      final ref = _database.ref('games/$gameCode');
      await ref.update({
        'status': 'started',
        'startedAt': DateTime.now().toIso8601String(),
        'words': {
          'all': gameWords,
          'blue': blueWords,
          'red': redWords,
          'neutral': neutralWords,
        },
        'grid': gameWords, // The 5x5 grid display order
        'revealed': revealed,
        'turn': initialTurn,
        'phase': 'hint',
        'currentHint': null,
      });

      print('Game started with words');
      return true;
    } catch (e) {
      print('Error starting game: $e');
      return false;
    }
  }

  /// Send a hint from the master for a team; only allowed during hint phase and by master
  Future<bool> sendHint(String gameCode, String team, String hintWord, int count) async {
    try {
      final deviceId = UserService.instance.deviceId;
      if (deviceId == null) return false;

      // Verify it's the correct phase and turn
      final gameRef = _database.ref('games/$gameCode');
      final snapshot = await gameRef.get();
      if (!snapshot.exists) return false;
      final game = Map<String, dynamic>.from(snapshot.value as Map);
      final turn = game['turn'] as String?;
      final phase = game['phase'] as String?;

      if (turn != team || phase != 'hint') {
        print('Not allowed to send hint at this time');
        return false;
      }

      // Verify sender is master of the team
      final playerSnapshot = await _database.ref('games/$gameCode/players/$deviceId').get();
      if (!playerSnapshot.exists) return false;
      final playerData = playerSnapshot.value as Map;
      if (playerData['type'] != 'master' || playerData['team'] != team) {
        print('Only master of the team can send hint');
        return false;
      }

      // Set currentHint and switch to guess phase
      await gameRef.update({
        'currentHint': {
          'word': hintWord,
          'count': count,
          'from': deviceId,
          'team': team,
          'ts': DateTime.now().toIso8601String(),
        },
        'phase': 'guess',
        'remainingGuesses': count + 1,
      });

      return true;
    } catch (e) {
      print('Error sending hint: $e');
      return false;
    }
  }

  /// Reveal a card at index (mark revealed = true). Returns the card owner type (blue/red/neutral) or null on error
  Future<String?> revealCard(String gameCode, int index, String guessingTeam) async {
    try {
      final ref = _database.ref('games/$gameCode');
      final snapshot = await ref.get();
      if (!snapshot.exists) return null;
      final game = Map<String, dynamic>.from(snapshot.value as Map);

      final grid = List<String>.from(game['grid'] as List);
      if (index < 0 || index >= grid.length) return null;
      final word = grid[index];

      // Determine which set contains the word
      final blue = (game['words']?['blue'] as List?) ?? [];
      final red = (game['words']?['red'] as List?) ?? [];

      String owner = 'neutral';
      if (blue.contains(word)) owner = 'blue';
      if (red.contains(word)) owner = 'red';

      // Update revealed index
      final revealed = List<bool>.from(game['revealed'] as List? ?? List.filled(grid.length, false));
      if (revealed[index] == true) {
        return owner; // already revealed
      }
      revealed[index] = true;

      // Update revealed
      await ref.update({'revealed': revealed});

      // Handle guessing rules: decrease remainingGuesses if correct, end turn on wrong guess
      final remaining = (game['remainingGuesses'] as int?) ?? 0;

      if (owner == guessingTeam) {
        // correct guess
        final newRemaining = (remaining > 0) ? remaining - 1 : 0;
        await ref.update({'remainingGuesses': newRemaining});

        // if no remaining guesses, end turn automatically
        if (newRemaining <= 0) {
          final next = guessingTeam == 'blue' ? 'red' : 'blue';
          await ref.update({
            'turn': next,
            'phase': 'hint',
            'currentHint': null,
            'remainingGuesses': null,
          });
        }
      } else {
        // wrong guess -> immediately end turn and rotate
        final next = guessingTeam == 'blue' ? 'red' : 'blue';
        await ref.update({
          'turn': next,
          'phase': 'hint',
          'currentHint': null,
          'remainingGuesses': null,
        });
      }

      return owner;
    } catch (e) {
      print('Error revealing card: $e');
      return null;
    }
  }

  /// End current guessing phase and rotate turn to the other team
  Future<bool> endTurn(String gameCode) async {
    try {
      final ref = _database.ref('games/$gameCode');
      final snapshot = await ref.get();
      if (!snapshot.exists) return false;
      final game = Map<String, dynamic>.from(snapshot.value as Map);

      final turn = game['turn'] as String? ?? 'blue';
      final next = turn == 'blue' ? 'red' : 'blue';

      await ref.update({
        'turn': next,
        'phase': 'hint',
        'currentHint': null,
        'remainingGuesses': null,
      });

      return true;
    } catch (e) {
      print('Error ending turn: $e');
      return false;
    }
  }

  Stream<Map<String, dynamic>?> getGameStream(String gameCode) {
    return _database.ref('games/$gameCode').onValue.map((event) {
      final value = event.snapshot.value;
      if (value != null && value is Map) {
        // Convert LinkedMap<Object?, Object?> to Map<String, dynamic>
        return Map<String, dynamic>.from(
            value.map((key, val) => MapEntry(key.toString(), val))
        );
      }
      return null;
    });
  }
}
