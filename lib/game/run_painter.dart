// =============================================================
// run_painter.dart
// ランゲームの描画担当（CustomPainter）。
//   ・空と地面
//   ・プレイヤー（四角）と障害物
// ワールド座標を画面サイズへ拡大して描きます。
// =============================================================

import 'package:flutter/material.dart';

import 'models.dart';

class RunPainter extends CustomPainter {
  final double playerY; // プレイヤーの足元のy
  final List<Obstacle> obstacles;

  RunPainter({required this.playerY, required this.obstacles});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / World.width;

    // 空
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFBEE3F8));
    // 地面
    final groundTop = World.groundY * scale;
    canvas.drawRect(
      Rect.fromLTWH(0, groundTop, size.width, size.height - groundTop),
      Paint()..color = const Color(0xFF8D6E63),
    );

    // 障害物
    final obsPaint = Paint()..color = const Color(0xFF2E7D32);
    for (final o in obstacles) {
      canvas.drawRect(
        Rect.fromLTWH(o.x * scale, (World.groundY - o.h) * scale, o.w * scale, o.h * scale),
        obsPaint,
      );
    }

    // プレイヤー
    final px = World.playerX * scale;
    final py = (playerY - World.playerSize) * scale;
    final s = World.playerSize * scale;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(px, py, s, s), Radius.circular(4 * scale)),
      Paint()..color = const Color(0xFFE53935),
    );
    // 目（向きの演出）
    canvas.drawCircle(Offset(px + s * 0.7, py + s * 0.3), 2.5 * scale,
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant RunPainter oldDelegate) => true;
}
