import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../game/spooky_game.dart';

class PlayerComponent extends PositionComponent
    with HasGameReference<SpookyGame>, CollisionCallbacks {
  static const double speed = 320;
  static const double playerSize = 60;

  double _glowPulse = 0;

  PlayerComponent()
      : super(
          size: Vector2(playerSize, playerSize),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox(
      size: Vector2(playerSize * 0.8, playerSize * 0.6),
      position: Vector2(playerSize * 0.1, playerSize * 0.2),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _glowPulse += dt * 3;

    // Clamp to screen
    final minX = size.x / 2;
    final maxX = game.size.x - size.x / 2;
    position.x = position.x.clamp(minX, maxX);
  }

  void moveLeft(double dt) {
    position.x -= speed * dt;
  }

  void moveRight(double dt) {
    position.x += speed * dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _drawPumpkinBasket(canvas);
  }

  void _drawPumpkinBasket(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Neon glow effect
    final glowIntensity = (0.7 + 0.3 * ((_glowPulse % (2 * 3.14159)).sin() * 0.5 + 0.5));

    // Outer glow
    final glowPaint = Paint()
      ..color = Colors.orange.withValues(alpha: 0.3 * glowIntensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(Offset(cx, cy), 38, glowPaint);

    // Inner glow
    final innerGlowPaint = Paint()
      ..color = Colors.deepOrange.withValues(alpha: 0.4 * glowIntensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(cx, cy), 28, innerGlowPaint);

    // Pumpkin body
    final pumpkinPaint = Paint()
      ..color = const Color(0xFFFF6B00)
      ..style = PaintingStyle.fill;

    // Draw pumpkin segments
    final rect = Rect.fromCircle(center: Offset(cx, cy + 5), radius: 26);
    canvas.drawOval(rect, pumpkinPaint);

    // Pumpkin ribs
    final ribPaint = Paint()
      ..color = const Color(0xFFE65C00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(Offset(cx, cy - 18), Offset(cx, cy + 28), ribPaint);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx - 10, cy + 5), width: 26, height: 48),
      -1.5, 3.14, false, ribPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx + 10, cy + 5), width: 26, height: 48),
      -1.5, -3.14, false, ribPaint,
    );

    // Stem
    final stemPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx, cy - 20), Offset(cx + 4, cy - 30), stemPaint);

    // Jack-o-lantern face
    final facePaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    // Eyes
    canvas.drawRect(Rect.fromLTWH(cx - 14, cy - 5, 8, 7), facePaint);
    canvas.drawRect(Rect.fromLTWH(cx + 6, cy - 5, 8, 7), facePaint);
    // Mouth
    final mouthPath = Path()
      ..moveTo(cx - 12, cy + 8)
      ..lineTo(cx - 6, cy + 14)
      ..lineTo(cx - 1, cy + 10)
      ..lineTo(cx + 4, cy + 14)
      ..lineTo(cx + 12, cy + 8);
    canvas.drawPath(mouthPath, facePaint..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round);

    // Neon outline
    final outlinePaint = Paint()
      ..color = Colors.orange.withValues(alpha: glowIntensity * 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawOval(rect, outlinePaint);
  }
}

extension on double {
  double sin() => _sin(this);
}

double _sin(double x) {
  // Taylor approximation enough for pulse
  return (x % (2 * 3.14159265)).let((v) {
    final normalized = v > 3.14159 ? v - 2 * 3.14159 : v;
    return normalized - (normalized * normalized * normalized) / 6;
  });
}

extension _Let<T> on T {
  R let<R>(R Function(T) block) => block(this);
}
