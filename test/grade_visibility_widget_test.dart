import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/curriculum.dart';
import 'package:frontend/services/data_service.dart';
import 'package:frontend/ui/screens/subjects_screen.dart';
import 'package:frontend/ui/screens/weeks_screen.dart';

SubjectItem subject(String name, String week) => SubjectItem.fromJson({
  'id': 'shared', 'name': name, 'weeks': [
    {'weekNumber': 1, 'title': week, 'subTitle': ''},
  ],
});

GradeItem grade(String id, String name, SubjectItem item) => GradeItem(
  id: id, name: name, gradeNumber: 5, enabled: true, subjects: [item],
);

void main() {
  testWidgets('Trang chủ ẩn tab và footer, điều hướng tab còn lại', (tester) async {
    final service = DataService();
    final oldUrl = service.baseUrl;
    service.baseUrl = null;
    addTearDown(() => service.baseUrl = oldUrl);
    await tester.binding.setSurfaceSize(const Size(1000, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: SubjectsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Lớp 6'), findsNothing);
    expect(find.text('Lớp 7'), findsNothing);
    expect(find.text('Lớp 5'), findsOneWidget);
    expect(find.text('Học Vui'), findsOneWidget);
    expect(find.text('TOEIC'), findsOneWidget);
    expect(find.text('5 môn'), findsOneWidget);
    expect(find.text('Tiếng Hàn (Korea)'), findsNothing);
    await tester.tap(find.text('Tiếng Hàn'));
    await tester.pumpAndSettle();
    expect(find.text('Tiếng Hàn (Korea)'), findsOneWidget);
    expect(find.text('1 môn'), findsOneWidget);
    await tester.tap(find.text('Tiếng Hàn (Korea)'));
    await tester.pumpAndSettle();
    expect(find.byType(WeeksScreen), findsOneWidget);
    expect(find.text('W1'), findsOneWidget);
    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lớp 5'));
    await tester.pumpAndSettle();
    expect(find.text('Tiếng Hàn (Korea)'), findsNothing);
    expect(find.text('Nhật ký cập nhật'), findsNothing);
    expect(find.textContaining('App v'), findsNothing);
    expect(find.textContaining('BE v'), findsNothing);
    await tester.tap(find.text('TOEIC'));
    await tester.pumpAndSettle();
    expect(find.text('ETS 2026 - Listening'), findsWidgets);
    await tester.tap(find.text('ETS 2026 - Listening').first);
    await tester.pumpAndSettle();
    expect(find.byType(WeeksScreen), findsOneWidget);
    expect(find.text('Lớp 6'), findsNothing);
    expect(find.text('Lớp 7'), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Danh sách tuần giữ môn đã chọn và không có thanh chuyển khối', (tester) async {
    final first = subject('Môn đầu', 'Tuần đầu');
    final second = subject('Môn TOEIC', 'Tuần TOEIC');
    final grades = [grade('g5', 'Lớp 5', first), grade('g6', 'Lớp 6', first),
      grade('g7', 'Lớp 7', first), grade('toeic', 'TOEIC', second)];
    await tester.pumpWidget(MaterialApp(home: WeeksScreen(grades: grades, currentGradeIndex: 3, subject: second)));
    expect(find.text('Môn TOEIC • TOEIC'), findsOneWidget);
    expect(find.text('Tuần TOEIC'), findsOneWidget);
    expect(find.text('Tuần đầu'), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byTooltip('Quay lại'), findsOneWidget);
    expect(find.byTooltip('Trang chủ'), findsOneWidget);
    expect(find.byTooltip('Tiếp'), findsOneWidget);
    expect(grades.length, 4);
    expect(tester.takeException(), isNull);
  });
}
