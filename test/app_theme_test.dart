import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/ui/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('AppBar system UI overlay', () {
    test('does not configure deprecated system bar colors', () {
      final style = AppTheme.lightTheme.appBarTheme.systemOverlayStyle;

      expect(style, isNotNull);
      expect(style!.statusBarColor, isNull);
      expect(style.systemNavigationBarColor, isNull);
      expect(style.systemNavigationBarDividerColor, isNull);
      expect(style.statusBarIconBrightness, Brightness.dark);
      expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    });
  });
}
