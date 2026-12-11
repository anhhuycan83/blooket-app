import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/ui/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('AppTheme loads its fonts from bundled assets offline',
      (tester) async {
    final previous = GoogleFonts.config.allowRuntimeFetching;
    GoogleFonts.config.allowRuntimeFetching = false;
    addTearDown(() => GoogleFonts.config.allowRuntimeFetching = previous);

    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    expect(assets, contains('assets/fonts/nunito/Nunito-Regular.ttf'));
    expect(assets,
        contains('assets/fonts/be_vietnam_pro/BeVietnamPro-Regular.ttf'));

    late ThemeData theme;
    await tester.runAsync(() async {
      theme = AppTheme.lightTheme;
      await GoogleFonts.pendingFonts();
    });

    expect(theme.textTheme.headlineMedium!.fontFamily, startsWith('Nunito'));
    expect(theme.textTheme.bodyMedium!.fontFamily, startsWith('BeVietnamPro'));
    expect(theme.scaffoldBackgroundColor, AppColors.background);

    await tester.pumpWidget(MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Builder(builder: (context) {
          final textTheme = Theme.of(context).textTheme;
          return Column(children: [
            Text('Tiêu đề', style: textTheme.headlineMedium),
            Text('Nội dung tiếng Việt', style: textTheme.bodyMedium),
          ]);
        }),
      ),
    ));
    expect(find.text('Tiêu đề'), findsOneWidget);
    expect(find.text('Nội dung tiếng Việt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
