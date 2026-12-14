@TestOn('browser')
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/record_storage_web.dart';

void main() {
  setUp(() => writeRecords('[]'));

  testWidgets('回収待ちの登録と完了、保管の検索と編集', (tester) async {
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    Future<void> restartApp() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
    }

    await restartApp();
    await tap('回収待ち 0件');
    await tap('登録');
    await tap('渡した');
    await tester.enterText(find.byType(TextFormField).at(0), '充電器');
    await tester.enterText(find.byType(TextFormField).at(1), '友人');
    await tap('保存');
    expect(find.text('渡した · 友人'), findsOneWidget);

    await restartApp();
    await tap('回収待ち 1件');
    await tap('充電器');
    await tap('回収した');
    expect(find.text('回収待ちの物はありません'), findsOneWidget);

    await restartApp();
    expect(find.text('回収待ち 0件'), findsOneWidget);
    await tap('保管');
    await tap('登録');
    await tester.enterText(find.byType(TextFormField).at(0), '保証書');
    await tester.enterText(find.byType(TextFormField).at(1), '机の右');
    await tap('保存');

    await restartApp();
    await tap('保管');
    await tester.enterText(find.byType(TextField), '保証');
    await tester.pumpAndSettle();
    expect(find.text('机の右'), findsOneWidget);
    await tap('保証書');
    await tester.enterText(find.byType(TextFormField).at(1), '机の左');
    await tap('保存');
    expect(find.text('机の左'), findsOneWidget);
  });
}
