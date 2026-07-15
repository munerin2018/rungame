// =============================================================
// models.dart
// ランゲームのデータと固定値。
//   ・物理（ジャンプ）/当たり判定 は logic.dart
//   ・画面（ループ・入力・UI）は game_screen.dart
//   ・描画は run_painter.dart
// に分けています。座標はワールド座標で統一します。
// =============================================================

enum GameState { ready, playing, gameOver }

class World {
  static const double width = 480;
  static const double height = 240;
  static const double groundY = 200; // 地面の高さ（プレイヤーの足が乗る位置）

  // プレイヤー
  static const double playerX = 60; // 横位置は固定
  static const double playerSize = 28;

  // 物理
  static const double gravity = 1800; // 重力加速度
  static const double jumpV = -620; // ジャンプの初速（上向き）

  // 障害物
  static const double obstacleW = 20;
  static const double obstacleH = 36;
}

// 障害物（地面の上を左へ流れてくる）。
class Obstacle {
  double x;
  final double w;
  final double h;
  Obstacle({required this.x, this.w = World.obstacleW, this.h = World.obstacleH});
}
