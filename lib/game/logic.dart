// =============================================================
// logic.dart
// ランゲームの計算部分（純粋なロジック）。
//   ・ジャンプ中のプレイヤーのy座標・速度を1フレーム進める
//   ・障害物を左へ動かす
//   ・プレイヤーと障害物の当たり判定（矩形どうし）
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'models.dart';

// ジャンプ物理の結果（新しいy位置と速度、着地したか）。
class JumpResult {
  final double y;
  final double vy;
  final bool onGround;
  const JumpResult(this.y, this.vy, this.onGround);
}

// プレイヤーのy（足元）と速度vyを dt 秒ぶん進める。
// 重力で落ち、地面(groundY)に着いたら止まる。
JumpResult stepJump(double y, double vy, double dt) {
  var ny = y + vy * dt;
  var nvy = vy + World.gravity * dt;
  bool onGround = false;
  if (ny >= World.groundY) {
    ny = World.groundY;
    nvy = 0;
    onGround = true;
  }
  return JumpResult(ny, nvy, onGround);
}

// 障害物を speed×dt だけ左へ動かす。
void advanceObstacle(Obstacle o, double dt, double speed) {
  o.x -= speed * dt;
}

// プレイヤー（左下が playerX, playerY、大きさ playerSize の四角）と
// 障害物（左下が o.x, groundY、幅 o.w・高さ o.h）が重なっているか。
bool hitsObstacle(double playerY, Obstacle o) {
  // プレイヤーの矩形
  final pLeft = World.playerX;
  final pRight = World.playerX + World.playerSize;
  final pTop = playerY - World.playerSize;
  final pBottom = playerY;

  // 障害物の矩形
  final oLeft = o.x;
  final oRight = o.x + o.w;
  final oTop = World.groundY - o.h;
  final oBottom = World.groundY;

  // 矩形が重なる条件（AABB判定）
  return pLeft < oRight &&
      pRight > oLeft &&
      pTop < oBottom &&
      pBottom > oTop;
}
