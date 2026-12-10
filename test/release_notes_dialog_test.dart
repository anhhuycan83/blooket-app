import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/release_notes_data.dart';

void main() {
  for (final scenario in [(320.0, 1.0), (320.0, 2.0), (390.0, 1.0)]) {
    testWidgets('release notes fit at width ${scenario.$1}, text scale ${scenario.$2}',
        (tester) async {
      tester.view.physicalSize = Size(scenario.$1, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scenario.$2),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(builder: (context) => TextButton(
            onPressed: () => ReleaseNotesData.showReleaseNotesDialog(context),
            child: const Text('Open'),
          )),
        ),
      ));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final latest = ReleaseNotesData.history.first;
      final version = find.text(latest.version);
      final date = find.text('(${latest.build} • ${latest.date})');
      final badge = find.text('Mới nhất');
      final dialog = tester.getRect(find.byType(Dialog));
      final header = find.ancestor(of: badge, matching: find.byType(Wrap)).first;
      for (final finder in [version, date, badge]) {
        expect(finder, findsOneWidget);
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        final rect = tester.getRect(finder);
        expect(dialog.contains(rect.topLeft), isTrue);
        expect(dialog.contains(rect.bottomRight), isTrue);
        final headerRect = tester.getRect(header);
        expect(rect.left, greaterThanOrEqualTo(headerRect.left));
        expect(rect.right, lessThanOrEqualTo(headerRect.right));
        expect(rect.top, greaterThanOrEqualTo(headerRect.top));
        expect(rect.bottom, lessThanOrEqualTo(headerRect.bottom));
        expect(tester.renderObject<RenderParagraph>(finder).didExceedMaxLines, isFalse);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
