import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/curriculum.dart';
import 'package:frontend/services/data_service.dart';
import 'package:frontend/ui/screens/lesson_hub_screen.dart';
import 'package:frontend/ui/screens/weeks_screen.dart';

void main() {
  final service = DataService();
  late String? oldUrl;

  setUp(() {
    oldUrl = service.baseUrl;
    service.baseUrl = null;
  });
  tearDown(() => service.baseUrl = oldUrl);

  for (final subjectId in ['english', 'math', 'science']) {
    testWidgets('$subjectId: curriculum offline và mở W10 / ôn tập', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final grades = (await tester.runAsync(service.getCurriculumTree))!;
      expect(service.isUsingLiveBackend, isFalse);
      final gradeIndex = grades.indexWhere((grade) => grade.id == 'g5');
      expect(gradeIndex, isNonNegative);
      final grade = grades[gradeIndex];
      final subject = grade.subjects.singleWhere((subject) => subject.id == subjectId);
      for (final entry in <int, String>{1001: 'W10', 11: 'W11', 14: 'W14', 10: 'Ôn Tập HK1'}.entries) {
        final matches = subject.weeks.where((week) => week.weekNumber == entry.key).toList();
        expect(matches, hasLength(1), reason: '$subjectId ID ${entry.key}');
        expect(matches.single.title, entry.value);
      }

      await tester.pumpWidget(MaterialApp(home: WeeksScreen(
        grades: grades, currentGradeIndex: gradeIndex, subject: subject,
      )));
      await tester.pumpAndSettle();
      for (final entry in <int, String>{1001: 'W10', 10: 'Ôn Tập HK1'}.entries) {
        final WeekItem week = subject.weeks.singleWhere((week) => week.weekNumber == entry.key);
        final item = find.text(entry.value);
        await tester.scrollUntilVisible(item, 300, scrollable: find.byType(Scrollable).first);
        await tester.tap(item);
        await tester.pumpAndSettle();
        expect(find.byType(LessonHubScreen), findsOneWidget);
        expect(tester.widget<LessonHubScreen>(find.byType(LessonHubScreen)).week, entry.key);
        expect(find.text('${subject.name} • ${week.subTitle}'), findsOneWidget);
        expect(find.textContaining('Bài học chưa có dữ liệu'), findsNothing);
        expect(find.text('Chọn phương thức ôn luyện'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    });
  }
}
