import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/spooky_game.dart';

class BackgroundComponent extends PositionComponent
    with HasGameReference<SpookyGame> {
  double _time = 0;
  final Random _rng = Random(42);

  late final List<_Star> _stars;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _stars = List.generate(40, (i) {
      return _Star(
        x: _rng.nextDouble(),
        y: _rng.nextDouble() * 0.7,
        size: 1.0 + _rng.nextDouble() * 2.5,
        twinkle: _rng.nextDouble() * 2 * pi,
      );
    });
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final sz = game.size;
    _drawBackground(canvas, sz);
    _drawStars(canvas, sz);
    _drawGround(canvas, sz);
  }

  void _drawBackground(Canvas canvas, Vector2 sz) {
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Color(0xFF0D0020),
          Color(0xFF1A0035),
          Color(0xFF0A0A1A),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, sz.x, sz.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, sz.x, sz.y), bgPaint);

    final fogPaint = Paint()
      ..color = const Color(0xFF6600CC).withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawRect(
        Rect.fromLTWH(0, sz.y * 0.65, sz.x, sz.y * 0.35), fogPaint);
  }

  void _drawStars(Canvas canvas, Vector2 sz) {
    for (final star in _stars) {
      final twinkle = 0.4 + 0.6 * sin(_time * 1.5 + star.twinkle).abs();
      final starPaint = Paint()
        ..color = Colors.white.withValues(alpha: twinkle * 0.8);
      canvas.drawCircle(
          Offset(star.x * sz.x, star.y * sz.y), star.size, starPaint);
    }
  }

  void _drawGround(Canvas canvas, Vector2 sz) {
    final groundGlowPaint = Paint()
      ..color = const Color(0xFF6600FF).withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawLine(
        Offset(0, sz.y - 50), Offset(sz.x, sz.y - 50), groundGlowPaint);

    final groundPaint = Paint()
      ..color = const Color(0xFF9933FF).withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    canvas.drawLine(
        Offset(0, sz.y - 50), Offset(sz.x, sz.y - 50), groundPaint);

    _drawCitySilhouette(canvas, sz);
  }

  void _drawCitySilhouette(Canvas canvas, Vector2 sz) {
    final buildingPaint = Paint()..color = const Color(0xFF0A0020);
    final buildings = [
      Rect.fromLTWH(0, sz.y - 90, 40, 40),
      Rect.fromLTWH(50, sz.y - 120, 30, 70),
      Rect.fromLTWH(90, sz.y - 80, 50, 30),
      Rect.fromLTWH(150, sz.y - 130, 25, 80),
      Rect.fromLTWH(180, sz.y - 95, 45, 45),
      Rect.fromLTWH(230, sz.y - 110, 35, 60),
      Rect.fromLTWH(sz.x - 80, sz.y - 100, 35, 50),
      Rect.fromLTWH(sz.x - 130, sz.y - 85, 40, 35),
      Rect.fromLTWH(sz.x - 40, sz.y - 120, 40, 70),
    ];
    for (final b in buildings) {
      canvas.drawRect(b, buildingPaint);
      final winPaint = Paint()
        ..color =
            Colors.yellow.withValues(alpha: 0.4 + 0.2 * sin(_time + b.left).abs());
      if (b.height > 40) {
        canvas.drawRect(
            Rect.fromLTWH(b.left + 5, b.top + 5, 8, 8), winPaint);
        canvas.drawRect(
            Rect.fromLTWH(b.left + 18, b.top + 5, 8, 8), winPaint);
      }
    }
  }
}

class _Star {
  final double x, y, size, twinkle;
  _Star(
      {required this.x,
      required this.y,
      required this.size,
      required this.twinkle});
}
