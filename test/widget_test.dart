import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('App renders correctly test', (WidgetTester tester) async {
    await tester.pumpWidget(const BlooketLearnApp());
    expect(find.byType(BlooketLearnApp), findsOneWidget);
    // Font loading posts a system-font change that needs a frame before teardown.
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
  });
}
