import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePreferences extends Mock implements SharedPreferencesAsync {}

/// In-memory platform substitute for tests of the real repository.
FakePreferences createPreferences(Map<String, String> values) {
  final preferences = FakePreferences();
  when(() => preferences.getString(any())).thenAnswer((invocation) async {
    return values[invocation.positionalArguments.single as String];
  });
  when(() => preferences.setString(any(), any()))
      .thenAnswer((invocation) async {
        values[invocation.positionalArguments[0] as String] =
            invocation.positionalArguments[1] as String;
      });
  return preferences;
}
