// 開始画面が表示されることを確認する簡単なテストです。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rungame/main.dart';

void main() {
  testWidgets('開始画面とスコアが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const RunGameApp());
    await tester.pump();

    expect(find.text('SCORE 0'), findsOneWidget);
    expect(find.text('🏃 ランゲーム'), findsOneWidget);

    // タイマーが残らないように最後に空フレームを流す
    await tester.pumpWidget(const SizedBox());
  });
}
