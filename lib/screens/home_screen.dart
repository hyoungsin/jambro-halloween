import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  int _highScore = 0;
  late AnimationController _floatController;
  late AnimationController _glowController;
  late Animation<double> _floatAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _loadHighScore();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _glowAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _highScore = prefs.getInt('high_score') ?? 0;
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [
              Color(0xFF2D0A4E),
              Color(0xFF0A0A1A),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Stars background
              const _StarField(),
              // Main content
              Column(
                children: [
                  const SizedBox(height: 30),
                  // Title
                  _buildTitle(),
                  const SizedBox(height: 10),
                  // Floating pumpkin
                  Expanded(
                    child: Center(
                      child: AnimatedBuilder(
                        animation: _floatAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _floatAnimation.value),
                            child: child,
                          );
                        },
                        child: const Text(
                          '🎃',
                          style: TextStyle(fontSize: 100),
                        ),
                      ),
                    ),
                  ),
                  // High score
                  _buildHighScore(),
                  const SizedBox(height: 30),
                  // Play button
                  _buildPlayButton(),
                  const SizedBox(height: 20),
                  // How to play
                  _buildHowToPlay(),
                  const SizedBox(height: 40),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Column(
          children: [
            Text(
              '🍬 SPOOKY',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: Colors.orangeAccent,
                shadows: [
                  Shadow(
                    color: Colors.orange.withValues(alpha: _glowAnimation.value),
                    blurRadius: 20,
                  ),
                  Shadow(
                    color: Colors.deepOrange.withValues(alpha: _glowAnimation.value * 0.7),
                    blurRadius: 40,
                  ),
                ],
                letterSpacing: 4,
              ),
            ),
            Text(
              'CANDY CATCH',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.purpleAccent,
                shadows: [
                  Shadow(
                    color: Colors.purple.withValues(alpha: _glowAnimation.value),
                    blurRadius: 20,
                  ),
                ],
                letterSpacing: 3,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHighScore() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.orangeAccent.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Text(
            'BEST: $_highScore',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GameScreen()),
        );
        _loadHighScore();
      },
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B00), Color(0xFFFF0080)],
              ),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: _glowAnimation.value * 0.8),
                  blurRadius: 25,
                  spreadRadius: 3,
                ),
                BoxShadow(
                  color: Colors.pink.withValues(alpha: _glowAnimation.value * 0.5),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Text(
              '▶  PLAY NOW',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHowToPlay() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.purpleAccent.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: const [
          Text(
            '🕹️ HOW TO PLAY',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.purpleAccent,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '← → Arrow keys (PC) or drag finger (Mobile)\n🍬 Catch candies  💀 Avoid skulls',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StarField extends StatelessWidget {
  const _StarField();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StarPainter(),
      size: Size.infinite,
    );
  }
}

class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    final stars = [
      Offset(size.width * 0.1, size.height * 0.05),
      Offset(size.width * 0.25, size.height * 0.12),
      Offset(size.width * 0.45, size.height * 0.03),
      Offset(size.width * 0.65, size.height * 0.08),
      Offset(size.width * 0.8, size.height * 0.15),
      Offset(size.width * 0.9, size.height * 0.04),
      Offset(size.width * 0.15, size.height * 0.25),
      Offset(size.width * 0.35, size.height * 0.18),
      Offset(size.width * 0.7, size.height * 0.22),
      Offset(size.width * 0.55, size.height * 0.3),
      Offset(size.width * 0.05, size.height * 0.4),
      Offset(size.width * 0.92, size.height * 0.35),
    ];
    for (final star in stars) {
      canvas.drawCircle(star, 2, paint);
    }
    // Brighter stars
    final brightPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.07), 3, brightPaint);
    canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.11), 3, brightPaint);
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => false;
}
