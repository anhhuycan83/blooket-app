import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/lesson.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:frontend/ui/screens/flag_cards_game_screen.dart';
import 'package:frontend/ui/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ZeroRandom implements Random {
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

final lesson = LessonData.fromJson({
  'id': 'test', 'title': 'Quiz',
  'exercises': [
    {'id': 'q', 'question': 'Question?', 'options': ['One', 'Two', 'Three'], 'correctIndex': 1},
  ],
});

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('shuffle defaults on and persists both values', () async {
    final storage = StorageService();
    expect(await storage.getShuffleAnswers(), isTrue);
    await storage.setShuffleAnswers(false);
    expect(await StorageService().getShuffleAnswers(), isFalse);
    await storage.setShuffleAnswers(true);
    expect(await StorageService().getShuffleAnswers(), isTrue);
  });

  testWidgets('settings switch persists and reloads', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();
    final toggle = find.byKey(const ValueKey('shuffle_answers_switch'));
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(await StorageService().getShuffleAnswers(), isFalse);
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(await StorageService().getShuffleAnswers(), isTrue);
  });

  testWidgets('disabled retains order and correct answer on replay', (tester) async {
    await StorageService().setShuffleAnswers(false);
    await tester.pumpWidget(MaterialApp(home: FlagCardsGameScreen(lesson: lesson)));
    expect(find.text('Question?'), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('One')).dy, lessThan(tester.getTopLeft(find.text('Two')).dy));
    expect(tester.getTopLeft(find.text('Two')).dy, lessThan(tester.getTopLeft(find.text('Three')).dy));
    await tapText(tester, 'Two');
    expect(find.text('Chính xác!'), findsOneWidget);
    await tapText(tester, 'Xem kết quả');
    await tapText(tester, 'Làm lại bài này');
    expect(tester.getTopLeft(find.text('One')).dy, lessThan(tester.getTopLeft(find.text('Two')).dy));
    await tapText(tester, 'Two');
    expect(find.text('Chính xác!'), findsOneWidget);
  });

  testWidgets('invalid answer index retains previous fallback when shuffle is off', (tester) async {
    await StorageService().setShuffleAnswers(false);
    final invalid = LessonData.fromJson({
      'id': 'invalid', 'title': 'Quiz',
      'exercises': [
        {'id': 'q', 'question': 'Invalid index?', 'options': ['First', 'Second'], 'correctIndex': 99},
      ],
    });
    await tester.pumpWidget(MaterialApp(home: FlagCardsGameScreen(lesson: invalid)));
    await tester.pumpAndSettle();
    await tapText(tester, 'First');
    expect(find.text('Chính xác!'), findsOneWidget);
  });

  testWidgets('enabled keeps the correct answer through shuffle and replay', (tester) async {
    await StorageService().setShuffleAnswers(true);
    await tester.pumpWidget(MaterialApp(home: FlagCardsGameScreen(lesson: lesson, random: ZeroRandom())));
    await tester.pumpAndSettle();
    for (var round = 0; round < 2; round++) {
      expect(tester.getTopLeft(find.text('Two')).dy, lessThan(tester.getTopLeft(find.text('Three')).dy));
      expect(tester.getTopLeft(find.text('Three')).dy, lessThan(tester.getTopLeft(find.text('One')).dy));
      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);
      await tapText(tester, 'Two');
      expect(find.text('Chính xác!'), findsOneWidget);
      await tapText(tester, 'Xem kết quả');
      if (round == 0) await tapText(tester, 'Làm lại bài này');
    }
  });
}
