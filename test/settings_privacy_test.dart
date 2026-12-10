import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/ui/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  const url = 'https://blooket.huypham.io.vn/privacy.html';

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  for (final result in [true, false]) {
    testWidgets('Chính sách: launch returns $result', (tester) async {
      MethodCall? call;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (methodCall) async {
        call = methodCall;
        return result;
      });
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.tap(find.text('Chính sách quyền riêng tư'));
      await tester.pumpAndSettle();

      expect(call?.method, 'launch');
      expect(call?.arguments['url'], url);
      expect(find.text('Không thể mở chính sách riêng tư'),
          result ? findsNothing : findsOneWidget);
      if (!result) {
        expect(find.textContaining(url), findsOneWidget);
      }
    });
  }

  testWidgets('Lỗi plugin hiển thị địa chỉ để truy cập thủ công', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
      throw PlatformException(code: 'unavailable');
    });
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.tap(find.text('Chính sách quyền riêng tư'));
    await tester.pumpAndSettle();
    expect(find.text('Không thể mở chính sách riêng tư'), findsOneWidget);
    expect(find.textContaining(url), findsOneWidget);
  });
}
