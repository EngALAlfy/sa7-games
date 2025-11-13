/// Enum for player types
enum PlayerType {
  player,
  master,
}

/// Enum for teams
enum TeamColor {
  blue,
  red,
}

/// Model for a player in a game
class GamePlayer {
  final String deviceId;
  final String name;
  final TeamColor team;
  final PlayerType type;
  final DateTime joinedAt;

  GamePlayer({
    required this.deviceId,
    required this.name,
    required this.team,
    required this.type,
    required this.joinedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'deviceId': deviceId,
      'name': name,
      'team': team.toString().split('.').last,
      'type': type.toString().split('.').last,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  factory GamePlayer.fromMap(String deviceId, Map<dynamic, dynamic> map) {
    return GamePlayer(
      deviceId: deviceId,
      name: map['name'] ?? '',
      team: map['team'] == 'red' ? TeamColor.red : TeamColor.blue,
      type: map['type'] == 'master' ? PlayerType.master : PlayerType.player,
      joinedAt: DateTime.parse(map['joinedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

/// Model for a game
class Game {
  final String gameCode;
  final String createdBy;
  final String createdByName;
  final DateTime createdAt;
  final String status; // waiting, started, completed
  final List<GamePlayer> players;
  final List<Map<String, dynamic>> rounds;

  Game({
    required this.gameCode,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
    required this.status,
    required this.players,
    required this.rounds,
  });

  /// Get players by team
  List<GamePlayer> getPlayersByTeam(TeamColor team) {
    return players.where((p) => p.team == team).toList();
  }

  /// Check if team has a master
  bool hasTeamMaster(TeamColor team) {
    return getPlayersByTeam(team).any((p) => p.type == PlayerType.master);
  }

  /// Get master of a team
  GamePlayer? getTeamMaster(TeamColor team) {
    try {
      return getPlayersByTeam(team).firstWhere((p) => p.type == PlayerType.master);
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'gameCode': gameCode,
      'createdBy': createdBy,
      'createdByName': createdByName,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
      'rounds': rounds,
    };
  }
}

