import 'package:flutter/material.dart';
import 'package:sa7/services/game_service.dart';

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
  List<String> _gameWords = [];
  List<bool> _revealedCards = [];

  @override
  void initState() {
    super.initState();
    _gameStream = GameService.instance.getGameStream(widget.gameCode);
    _loadGameData();
  }

  Future<void> _loadGameData() async {
    final gameData = await GameService.instance.getGameByCode(widget.gameCode);
    if (gameData != null && gameData['grid'] != null) {
      final words = List<String>.from(gameData['grid'] as List);
      setState(() {
        _gameWords = words;
        _revealedCards = List<bool>.filled(words.length, false);
      });
    }
  }

  void _toggleCard(int index) {
    setState(() {
      _revealedCards[index] = !_revealedCards[index];
    });
  }

  String _getCardColor(int index, Map<String, dynamic> gameData) {
    if (!_revealedCards[index]) {
      return 'hidden'; // Not revealed yet
    }

    final blueWords = gameData['words']?['blue'] as List? ?? [];
    final redWords = gameData['words']?['red'] as List? ?? [];
    final word = _gameWords[index];

    if (blueWords.contains(word)) {
      return 'blue';
    } else if (redWords.contains(word)) {
      return 'red';
    } else {
      return 'neutral';
    }
  }

  Color _getCardDisplayColor(String cardType) {
    switch (cardType) {
      case 'blue':
        return Colors.blue;
      case 'red':
        return Colors.red;
      case 'neutral':
        return Colors.grey;
      default:
        return const Color(0xFFFAE5D3); // Beige/tan color for hidden
    }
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

          if (_gameWords.isEmpty) {
            return const Center(
              child: Text('Loading game words...'),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Game Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF26A69A),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text(
                            '🔵 Blue',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(gameData['words']?['blue'] as List?)?.length ?? 8}',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            '⚪ Neutral',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(gameData['words']?['neutral'] as List?)?.length ?? 9}',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            '🔴 Red',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(gameData['words']?['red'] as List?)?.length ?? 8}',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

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
                      if (index >= _gameWords.length) {
                        return const SizedBox();
                      }

                      final word = _gameWords[index];
                      final cardType = _getCardColor(index, gameData);
                      final isRevealed = _revealedCards[index];
                      final displayColor = _getCardDisplayColor(cardType);

                      return GestureDetector(
                        onTap: () => _toggleCard(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isRevealed ? displayColor : _getCardDisplayColor('hidden'),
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
                                  if (isRevealed)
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
                                      color: isRevealed ? Colors.white : Colors.black87,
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

