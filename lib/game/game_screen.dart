// =============================================================
// game_screen.dart
// ランゲーム本体（画面・ループ・入力・UI）。
//   ・自動で進み、障害物が左から流れてくる
//   ・タップ／スペース／↑ でジャンプして回避
//   ・障害物にぶつかるとゲームオーバー。距離（時間）で得点
// 計算は logic.dart、描画は run_painter.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'logic.dart';
import 'models.dart';
import 'run_painter.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  final FocusNode _focusNode = FocusNode();

  double _playerY = World.groundY; // 足元のy
  double _vy = 0; // 縦方向の速度
  final List<Obstacle> _obstacles = [];
  double _speed = 220; // 障害物が流れる速さ
  double _spawnTimer = 0; // 次の障害物までの時間
  int _score = 0;
  GameState _state = GameState.ready;

  Timer? _timer;
  static const double _dt = 0.016;
  double _scoreAcc = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _start() {
    _playerY = World.groundY;
    _vy = 0;
    _obstacles.clear();
    _speed = 220;
    _spawnTimer = 1.0;
    _score = 0;
    _scoreAcc = 0;
    _state = GameState.playing;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
    setState(() {});
  }

  void _jump() {
    if (_state == GameState.ready || _state == GameState.gameOver) {
      _start();
      return;
    }
    // 地面にいるときだけジャンプできる
    if (_playerY >= World.groundY) {
      _vy = World.jumpV;
    }
  }

  void _tick() {
    if (_state != GameState.playing) return;

    // プレイヤーのジャンプ物理
    final j = stepJump(_playerY, _vy, _dt);
    _playerY = j.y;
    _vy = j.vy;

    // 障害物の移動
    for (final o in _obstacles) {
      advanceObstacle(o, _dt, _speed);
    }
    _obstacles.removeWhere((o) => o.x + o.w < 0); // 画面外へ出たら消す

    // 障害物の出現
    _spawnTimer -= _dt;
    if (_spawnTimer <= 0) {
      _obstacles.add(Obstacle(x: World.width + 10));
      // 次の出現までの間隔（だんだん短め＆ランダム）
      _spawnTimer = (1.2 - _score / 2000).clamp(0.6, 1.2) +
          _random.nextDouble() * 0.6;
    }

    // 当たり判定
    for (final o in _obstacles) {
      if (hitsObstacle(_playerY, o)) {
        _state = GameState.gameOver;
        _timer?.cancel();
        break;
      }
    }

    // スコア（時間で加算）＆だんだん加速
    _scoreAcc += _dt;
    if (_scoreAcc >= 0.1) {
      _scoreAcc = 0;
      _score += 1;
    }
    _speed += 4 * _dt; // 徐々に速く

    setState(() {});
  }

  void _onKey(KeyEvent e) {
    if (e is! KeyDownEvent) return;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.space ||
        k == LogicalKeyboardKey.arrowUp ||
        k == LogicalKeyboardKey.enter) {
      _jump();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBEE3F8),
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('SCORE $_score',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Expanded(child: Center(child: _buildField())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField() {
    return AspectRatio(
      aspectRatio: World.width / World.height,
      child: GestureDetector(
        onTapDown: (_) => _jump(),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: RunPainter(playerY: _playerY, obstacles: _obstacles),
              ),
            ),
            if (_state == GameState.ready)
              _buildOverlay('🏃 ランゲーム', 'Start（タップ/スペース）'),
            if (_state == GameState.gameOver)
              _buildOverlay('💥 ゲームオーバー（SCORE $_score）', 'もう一度'),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay(String title, String button) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _start,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                child: Text(button),
              ),
              const SizedBox(height: 10),
              const Text('タップ / スペース / ↑ でジャンプ',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
