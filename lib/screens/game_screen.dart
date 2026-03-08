import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/spooky_game.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late SpookyGame _game;
  int _score = 0;
  int _lives = 3;
  int _level = 1;
  bool _gameOver = false;
  bool _paused = false;
  int _highScore = 0;

  late AnimationController _scoreAnimController;
  late Animation<double> _scoreAnim;
  int _prevScore = 0;

  @override
  void initState() {
    super.initState();
    _loadHighScore();

    _scoreAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scoreAnim = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _scoreAnimController, curve: Curves.elasticOut),
    );

    _game = SpookyGame();
    _game.onGameOver = _handleGameOver;
    _game.onScoreUpdate = (score, lives, level) {
      if (mounted) {
        setState(() {
          if (score != _prevScore) {
            _prevScore = score;
            _scoreAnimController.forward(from: 0);
          }
          _score = score;
          _lives = lives;
          _level = level;
        });
      }
    };
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _highScore = prefs.getInt('high_score') ?? 0;
    });
  }

  Future<void> _handleGameOver() async {
    final prefs = await SharedPreferences.getInstance();
    if (_score > _highScore) {
      await prefs.setInt('high_score', _score);
      _highScore = _score;
    }
    if (mounted) {
      setState(() => _gameOver = true);
    }
  }

  @override
  void dispose() {
    _scoreAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Game canvas
          GameWidget(game: _game),

          // HUD overlay
          if (!_gameOver) _buildHUD(),

          // Pause overlay
          if (_paused && !_gameOver) _buildPauseOverlay(),

          // Game over overlay
          if (_gameOver) _buildGameOverOverlay(),
        ],
      ),
    );
  }

  Widget _buildHUD() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Lives
                _buildLivesDisplay(),
                // Score (center)
                _buildScoreDisplay(),
                // Pause button
                GestureDetector(
                  onTap: () {
                    setState(() => _paused = !_paused);
                    if (_paused) {
                      _game.pauseGame();
                    } else {
                      _game.resumeGame();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.purpleAccent.withValues(alpha: 0.5)),
                    ),
                    child: Icon(
                      _paused ? Icons.play_arrow : Icons.pause,
                      color: Colors.purpleAccent,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Level badge
            _buildLevelBadge(),
          ],
        ),
      ),
    );
  }

  Widget _buildLivesDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              i < _lives ? '❤️' : '🖤',
              style: const TextStyle(fontSize: 16),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScoreDisplay() {
    return AnimatedBuilder(
      animation: _scoreAnim,
      builder: (context, child) {
        return Transform.scale(
          scale: _scoreAnim.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.orangeAccent.withValues(alpha: 0.6)),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.2),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Text(
              '🍬 $_score',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.amber,
                letterSpacing: 1,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLevelBadge() {
    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.purpleAccent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: Colors.purpleAccent.withValues(alpha: 0.4)),
        ),
        child: Text(
          'LEVEL $_level',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.purpleAccent,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF1A0035),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '⏸ PAUSED',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.purpleAccent,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 24),
              _buildMenuButton(
                label: '▶  RESUME',
                color: Colors.purpleAccent,
                onTap: () {
                  setState(() => _paused = false);
                  _game.resumeGame();
                },
              ),
              const SizedBox(height: 12),
              _buildMenuButton(
                label: '🏠  QUIT',
                color: Colors.redAccent,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    final isNewRecord = _score >= _highScore && _score > 0;
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [
            Colors.black.withValues(alpha: 0.85),
            Colors.black.withValues(alpha: 0.95),
          ],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Game over title
              const Text('💀', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 8),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFF6B00), Color(0xFFFF0080)],
                ).createShader(bounds),
                child: const Text(
                  'GAME OVER',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 4,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Score card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A0035),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.orangeAccent.withValues(alpha: 0.4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withValues(alpha: 0.2),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    if (isNewRecord) ...[
                      const Text(
                        '🎉 NEW RECORD!',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.yellowAccent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildScoreRow('🍬 SCORE', _score.toString(), Colors.amber),
                    const SizedBox(height: 8),
                    _buildScoreRow('🏆 BEST', _highScore.toString(), Colors.orangeAccent),
                    const SizedBox(height: 8),
                    _buildScoreRow('⚡ LEVEL', _level.toString(), Colors.purpleAccent),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Buttons
              _buildMenuButton(
                label: '🔄  PLAY AGAIN',
                color: Colors.orangeAccent,
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const GameScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildMenuButton(
                label: '🏠  HOME',
                color: Colors.purpleAccent,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white60,
            letterSpacing: 1,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.8),
              color.withValues(alpha: 0.4),
            ],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withValues(alpha: 0.7)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
