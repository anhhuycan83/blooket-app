import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:frontend/ui/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The legacy plugin exposes its platform implementation for failure testing.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class FailingStore extends InMemorySharedPreferencesStore {
  FailingStore() : super.withData({'flutter.blooket_shuffle_answers': true});
  bool throwOnWrite = false;
  bool failReload = false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (key == 'flutter.blooket_shuffle_answers') {
      if (throwOnWrite) throw StateError('write failed');
      return false;
    }
    return super.setValue(valueType, key, value);
  }

  @override
  Future<Map<String, Object>> getAll() async {
    if (failReload) throw StateError('read failed');
    return super.getAll();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final throws in [false, true]) {
    testWidgets('failed shuffle save restores persistent state (throws=$throws)', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = FailingStore()..throwOnWrite = throws;
      SharedPreferencesStorePlatform.instance = store;
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();
      final toggle = find.byKey(const ValueKey('shuffle_answers_switch'));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(toggle).value, isTrue);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.text('Không thể lưu cài đặt xáo trộn đáp án.'), findsOneWidget);
      expect(tester.widget<Switch>(toggle).value, isTrue);
      expect(await StorageService().getShuffleAnswers(), isTrue);
    });
  }

  test('failed save and reload never exposes the unconfirmed cache', () async {
    SharedPreferences.setMockInitialValues({});
    final store = FailingStore();
    SharedPreferencesStorePlatform.instance = store;
    final service = StorageService();
    expect(await service.getShuffleAnswers(), isTrue);
    store.failReload = true;
    await expectLater(service.setShuffleAnswers(false), throwsA(
      isA<ShufflePreferenceSaveException>().having((e) => e.restoredValue, 'restored', isNull),
    ));
    await expectLater(service.getShuffleAnswers(), throwsStateError);
    store.failReload = false;
    expect(await service.getShuffleAnswers(), isTrue);
  });
}
