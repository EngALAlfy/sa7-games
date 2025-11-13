import 'package:flutter/material.dart';
import 'package:sa7/models/game.dart';
import 'package:sa7/services/game_service.dart';
import 'package:sa7/services/user_service.dart';

class PreGameScreen extends StatefulWidget {
  final String gameCode;

  const PreGameScreen({
    super.key,
    required this.gameCode,
  });

  @override
  State<PreGameScreen> createState() => _PreGameScreenState();
}

class _PreGameScreenState extends State<PreGameScreen> {
  late Stream<List<GamePlayer>> _playersStream;
  late Stream<Map<String, dynamic>?> _gameStream;
  bool _isUpdating = false;
  String? _gameCreatorId;
  bool _isStarting = false;

  @override
  void initState() {
    super.initState();
    _playersStream = GameService.instance.getGamePlayersStream(widget.gameCode);
    _gameStream = GameService.instance.getGameStream(widget.gameCode);
    _loadGameCreator();
    _watchGameStatus();
  }

  Future<void> _loadGameCreator() async {
    final gameData = await GameService.instance.getGameByCode(widget.gameCode);
    if (gameData != null && mounted) {
      setState(() {
        _gameCreatorId = gameData['createdBy'] as String?;
      });
    }
  }

  void _watchGameStatus() {
    _gameStream.listen((gameData) {
      if (gameData != null && mounted) {
        final status = gameData['status'] as String?;
        // If game status changed to "started", navigate to game screen
        if (status == 'started') {
          Navigator.of(context).pushReplacementNamed(
            '/game',
            arguments: widget.gameCode,
          );
        }
      }
    });
  }

  Future<void> _handleStartGame() async {
    if (_isStarting) return;

    setState(() {
      _isStarting = true;
    });

    try {
      final success = await GameService.instance.startGame(widget.gameCode);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Game started!'),
              duration: Duration(seconds: 1),
            ),
          );
          // Navigate to game screen
          Navigator.of(context).pushReplacementNamed(
            '/game',
            arguments: widget.gameCode,
          );
        } else {
          _showErrorDialog('Failed to start game. Please try again.');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error starting game: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isStarting = false;
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectTeamAndRole(TeamColor team, PlayerType type) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      final success = await GameService.instance.updatePlayerRole(
        widget.gameCode,
        UserService.instance.deviceId!,
        team,
        type,
      );

      if (mounted) {
        if (!success && type == PlayerType.master) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('This team already has a master!'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Game ${widget.gameCode}'),
        backgroundColor: const Color(0xFF00897B),
      ),
      body: StreamBuilder<List<GamePlayer>>(
        stream: _playersStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00897B)),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final players = snapshot.data ?? [];
          final bluePlayers = players.where((p) => p.team == TeamColor.blue).toList();
          final redPlayers = players.where((p) => p.team == TeamColor.red).toList();
          final currentUserDevice = UserService.instance.deviceId;
          final isCreator = _gameCreatorId == currentUserDevice;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Text(
                    'Choose Your Team & Role',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF00897B),
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Start Game Button (Creator Only)
                  if (isCreator)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: ElevatedButton.icon(
                        onPressed: _isStarting ? null : _handleStartGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00897B),
                          disabledBackgroundColor: Colors.grey[400],
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _isStarting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.play_arrow),
                        label: Text(
                          _isStarting ? 'Starting...' : 'Start Game',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                  // Blue Team Card
                  _buildTeamCard(
                    context: context,
                    team: TeamColor.blue,
                    players: bluePlayers,
                    currentUserDevice: currentUserDevice,
                    onSelectRole: _selectTeamAndRole,
                    isUpdating: _isUpdating,
                  ),
                  const SizedBox(height: 20),

                  // Red Team Card
                  _buildTeamCard(
                    context: context,
                    team: TeamColor.red,
                    players: redPlayers,
                    currentUserDevice: currentUserDevice,
                    onSelectRole: _selectTeamAndRole,
                    isUpdating: _isUpdating,
                  ),
                  const SizedBox(height: 24),

                  // All Players List
                  _buildPlayersList(context, players),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTeamCard({
    required BuildContext context,
    required TeamColor team,
    required List<GamePlayer> players,
    required String? currentUserDevice,
    required Function(TeamColor, PlayerType) onSelectRole,
    required bool isUpdating,
  }) {
    final teamColor = team == TeamColor.blue ? Colors.blue : Colors.red;
    final teamName = team == TeamColor.blue ? 'Blue Team' : 'Red Team';
    final blueMaster = players.firstWhere(
      (p) => p.type == PlayerType.master,
      orElse: () => GamePlayer(
        deviceId: '',
        name: 'None',
        team: team,
        type: PlayerType.master,
        joinedAt: DateTime.now(),
      ),
    );
    final isMasterSlotTaken = blueMaster.deviceId.isNotEmpty;
    final playersCount = players.length;

    return Container(
      decoration: BoxDecoration(
        color: teamColor.withValues(alpha: 0.1),
        border: Border.all(color: teamColor, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Team Header
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: teamColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                teamName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: teamColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: teamColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$playersCount Players',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Master Slot
          GestureDetector(
            onTap: isUpdating ? null : () => onSelectRole(team, PlayerType.master),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: teamColor,
                  width: 2,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: teamColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '👑 Master',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: teamColor,
                              ),
                        ),
                        if (isMasterSlotTaken)
                          Text(
                            blueMaster.name,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          )
                        else
                          Text(
                            'Tap to join as Master',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                      ],
                    ),
                  ),
                  if (isMasterSlotTaken && blueMaster.deviceId == currentUserDevice)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'You',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Player Slots
          GestureDetector(
            onTap: isUpdating ? null : () => onSelectRole(team, PlayerType.player),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: teamColor.withValues(alpha: 0.5),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: teamColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.people_outline,
                      color: teamColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Player',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: teamColor,
                              ),
                        ),
                        Text(
                          'Tap to join as Player',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: teamColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${players.where((p) => p.type == PlayerType.player).length}',
                      style: TextStyle(
                        color: teamColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersList(BuildContext context, List<GamePlayer> players) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Players (${players.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF00897B),
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (players.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Waiting for players...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: players.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final player = players[index];
              final teamColor =
                  player.team == TeamColor.blue ? Colors.blue : Colors.red;
              final isMaster = player.type == PlayerType.master;
              final isCurrentUser =
                  player.deviceId == UserService.instance.deviceId;

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: teamColor.withOpacity(0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: teamColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          isMaster ? '👑' : '🎮',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                player.name,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              if (isCurrentUser)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'You',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            '${player.team.toString().split('.').last.toUpperCase()} Team • ${isMaster ? 'Master 👑' : 'Player 🎮'}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: teamColor,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

