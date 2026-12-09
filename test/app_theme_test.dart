import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppBar system UI overlay', () {
    test('does not configure deprecated system bar colors', () {
      // Inspect the declaration instead of evaluating AppTheme.lightTheme, which
      // initializes Google Fonts and may require runtime font assets in CI.
      final source = File('lib/ui/theme/app_theme.dart').readAsStringSync();
      final appBarStart = source.indexOf('appBarTheme: const AppBarTheme(');
      expect(appBarStart, greaterThanOrEqualTo(0));

      final overlayStart = source.indexOf('systemOverlayStyle:', appBarStart);
      expect(overlayStart, greaterThan(appBarStart));
      final styleStart = source.indexOf('SystemUiOverlayStyle(', overlayStart);
      expect(styleStart, greaterThan(overlayStart));
      final styleEnd = source.indexOf('),', styleStart);
      expect(styleEnd, greaterThan(styleStart));
      final style = source.substring(styleStart, styleEnd + 2);

      expect(style, contains('statusBarIconBrightness: Brightness.dark'));
      expect(style,
          contains('systemNavigationBarIconBrightness: Brightness.dark'));
      expect(style, isNot(contains('statusBarColor:')));
      expect(style, isNot(contains('systemNavigationBarColor:')));
      expect(style, isNot(contains('systemNavigationBarDividerColor:')));
    });
  });
}
