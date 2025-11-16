import 'package:flutter/material.dart';
import 'package:sa7/services/game_service.dart';
import 'package:sa7/services/user_service.dart';

class GameScreen extends StatefulWidget {
  final String gameCode;

  const GameScreen({
    super.key,
    required this.gameCode,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late Stream<Map<String, dynamic>?> _gameStream;
  final _hintController = TextEditingController();
  int _hintCount = 1;
  bool _isSendingHint = false;
  bool _isEndingTurn = false;

  @override
  void initState() {
    super.initState();
    _gameStream = GameService.instance.getGameStream(widget.gameCode);
  }

  @override
  void dispose() {
    _hintController.dispose();
    super.dispose();
  }

  Future<void> _sendHint(String team) async {
    final hint = _hintController.text.trim();
    if (hint.isEmpty) return;
    setState(() {
      _isSendingHint = true;
    });
    final success = await GameService.instance.sendHint(widget.gameCode, team, hint, _hintCount);
    if (mounted) {
      if (success) {
        _hintController.clear();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hint sent')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to send hint')));
      }
      setState(() {
        _isSendingHint = false;
      });
    }
  }

  Future<void> _revealCard(int index, String myTeam, String phase) async {
    // Only allow revealing during guess phase by members of guessing team
    if (phase != 'guess') return;
    final deviceId = UserService.instance.deviceId;
    if (deviceId == null) return;

    // Fetch player's team quickly by reading game players? We'll assume gameData provided caller checks permission.
    final owner = await GameService.instance.revealCard(widget.gameCode, index, myTeam);
    if (!mounted) return;
    if (owner != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Revealed: $owner')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to reveal')));
    }
  }

  Future<void> _endTurn() async {
    setState(() {
      _isEndingTurn = true;
    });
    final success = await GameService.instance.endTurn(widget.gameCode);
    if (mounted) {
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to end turn')));
      }
      setState(() {
        _isEndingTurn = false;
      });
    }
  }

  Color _getCardDisplayColorForMaster(String word, Map<String, dynamic> gameData) {
    final blueWords = (gameData['words']?['blue'] as List?) ?? [];
    final redWords = (gameData['words']?['red'] as List?) ?? [];
    if (blueWords.contains(word)) return Colors.blue;
    if (redWords.contains(word)) return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Game ${widget.gameCode}'),
        backgroundColor: const Color(0xFF00897B),
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _gameStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00897B)),
              ),
            );
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Error loading game'),
            );
          }

          final gameData = snapshot.data!;
          final grid = List<String>.from(gameData['grid'] as List? ?? []);
          final revealed = List<bool>.from(gameData['revealed'] as List? ?? List.filled(grid.length, false));
          final blueWords = List<String>.from(gameData['words']?['blue'] as List? ?? []);
          final redWords = List<String>.from(gameData['words']?['red'] as List? ?? []);
          final turn = gameData['turn'] as String? ?? 'blue';
          final phase = gameData['phase'] as String? ?? 'hint';
          final currentHint = gameData['currentHint'] as Map<String, dynamic>?;

          // Determine current player info
          final deviceId = UserService.instance.deviceId;
          final playersMap = Map<String, dynamic>.from(gameData['players'] as Map? ?? {});
          final myData = deviceId != null && playersMap[deviceId] != null
              ? Map<String, dynamic>.from(
            (playersMap[deviceId] as Map).map(
                  (key, value) => MapEntry(key.toString(), value),
            ),
          )
              : null;
          final myTeam = myData != null ? (myData['team'] as String?) : null; // 'blue' or 'red'
          final myType = myData != null ? (myData['type'] as String?) : null; // 'master' or 'player'
          final amIMaster = myType == 'master';

          // compute remaining counts (unrevealed) per team
          int remainingBlue = blueWords.length - grid.asMap().entries.where((e) => revealed[e.key] && blueWords.contains(e.value)).length;
          int remainingRed = redWords.length - grid.asMap().entries.where((e) => revealed[e.key] && redWords.contains(e.value)).length;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Game Info + Turn & Hint
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF26A69A),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(
                            children: [
                              const Text('🔵 Blue', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text('$remainingBlue', style: Theme.of(context).textTheme.headlineSmall),
                            ],
                          ),
                          Column(
                            children: [
                              Text('Turn: ${turn.toUpperCase()}', style: Theme.of(context).textTheme.bodyMedium),
                              const SizedBox(height: 6),
                              Text('Phase: ${phase.toUpperCase()}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('🔴 Red', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text('$remainingRed', style: Theme.of(context).textTheme.headlineSmall),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Current hint display
                      if (currentHint != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Column(
                            children: [
                              Text('Current hint: ${currentHint['word']} ( ${currentHint['count']} )', style: Theme.of(context).textTheme.bodyMedium),
                              const SizedBox(height: 4),
                              Text('From team: ${currentHint['team']}', style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: 6),
                              Text('Remaining guesses: ${gameData['remainingGuesses'] ?? 'N/A'}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),

                      const SizedBox(height: 8),

                      // Hint input for master when it's their turn and in hint phase
                      if (phase == 'hint' && amIMaster && myTeam == turn)
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _hintController,
                                decoration: const InputDecoration(hintText: 'Enter hint (single word)'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<int>(
                              value: _hintCount,
                              items: List.generate(10, (i) => i + 1).map((v) => DropdownMenuItem(value: v, child: Text('$v'))).toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _hintCount = v);
                              },
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _isSendingHint ? null : () => _sendHint(turn),
                              child: _isSendingHint ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Send'),
                            ),
                          ],
                        ),

                      // If not master and in hint phase, show waiting message
                      if (phase == 'hint' && !(amIMaster && myTeam == turn))
                        Text('Waiting for ${turn.toUpperCase()} master to give a hint', style: Theme.of(context).textTheme.bodySmall),

                      // If in guess phase, show End Turn button for players of guessing team
                      if (phase == 'guess' && myTeam == turn)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: ElevatedButton(
                            onPressed: _isEndingTurn ? null : _endTurn,
                            child: _isEndingTurn ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('End Turn'),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 5x5 Grid
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 25,
                    itemBuilder: (context, index) {
                      if (index >= grid.length) {
                        return const SizedBox();
                      }

                      final word = grid[index];
                      final isRevealed = revealed[index];

                      // Determine display behavior
                      final isMasterView = amIMaster; // masters see all colors
                      Color displayColor;
                      bool wordVisible;

                      if (isMasterView) {
                        displayColor = _getCardDisplayColorForMaster(word, gameData);
                        wordVisible = true;
                      } else {
                        if (isRevealed) {
                          // show owner color
                          final owner = blueWords.contains(word) ? 'blue' : (redWords.contains(word) ? 'red' : 'neutral');
                          displayColor = owner == 'blue' ? Colors.blue : (owner == 'red' ? Colors.red : Colors.grey);
                          wordVisible = true;
                        } else {
                          displayColor = const Color(0xFFFAE5D3);
                          wordVisible = true; // always show word text but different color; in code names words visible but colors hidden
                        }
                      }

                      return GestureDetector(
                        onTap: () async {
                          // reveal only allowed during guess phase and by guessing team members
                          if (phase == 'guess' && myTeam == turn && !isMasterView) {
                            await _revealCard(index, myTeam ?? '', phase);
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: ( (!isMasterView && !isRevealed) ) ? const Color(0xFFFAE5D3) : displayColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.black26,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isRevealed || isMasterView)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.5),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    word,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: ( (!isMasterView && !isRevealed) ) ? Colors.black87 : Colors.white,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

