// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get catalog => 'Каталог';

  @override
  String get favorites => 'Избранное';

  @override
  String get settings => 'Настройки';

  @override
  String get searchHint => 'Найти фильм';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get popularMovies => 'Популярные фильмы';

  @override
  String get searchResults => 'Результаты поиска';

  @override
  String loadedCount(int count) {
    return 'Загружено: $count';
  }

  @override
  String get refreshList => 'Обновить список';

  @override
  String get noMovies => 'Фильмы не найдены.';

  @override
  String get loadMore => 'Загрузить ещё';

  @override
  String get retryPage => 'Повторить загрузку страницы';

  @override
  String get allMoviesLoaded => 'Все доступные фильмы загружены';

  @override
  String get favoritesLoadError => 'Не удалось загрузить избранное.';

  @override
  String get favoritesEmpty => 'В избранном пока нет фильмов.';

  @override
  String get unknownYear => 'Год неизвестен';

  @override
  String get unrated => 'Без оценки';

  @override
  String runtimeMinutes(int count) {
    return '$count мин';
  }

  @override
  String voteCount(int count) {
    return 'Голосов: $count';
  }

  @override
  String get overview => 'Описание';

  @override
  String get noOverview => 'Описание отсутствует.';

  @override
  String get addFavorite => 'Добавить в избранное';

  @override
  String get removeFavorite => 'Удалить из избранного';

  @override
  String get favoriteAdded => 'Фильм добавлен в избранное';

  @override
  String get favoriteRemoved => 'Фильм удалён из избранного';

  @override
  String get favoriteSaveError =>
      'Не удалось сохранить избранное. Повторите попытку.';

  @override
  String get networkError => 'Нет соединения с сервером.';

  @override
  String get timeoutError => 'Сервер не ответил вовремя.';

  @override
  String get unauthorizedError => 'Не удалось авторизоваться в TMDB.';

  @override
  String get forbiddenError => 'Доступ к данным ограничен.';

  @override
  String get notFoundError => 'Фильм не найден.';

  @override
  String get rateLimitError => 'Слишком много запросов. Повторите позже.';

  @override
  String get serverError => 'Сервис временно недоступен.';

  @override
  String get invalidResponseError => 'Получен некорректный ответ сервера.';

  @override
  String get cancelledError => 'Запрос отменён.';

  @override
  String get unexpectedError => 'Не удалось загрузить данные.';

  @override
  String get retry => 'Повторить';

  @override
  String get language => 'Язык';

  @override
  String get appearance => 'Оформление';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get lightTheme => 'Светлая';

  @override
  String get darkTheme => 'Тёмная';

  @override
  String get systemTheme => 'Системная';

  @override
  String get languageHint =>
      'Изменяет язык интерфейса и новых запросов TMDB. Названия сохранённых фильмов остаются в исходном виде.';

  @override
  String get settingsSaveError =>
      'Не удалось сохранить настройки. Повторите попытку.';

  @override
  String get configError =>
      'Не настроен доступ к TMDB. Проверьте конфигурацию запуска или используйте тестовый режим USE_MOCK_DATA.';

  @override
  String get about => 'О приложении';

  @override
  String get aboutDescription => 'Мобильный каталог фильмов';

  @override
  String get aboutCourse =>
      'Курсовой проект по дисциплине «Программирование мобильных устройств» (УлГТУ).';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get dataSource => 'Источник данных';

  @override
  String get tmdbDescription =>
      'Информация о фильмах и изображения предоставляются сервисом The Movie Database (TMDB).';

  @override
  String get sourceCode => 'Исходный код';

  @override
  String get copyRepository => 'Копировать ссылку GitHub';

  @override
  String get linkCopied => 'Ссылка скопирована';

  @override
  String get linkCopyError => 'Не удалось скопировать ссылку.';

  @override
  String get componentLicenses => 'Лицензии компонентов';
}
