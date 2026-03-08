import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../game/spooky_game.dart';
import 'player_component.dart';

enum CandyType { lollipop, candyCorn, chocolate, gummy, star }

class CandyComponent extends PositionComponent
    with HasGameReference<SpookyGame>, CollisionCallbacks {
  final double speed;
  final void Function(int points) onCaught;
  final VoidCallback onMissed;
  final CandyType type;
  bool _caught = false;
  double _rotation = 0;

  static const double candySize = 36;

  CandyComponent({
    required Vector2 position,
    required this.speed,
    required this.onCaught,
    required this.onMissed,
  })  : type = CandyType.values[Random().nextInt(CandyType.values.length)],
        super(
          position: position,
          size: Vector2(candySize, candySize),
          anchor: Anchor.center,
        );

  int get points {
    switch (type) {
      case CandyType.star:
        return 50;
      case CandyType.chocolate:
        return 30;
      case CandyType.gummy:
        return 20;
      case CandyType.lollipop:
        return 15;
      case CandyType.candyCorn:
        return 10;
    }
  }

  Color get candyColor {
    switch (type) {
      case CandyType.lollipop:
        return Colors.pinkAccent;
      case CandyType.candyCorn:
        return Colors.amberAccent;
      case CandyType.chocolate:
        return const Color(0xFF8B4513);
      case CandyType.gummy:
        return Colors.greenAccent;
      case CandyType.star:
        return Colors.yellowAccent;
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox(
      radius: candySize / 2 * 0.8,
      anchor: Anchor.center,
      position: size / 2,
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_caught) return;

    position.y += speed * dt;
    _rotation += dt * 2;

    // Check if off screen
    if (position.y > game.size.y + 40) {
      onMissed();
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is PlayerComponent && !_caught) {
      _caught = true;
      onCaught(points);
      // Spawn sparkle effect
      game.add(SparkleEffect(position: position.clone()));
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    canvas.save();
    canvas.translate(candySize / 2, candySize / 2);
    canvas.rotate(_rotation);
    canvas.translate(-candySize / 2, -candySize / 2);

    _drawCandy(canvas);

    canvas.restore();
  }

  void _drawCandy(Canvas canvas) {
    final color = candyColor;
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    switch (type) {
      case CandyType.lollipop:
        _drawLollipop(canvas, color, glowPaint);
        break;
      case CandyType.candyCorn:
        _drawCandyCorn(canvas, glowPaint);
        break;
      case CandyType.chocolate:
        _drawChocolate(canvas, color, glowPaint);
        break;
      case CandyType.gummy:
        _drawGummy(canvas, color, glowPaint);
        break;
      case CandyType.star:
        _drawStar(canvas, color, glowPaint);
        break;
    }
  }

  void _drawLollipop(Canvas canvas, Color color, Paint glowPaint) {
    // Glow
    canvas.drawCircle(const Offset(18, 14), 13, glowPaint);
    // Circle
    final paint = Paint()..color = color;
    canvas.drawCircle(const Offset(18, 14), 12, paint);
    // Shine
    canvas.drawCircle(const Offset(14, 10), 4,
        Paint()..color = Colors.white.withValues(alpha: 0.5));
    // Stripe
    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 2.5;
    canvas.drawArc(
        const Rect.fromLTWH(6, 2, 24, 24), 0.5, 2.0, false, stripePaint);
    // Stick
    final stickPaint = Paint()
      ..color = Colors.brown
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(18, 26), const Offset(18, 36), stickPaint);
  }

  void _drawCandyCorn(Canvas canvas, Paint glowPaint) {
    // Glow
    canvas.drawCircle(const Offset(18, 18), 13, glowPaint);
    final path = Path()
      ..moveTo(18, 2)
      ..lineTo(30, 32)
      ..lineTo(6, 32)
      ..close();
    // Orange bottom
    canvas.drawPath(path, Paint()..color = Colors.orange);
    // Yellow middle
    final midPath = Path()
      ..moveTo(18, 2)
      ..lineTo(27, 24)
      ..lineTo(9, 24)
      ..close();
    canvas.drawPath(midPath, Paint()..color = Colors.amber);
    // White tip
    final tipPath = Path()
      ..moveTo(18, 2)
      ..lineTo(23, 14)
      ..lineTo(13, 14)
      ..close();
    canvas.drawPath(tipPath, Paint()..color = Colors.white);
  }

  void _drawChocolate(Canvas canvas, Color color, Paint glowPaint) {
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 6, 28, 22), const Radius.circular(4)),
        glowPaint);
    final paint = Paint()..color = color;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 6, 28, 22), const Radius.circular(4)),
        paint);
    // Grid lines
    final linePaint = Paint()
      ..color = Colors.brown.shade900
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(18, 6), const Offset(18, 28), linePaint);
    canvas.drawLine(const Offset(4, 17), const Offset(32, 17), linePaint);
    // Shine
    canvas.drawRect(
        const Rect.fromLTWH(6, 8, 8, 4),
        Paint()..color = Colors.white.withValues(alpha: 0.3));
  }

  void _drawGummy(Canvas canvas, Color color, Paint glowPaint) {
    canvas.drawCircle(const Offset(18, 18), 13, glowPaint);
    final paint = Paint()..color = color;
    canvas.drawOval(const Rect.fromLTWH(5, 8, 26, 22), paint);
    // Eyes
    canvas.drawCircle(const Offset(13, 15), 3,
        Paint()..color = Colors.white.withValues(alpha: 0.8));
    canvas.drawCircle(const Offset(23, 15), 3,
        Paint()..color = Colors.white.withValues(alpha: 0.8));
    canvas.drawCircle(const Offset(13, 15), 1.5, Paint()..color = Colors.black87);
    canvas.drawCircle(const Offset(23, 15), 1.5, Paint()..color = Colors.black87);
    // Smile
    final smilePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
        const Rect.fromLTWH(11, 18, 14, 8), 0.1, 2.9, false, smilePaint);
  }

  void _drawStar(Canvas canvas, Color color, Paint glowPaint) {
    canvas.drawCircle(const Offset(18, 18), 14, glowPaint);
    final path = _starPath(18, 18, 14, 6, 5);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    // Center shine
    canvas.drawCircle(
        const Offset(18, 18), 4,
        Paint()..color = Colors.white.withValues(alpha: 0.6));
  }

  Path _starPath(
      double cx, double cy, double outerR, double innerR, int points) {
    final path = Path();
    final step = pi / points;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = i * step - pi / 2;
      final x = cx + r * cos(angle);
      final y = cy + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }
}

// Sparkle effect component
class SparkleEffect extends PositionComponent with HasGameReference<SpookyGame> {
  double _lifetime = 0.6;
  final List<_Particle> _particles = [];

  SparkleEffect({required Vector2 position}) : super(position: position) {
    final rng = Random();
    for (var i = 0; i < 8; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 60 + rng.nextDouble() * 80;
      _particles.add(_Particle(
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        color: [
          Colors.yellow,
          Colors.orange,
          Colors.pink,
          Colors.greenAccent,
          Colors.cyanAccent,
        ][rng.nextInt(5)],
        size: 3 + rng.nextDouble() * 4,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime -= dt;
    for (final p in _particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
    if (_lifetime <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final progress = _lifetime / 0.6;
    for (final p in _particles) {
      final paint = Paint()
        ..color = p.color.withValues(alpha: progress)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(p.x, p.y), p.size * progress, paint);
    }
  }
}

class _Particle {
  double x = 0, y = 0;
  double vx, vy;
  Color color;
  double size;
  _Particle({required this.vx, required this.vy, required this.color, required this.size});
}
