import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pmu_movie_catalog/data/repositories/mock_movie_repository.dart';
import 'package:pmu_movie_catalog/data/repositories/shared_preferences_favorites_repository.dart';
import 'package:pmu_movie_catalog/data/repositories/shared_preferences_settings_repository.dart';
import 'package:pmu_movie_catalog/domain/entities/app_settings.dart';
import 'package:pmu_movie_catalog/presentation/movie_catalog_app.dart';
import 'package:pmu_movie_catalog/presentation/screens/about_screen.dart';

import 'support/fake_preferences.dart';

Future<void> _openAbout(WidgetTester tester, {bool english = false}) async {
  final prefs = createPreferences({});
  await tester.pumpWidget(
    MovieCatalogApp(
      repository: MockMovieRepository(),
      favoritesRepository: SharedPreferencesFavoritesRepository(
        preferences: prefs,
        isMock: true,
      ),
      settingsRepository: SharedPreferencesSettingsRepository(prefs),
      initialSettings: AppSettings(
        language: english ? AppLanguage.english : AppLanguage.russian,
        appearance: english ? AppAppearance.light : AppAppearance.dark,
      ),
      isMock: true,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('nav-settings')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const ValueKey('open-about')));
  await tester.tap(find.byKey(const ValueKey('open-about')));
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    180,
    scrollable: find
        .descendant(
          of: find.byType(AboutScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'about screen shows application branding and TMDB attribution in Russian',
    (tester) async {
      await _openAbout(tester);
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('О приложении'), findsOneWidget);
      expect(find.byKey(const ValueKey('about-app-icon')), findsOneWidget);
      expect(find.text('Версия ${AboutScreen.version}'), findsOneWidget);
      expect(find.byKey(const ValueKey('about-tmdb-logo')), findsOneWidget);
      await _scrollTo(tester, find.text(AboutScreen.attribution));
      expect(find.text(AboutScreen.attribution), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Настройки'), findsWidgets);
      expect(find.byType(AboutScreen), findsNothing);
    },
  );

  testWidgets(
    'about screen is localized in English and retains original TMDB notice',
    (tester) async {
      await _openAbout(tester, english: true);
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Version ${AboutScreen.version}'), findsOneWidget);
      await _scrollTo(tester, find.text(AboutScreen.attribution));
      expect(find.text(AboutScreen.attribution), findsOneWidget);
      await _scrollTo(tester, find.byKey(const ValueKey('component-licenses')));
      expect(find.text('Component licenses'), findsOneWidget);
    },
  );

  testWidgets('source code action copies the repository URL', (tester) async {
    await _openAbout(tester);
    final target = find.byKey(const ValueKey('copy-repository-link'));
    await _scrollTo(tester, target);
    final messenger = tester.binding.defaultBinaryMessenger;
    String? copied;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(copied, AboutScreen.repositoryUrl);
    expect(find.text('Ссылка скопирована'), findsOneWidget);
  });
}
