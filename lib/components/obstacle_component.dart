import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../game/spooky_game.dart';
import 'player_component.dart';

class ObstacleComponent extends PositionComponent
    with HasGameReference<SpookyGame>, CollisionCallbacks {
  final double speed;
  final VoidCallback onHit;
  bool _hit = false;
  double _rotation = 0;

  static const double obstacleSize = 38;

  ObstacleComponent({
    required Vector2 position,
    required this.speed,
    required this.onHit,
  }) : super(
          position: position,
          size: Vector2(obstacleSize, obstacleSize),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox(
      radius: obstacleSize / 2 * 0.75,
      anchor: Anchor.center,
      position: size / 2,
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_hit) return;
    position.y += speed * dt;
    _rotation += dt * 1.5;

    if (position.y > game.size.y + 40) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is PlayerComponent && !_hit) {
      _hit = true;
      onHit();
      game.add(HitEffect(position: position.clone()));
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    canvas.save();
    canvas.translate(obstacleSize / 2, obstacleSize / 2);
    canvas.rotate(_rotation);
    canvas.translate(-obstacleSize / 2, -obstacleSize / 2);

    _drawSkull(canvas);

    canvas.restore();
  }

  void _drawSkull(Canvas canvas) {
    // Red glow
    final glowPaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(const Offset(19, 18), 16, glowPaint);

    // Skull head
    final headPaint = Paint()..color = Colors.white;
    canvas.drawOval(const Rect.fromLTWH(5, 2, 28, 26), headPaint);

    // Jaw
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(9, 22, 20, 12), const Radius.circular(4)),
        headPaint);

    // Eye sockets (dark)
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawOval(const Rect.fromLTWH(8, 9, 9, 10), eyePaint);
    canvas.drawOval(const Rect.fromLTWH(21, 9, 9, 10), eyePaint);

    // Red pupils (glow)
    final pupilPaint = Paint()
      ..color = Colors.red
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(const Offset(12.5, 14), 2.5, pupilPaint);
    canvas.drawCircle(const Offset(25.5, 14), 2.5, pupilPaint);

    // Nose
    final nosePaint = Paint()..color = Colors.black54;
    canvas.drawOval(const Rect.fromLTWH(15, 20, 8, 6), nosePaint);

    // Teeth
    final teethPaint = Paint()..color = Colors.black;
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
          Rect.fromLTWH(10.0 + i * 5, 28, 3, 5), teethPaint);
    }

    // Border glow
    final borderPaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawOval(const Rect.fromLTWH(5, 2, 28, 26), borderPaint);
  }
}

// Hit effect: red flash
class HitEffect extends PositionComponent with HasGameReference<SpookyGame> {
  double _lifetime = 0.4;

  HitEffect({required Vector2 position}) : super(position: position);

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime -= dt;
    if (_lifetime <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final progress = _lifetime / 0.4;
    final paint = Paint()
      ..color = Colors.red.withValues(alpha: progress * 0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(Offset.zero, 30 * (1 - progress + 0.3), paint);
  }
}
