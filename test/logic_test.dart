// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:rungame/game/logic.dart';
import 'package:rungame/game/models.dart';

void main() {
  group('ジャンプ物理', () {
    test('上向き初速で上に動く（yが減る）', () {
      final r = stepJump(World.groundY, World.jumpV, 0.016);
      expect(r.y < World.groundY, isTrue);
      expect(r.onGround, isFalse);
    });
    test('地面より下には行かず着地する', () {
      // 下向き速度で地面付近 → groundYで止まる
      final r = stepJump(World.groundY - 1, 1000, 0.1);
      expect(r.y, World.groundY);
      expect(r.vy, 0);
      expect(r.onGround, isTrue);
    });
  });

  group('障害物の移動', () {
    test('左へ動く', () {
      final o = Obstacle(x: 100);
      advanceObstacle(o, 0.1, 200); // 100 - 20 = 80
      expect(o.x, closeTo(80, 1e-9));
    });
  });

  group('当たり判定', () {
    test('重なっていればtrue', () {
      // プレイヤーは playerX(60)〜88、地面に立っている
      final o = Obstacle(x: World.playerX + 5); // プレイヤーに重なる位置
      expect(hitsObstacle(World.groundY, o), isTrue);
    });
    test('十分高くジャンプしていれば当たらない', () {
      final o = Obstacle(x: World.playerX); // 真下だが
      // プレイヤーが障害物の高さより上にいる
      final highY = World.groundY - World.obstacleH - World.playerSize - 5;
      expect(hitsObstacle(highY, o), isFalse);
    });
    test('障害物が遠ければ当たらない', () {
      final o = Obstacle(x: 300);
      expect(hitsObstacle(World.groundY, o), isFalse);
    });
  });
}
