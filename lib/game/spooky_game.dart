import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/player_component.dart';
import '../components/candy_component.dart';
import '../components/obstacle_component.dart';
import '../components/background_component.dart';

enum GameState { playing, gameOver, paused }

class SpookyGame extends FlameGame
    with KeyboardEvents, DragCallbacks, HasCollisionDetection {
  // Game state
  GameState gameState = GameState.playing;
  int score = 0;
  int lives = 3;
  int level = 1;
  double _spawnTimer = 0;
  double _obstacleTimer = 0;
  double _difficultyTimer = 0;
  double _spawnInterval = 1.2;
  double _candySpeed = 180;
  double _obstacleInterval = 4.0;
  final Random _random = Random();

  // Callbacks
  VoidCallback? onGameOver;
  void Function(int score, int lives, int level)? onScoreUpdate;

  // Player
  late PlayerComponent player;

  // Keyboard input flags
  bool _movingLeft = false;
  bool _movingRight = false;

  // Drag input: 드래그 누적 델타값
  double _dragDeltaX = 0;
  bool _isDragging = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(BackgroundComponent());
    player = PlayerComponent();
    add(player);
    player.position = Vector2(size.x / 2, size.y - 80);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameState != GameState.playing) return;

    // 키보드 이동
    if (_movingLeft) player.moveLeft(dt);
    if (_movingRight) player.moveRight(dt);

    // 드래그 이동: 매 프레임마다 누적된 dragDeltaX 를 플레이어에 반영
    if (_isDragging && _dragDeltaX != 0) {
      player.position.x += _dragDeltaX;
      // 적용 후 초기화 (다음 onDragUpdate 가 올 때까지 대기)
      _dragDeltaX = 0;
    }

    // 캔디 스폰
    _spawnTimer += dt;
    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnCandy();
    }

    // 장애물 스폰
    _obstacleTimer += dt;
    if (_obstacleTimer >= _obstacleInterval) {
      _obstacleTimer = 0;
      _spawnObstacle();
    }

    // 난이도 증가
    _difficultyTimer += dt;
    if (_difficultyTimer >= 10.0) {
      _difficultyTimer = 0;
      _increaseDifficulty();
    }

    onScoreUpdate?.call(score, lives, level);
  }

  // ─── 드래그 이벤트 ────────────────────────────────────────────

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (gameState != GameState.playing) return;
    _isDragging = true;
    _dragDeltaX = 0;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (gameState != GameState.playing) return;
    // event.localDelta.x: 이번 프레임에서 손가락이 이동한 X 픽셀
    _dragDeltaX += event.localDelta.x;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _isDragging = false;
    _dragDeltaX = 0;
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _isDragging = false;
    _dragDeltaX = 0;
  }

  // ─── 키보드 이벤트 ────────────────────────────────────────────

  @override
  KeyEventResult onKeyEvent(
      KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (gameState != GameState.playing) return KeyEventResult.ignored;

    _movingLeft = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);
    _movingRight = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);

    return KeyEventResult.handled;
  }

  // ─── 스폰 / 게임 로직 ─────────────────────────────────────────

  void _spawnCandy() {
    final x = _random.nextDouble() * (size.x - 60) + 30;
    add(CandyComponent(
      position: Vector2(x, -30),
      speed: _candySpeed + _random.nextDouble() * 40,
      onCaught: _onCandyCaught,
      onMissed: _onCandyMissed,
    ));

    if (level >= 3 && _random.nextDouble() < 0.3) {
      final x2 = _random.nextDouble() * (size.x - 60) + 30;
      add(CandyComponent(
        position: Vector2(x2, -60),
        speed: _candySpeed + _random.nextDouble() * 40,
        onCaught: _onCandyCaught,
        onMissed: _onCandyMissed,
      ));
    }
  }

  void _spawnObstacle() {
    final x = _random.nextDouble() * (size.x - 60) + 30;
    add(ObstacleComponent(
      position: Vector2(x, -30),
      speed: _candySpeed * 0.8,
      onHit: _onObstacleHit,
    ));
  }

  void _onCandyCaught(int points) {
    score += points * level;
    onScoreUpdate?.call(score, lives, level);
  }

  void _onCandyMissed() {}

  void _onObstacleHit() {
    lives--;
    onScoreUpdate?.call(score, lives, level);
    if (lives <= 0) {
      gameState = GameState.gameOver;
      onGameOver?.call();
    }
  }

  void _increaseDifficulty() {
    level++;
    _candySpeed += 25;
    _spawnInterval = (_spawnInterval - 0.08).clamp(0.4, 1.2);
    _obstacleInterval = (_obstacleInterval - 0.3).clamp(1.5, 4.0);
  }

  void pauseGame() {
    if (gameState == GameState.playing) {
      gameState = GameState.paused;
      pauseEngine();
    }
  }

  void resumeGame() {
    if (gameState == GameState.paused) {
      gameState = GameState.playing;
      resumeEngine();
    }
  }
}
