import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/lesson.dart';
import 'package:frontend/ui/screens/flag_cards_game_screen.dart';
import 'package:frontend/ui/screens/theory_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Representative server-shaped data, including Vietnamese and long answers.
LessonData lesson({bool empty = false, bool long = false}) => LessonData.fromJson({
      'id': 'g5_english_w1',
      'grade': 5,
      'subject': 'english',
      'week': 1,
      'title': 'My school and daily activities',
      'theory': {
        'cards': empty ? [] : [
          {'id': 'c1', 'term': 'library', 'phonetic': '/ˈlaɪ.brər.i/',
            'vietnamese': 'thư viện', 'definition': long ? '${'Long definition. ' * 100}THE END' : 'A place where books are kept.',
            'example': 'I read books in the library.', 'category': 'School', 'imageHint': '📚'},
          {'id': 'c2', 'term': 'classroom', 'vietnamese': 'phòng học', 'category': 'School'},
        ],
      },
      'exercises': empty ? [] : [
        {'id': 'q1', 'question': 'Where can you borrow books?',
          'options': ['The library', 'The swimming pool'], 'correctIndex': 0,
          'explanation': 'You borrow books from a library.'},
        {'id': 'q2', 'question': 'Which sentence describes a classroom?',
          'options': ['A room where students learn together with their teacher', 'A place for swimming'],
          'correctIndex': 0},
      ],
    });

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Quiz scores answers, shows explanation and restarts at 320px', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: FlagCardsGameScreen(lesson: lesson())));
    await tester.pumpAndSettle();
    expect(find.text('Câu 1/2'), findsOneWidget);
    await tapVisible(tester, find.text('The swimming pool'));
    await tester.ensureVisible(find.text('Giải thích: You borrow books from a library.'));
    expect(find.text('Giải thích: You borrow books from a library.'), findsOneWidget);
    await tapVisible(tester, find.text('Câu tiếp theo'));
    expect(find.text('Câu 2/2'), findsOneWidget);
    await tapVisible(tester, find.text('A room where students learn together with their teacher'));
    await tapVisible(tester, find.text('Xem kết quả'));
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    await tapVisible(tester, find.text('Làm lại bài này'));
    expect(find.text('Câu 1/2'), findsOneWidget);
    expect(find.text('Xem kết quả'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Flashcard flips, advances and completes at 320px', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: TheoryScreen(lesson: lesson())));
    await tester.pumpAndSettle();
    expect(find.text('THẺ 1 / 2'), findsOneWidget);
    expect(find.text('library'), findsOneWidget);
    await tapVisible(tester, find.text('Xem giải nghĩa'));
    expect(find.text('thư viện'), findsOneWidget);
    expect(find.text('A place where books are kept.'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Thẻ tiếp'));
    expect(find.text('THẺ 2 / 2'), findsOneWidget);
    expect(find.text('classroom'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Hoàn thành'));
    expect(find.text('Hoàn thành lượt ôn tập'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await tester.pumpAndSettle();
    expect(find.text('THẺ 2 / 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Quiz and flashcard support 320px with large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Widget scaled(Widget screen) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2.0)),
        child: child!,
      ),
      home: screen,
    );
    await tester.pumpWidget(scaled(FlagCardsGameScreen(lesson: lesson())));
    await tester.pumpAndSettle();
    expect(find.text('Câu 1/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.text('The library'));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(scaled(TheoryScreen(lesson: lesson())));
    await tester.pumpAndSettle();
    expect(find.text('THẺ 1 / 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.text('Xem giải nghĩa'));
    expect(find.text('thư viện'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Flashcard fills space above the safe bottom and scrolls long text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(bottom: 40)),
        child: child!,
      ),
      home: TheoryScreen(lesson: lesson(long: true)),
    ));
    await tester.pumpAndSettle();
    final footer = tester.getRect(find.byTooltip('Thẻ tiếp'));
    expect(footer.bottom, lessThanOrEqualTo(804));
    expect(804 - footer.bottom, lessThanOrEqualTo(32));
    expect(tester.getSize(find.byType(PageView)).height, greaterThan(500));
    await tester.tap(find.text('Xem giải nghĩa'));
    await tester.pumpAndSettle();
    final page = find.byType(PageView);
    final cardScroll = find.descendant(of: page, matching: find.byType(Scrollable)).last;
    final before = tester.state<ScrollableState>(cardScroll).position.pixels;
    await tester.drag(cardScroll, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(cardScroll).position.pixels, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Swiping changes the card and resets its flipped side', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: TheoryScreen(lesson: lesson())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem giải nghĩa'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(find.text('THẺ 2 / 2'), findsOneWidget);
    expect(find.text('Xem giải nghĩa'), findsOneWidget);
    expect(find.text('classroom'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Flashcard landscape and large text do not overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      ),
      home: TheoryScreen(lesson: lesson()),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.text('Xem giải nghĩa'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Empty lessons show useful placeholders', (tester) async {
    await tester.pumpWidget(MaterialApp(home: FlagCardsGameScreen(lesson: lesson(empty: true))));
    expect(find.text('Chưa có câu hỏi bài tập cho bài học này!'), findsOneWidget);
    await tester.pumpWidget(MaterialApp(home: TheoryScreen(lesson: lesson(empty: true))));
    expect(find.text('Chưa có thẻ lý thuyết cho tuần này!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
