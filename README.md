# Movie Catalog

Мобильное приложение для поиска и просмотра информации о фильмах с использованием Flutter, Dart и The Movie Database (TMDB) API.

Проект выполнен в рамках курсовой работы по дисциплине «Программирование мобильных устройств» УлГТУ.

## Состояние проекта

Основная функциональность готова. Каталог, поиск, подробности, избранное и настройки проверены на Android-эмуляторе с реальным API TMDB и синтетическими данными. Избранное и настройки сохраняются после перезапуска. В избранном доступны сохранённые карточки без подключения к сети.

Пройдены все 87 автоматизированных тестов, статический анализ завершён без замечаний. Сборка APK автоматизирована через GNU Make. Версия 1.0.0 собрана в режиме Release с реальными данными TMDB и с синтетическими данными. Установка и работа TMDB-сборки проверены на Android-эмуляторе.

## Функциональные возможности

- Каталог популярных фильмов с постерами и основной информацией.
- Поиск фильмов по названию с Debounce.
- Серверная пагинация и обновление списка (pull-to-refresh).
- Просмотр подробной информации о фильме.
- Обработка состояний загрузки, отсутствия данных и ошибок.
- Добавление и удаление фильмов из избранного с анимацией и уведомлениями Snackbar.
- Локальное хранение избранного и просмотр сохранённого списка без сети.
- Переключение между каталогом, избранным и настройками с сохранением состояния каталога.
- Локальное хранение настроек и выбор светлой, тёмной или системной темы.
- Локализация интерфейса и новых запросов TMDB (RU/EN).

- Собственная иконка приложения, сведения о проекте, атрибуция TMDB и лицензии компонентов.

## Интерфейс приложения

Основные экранные формы показаны ниже. Полный комплект из 21 скриншота находится в [галерее](docs/screenshots/README.md).

| Каталог | Избранное | О приложении |
| :---: | :---: | :---: |
| <img src="docs/screenshots/catalog.png" alt="Каталог" width="230"> | <img src="docs/screenshots/favorites.png" alt="Избранное" width="230"> | <img src="docs/screenshots/about_ru.png" alt="О приложении" width="230"> |

Из каталога можно открыть подробности фильма, сохранить его в избранное и перейти к настройкам. Сведения об источнике данных и лицензиях доступны из раздела «О приложении».

## Технологический стек

### Окружение разработки

В таблице приведены версии инструментов, использованных при разработке и проверке проекта.

| Компонент | Версия |
| --- | --- |
| ОС | Windows 11 25H2 |
| IDE | Android Studio Rabbit 2 |
| Flutter Plugin | 98.0.0 |
| Flutter SDK | 3.50.1 (Stable) |
| Dart SDK | 3.14.0 |
| Flutter DevTools | 2.61.0 |
| Android SDK Platform | 36.1 |
| Android SDK Build-Tools | 36.1.0 (по `flutter doctor`) |
| Android SDK Platform-Tools | 37.0.3 |
| Android NDK | 28.2.13676358 |
| Android Emulator | 37.3.10 |
| JDK (JBR) | 25.0.4.1 |
| Gradle | 9.5.0 |
| Git | 2.56.1.windows.1 |
| GNU Make | 4.4.1 |
| Тестовое устройство | Medium Phone, Android 16 (API 36), x86_64 |

Окружение рассчитано на разработку и тестирование Android-приложения.

### Технологии приложения

Основные библиотеки и их назначение приведены в таблице.

| Назначение | Технология |
| --- | --- |
| Пользовательский интерфейс | Flutter, Material Design 3 (`material_ui`) |
| Архитектура | Presentation / Domain / Data |
| Управление состояниями | BLoC (`flutter_bloc`) |
| Конкурентная обработка событий и Debounce | `bloc_concurrency`, `stream_transform` |
| HTTP-клиент | `dio` |
| Сериализация DTO | `json_annotation`, `json_serializable` |
| Локальное хранение | `shared_preferences` |
| Кэширование изображений | `cached_network_image` |
| Локализация | Flutter Localizations, `intl` |
| Тестирование | `flutter_test`, `bloc_test`, `mocktail` |
| Статический анализ | `flutter_lints` |
| Генерация иконок | `flutter_launcher_icons` |
| Автоматизация | GNU Make, Makefile |

Перечисленные библиотеки обеспечивают работу приложения, генерацию ресурсов и автоматизированное тестирование. Версии зависимостей определяются в `pubspec.yaml` и фиксируются в `pubspec.lock`.

## Архитектура

Приложение разделено на три основных слоя:

- **Presentation** — экранные формы, виджеты, события, состояния и BLoC.
- **Domain** — сущности предметной области и интерфейсы репозиториев.
- **Data** — DTO, мапперы, реализации репозиториев, удалённые и локальные источники данных.

Слой Domain не зависит от конкретных реализаций сетевого клиента или локального хранилища. Для разработки и тестирования используется mock-репозиторий.

### Слой Domain

Реализованы следующие сущности предметной области:

| Сущность | Назначение |
| --- | --- |
| `Movie` | Основная информация о фильме |
| `MovieDetails` | Расширенная информация о фильме |
| `Genre` | Жанр фильма |
| `MoviePage` | Коллекция фильмов и метаданные пагинации |
| `AppSettings` | Язык интерфейса и режим оформления |

Определены интерфейсы репозиториев:

- `MovieRepository` — получение каталога, поиск и получение подробной информации о фильмах.
- `FavoritesRepository` — управление избранными фильмами.
- `SettingsRepository` — загрузка и сохранение настроек.

Сущности неизменяемы. Доступность следующей страницы определяет класс `MoviePage`. Категории ошибок сетевого репозитория определены в `MovieFailureKind`.

Слой Domain не зависит от Flutter, сетевого клиента, формата передачи данных и локального хранилища. Корректность реализации проверяется модульными тестами в каталоге `test/domain`.

### Слой Data

- `TmdbRemoteDataSource` — HTTP-запросы к TMDB через Dio.
- DTO — десериализация JSON с помощью `json_serializable`.
- `MovieMapper` — преобразование транспортных объектов в сущности Domain.
- `TmdbMovieRepository` — каталог, поиск, подробности и обработка ошибок.
- `MockMovieRepository` — альтернативный источник из 48 синтетических фильмов.

Общие компоненты конфигурации и HTTP-клиента находятся в `lib/core`. Сетевой репозиторий учитывает предел TMDB в 500 страниц. `SharedPreferencesFavoritesRepository` сохраняет основные сведения о фильмах в JSON через `SharedPreferencesAsync`. Для Mock и TMDB используются разные ключи. Список избранного доступен без сети, подробности запрашиваются через `MovieRepository`. `SharedPreferencesSettingsRepository` хранит язык и тему в отдельной записи `app_settings_v1`.

### Слой Presentation — управление состояниями

В `lib/presentation/bloc` находятся четыре компонента:

- `CatalogBloc` — первоначальная загрузка, поиск с Debounce 350 мс, пагинация, обновление, изменение языка данных и повторные запросы.
- `MovieDetailsBloc` — загрузка подробной информации о фильме и повторная попытка при ошибке.
- `FavoritesCubit` — загрузка, добавление и удаление избранных фильмов через `FavoritesRepository`.
- `SettingsCubit` — изменение языка и темы после успешного сохранения.

Компоненты каталога и подробностей используют контракт `MovieRepository`. Устаревшие ответы не изменяют актуальное состояние. При обновлении и подгрузке страниц сохраняются уже полученные фильмы, повторяющиеся идентификаторы исключаются.

Тесты BLoC находятся в `test/presentation/bloc` и не требуют сетевого доступа.

### Слой Presentation — пользовательский интерфейс

- `MovieCatalogApp` — внедрение репозиториев и создание CatalogBloc, FavoritesCubit и SettingsCubit.
- `HomeScreen` — нижняя навигация и сохранение состояния вкладок через IndexedStack.
- `FavoritesScreen` — локальный список избранных фильмов.
- `CatalogScreen` — поиск, список карточек, обновление и постраничная загрузка.
- `MovieDetailsScreen` — подробные сведения о выбранном фильме.
- `MovieCard`, `MovieArtwork`, `StatusPanel`, `FavoriteButton` — переиспользуемые компоненты отображения данных и состояний.
- `SettingsScreen` — выбор языка и темы, переход к сведениям о приложении.
- `AboutScreen` — версия, источник данных, копирование ссылки на GitHub и просмотр лицензий.
- `AppTheme` — светлая и тёмная темы Material 3, поддержка системного режима.
- `AppLocalizations` — локализованные строки, сформированные из ARB-ресурсов в `lib/l10n`.

Репозиторий выбирается в `main.dart` при запуске. Для изображений используется `cached_network_image` и CDN TMDB. Виджетные тесты используют синтетические данные. Изменения избранного отражаются на всех экранах, а сохранение сопровождается уведомлением Snackbar.

Пояснительная записка и проектные диаграммы находятся в [docs](docs/README.md).

## Установка и запуск

Команды приведены для Windows PowerShell. Для работы необходимы Flutter SDK, настроенный Android SDK и Android-устройство либо эмулятор.

### 1. Клонирование репозитория

```powershell
git clone https://github.com/lgtsnck/pmu-movie-catalog.git
cd pmu-movie-catalog
flutter doctor -v
flutter pub get
```

### 2. Настройка TMDB API

Зарегистрируйтесь на [TMDB](https://www.themoviedb.org), оформите доступ к Developer API и получите **API Read Access Token**.

Создайте локальную конфигурацию на основе публичного шаблона:

```powershell
Copy-Item config/env.example.json config/env.local.json
```

Заполните `config/env.local.json`:

```json
{
  "TMDB_BASE_URL": "https://api.themoviedb.org/3/",
  "TMDB_READ_ACCESS_TOKEN": "YOUR_READ_ACCESS_TOKEN"
}
```

Вместо `YOUR_READ_ACCESS_TOKEN` укажите собственный токен доступа, без префикса `Bearer`.

Локальная конфигурация исключена из Git. Проверить правило исключения можно командой:

```powershell
git check-ignore -v config/env.local.json
```

### 3. Запуск приложения

Запустите Android-эмулятор или подключите Android-устройство:

```powershell
flutter devices
flutter run --dart-define-from-file=config/env.local.json
```

Для запуска без токена и сетевого доступа можно использовать синтетические данные:

```powershell
flutter run --dart-define=USE_MOCK_DATA=true
```

Язык и тема применяются без перезапуска. При смене языка каталог запрашивает данные повторно, а сохранённые названия фильмов в избранном остаются прежними.

В обоих режимах используется один интерфейс. Тестовый режим обозначается словом Mock в заголовке каталога.

### Примечание для Windows

Если проект размещён не на системном диске и сборка Kotlin завершается ошибкой инкрементального кэша, можно разместить Pub Cache на том же диске, что и проект. Например, задать пользовательскую переменную `PUB_CACHE` со значением `F:\Cache\pub`, добавить `%PUB_CACHE%\bin` в `Path`, перезапустить IDE и выполнить `flutter clean` и `flutter pub get`. Это локальная настройка окружения, а не обязательное требование проекта.

## Проверка качества кода

```powershell
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```

Исходный код оформляется в соответствии с рекомендациями [Effective Dart: Style](https://dart.dev/effective-dart/style).

### Генерация локализации

После изменения ARB-ресурсов выполните:

```powershell
flutter gen-l10n
```

В `l10n.yaml` задан заголовок `// ignore_for_file: deprecated_member_use` для сгенерированных файлов, чтобы исключить замечания генератора Flutter 3.50 об устаревших делегатах. В приложении используются делегаты `material_ui`. Сгенерированный код вручную не редактируется.

### Генерация DTO и проверка API

При изменении транспортных моделей обновите файлы сериализации:

```powershell
dart run build_runner build
```

Для проверки реального TMDB API независимо от интерфейса используйте:

```powershell
dart run tool/tmdb_smoke.dart
```

Инструмент читает `config/env.local.json` и выводит только метаданные результатов и статус проверки. Для модульных тестов действительный токен не требуется.

### Генерация иконок Android

Исходные изображения и сведения об их лицензиях находятся в [assets](assets/README.md). Иконка создана на основе Lucide Clapperboard. После изменения графических ресурсов и `flutter_launcher_icons.yaml` обновите Android-иконки командой:

```powershell
dart run flutter_launcher_icons
```

Сгенерированные ресурсы находятся в `android/app/src/main/res`.

## Автоматизация и сборка APK

В корне проекта находится `Makefile` с командами для разработки, проверки и сборки приложения. Для работы нужен GNU Make. На Windows используется нативная версия GNU Make 4.4.1, установленная через WinGet.

```powershell
winget install --id ezwinports.make --exact
make --version
make help
```

Основные команды приведены в таблице.

| Команда | Назначение |
| --- | --- |
| `make doctor` / `make devices` | Проверка окружения и устройств |
| `make deps` | Получение зависимостей |
| `make l10n` / `make dto` / `make icons` | Генерация локализации, сериализаторов и иконок |
| `make diagrams` | Генерация диаграммы классов Mermaid (требуется diagram_dart 0.4.0) |
| `make format` / `make format-check` | Форматирование и его проверка |
| `make analyze` / `make test` | Анализ и автоматизированные тесты |
| `make check` | Получение зависимостей, локализация, анализ и тесты |
| `make smoke` | Проверка TMDB API |
| `make run-mock` / `make run-tmdb` | Запуск с синтетическими или реальными данными |
| `make apk-mock` / `make apk-tmdb` | Сборка APK в режиме Release |
| `make clean` | Очистка результатов сборки |

Команды Make заменяют повторяющиеся вызовы Flutter и Dart. Для запуска на конкретном устройстве можно указать `DEVICE`, например `make run-tmdb DEVICE=emulator-5554`.

### Сборка и установка

Для демонстрационной сборки токен TMDB не нужен.

```powershell
make apk-mock
```

Для сборки с реальными данными используется локальная конфигурация `config/env.local.json`.

```powershell
make smoke
make apk-tmdb
```

Обе команды сборки сначала получают зависимости, генерируют локализацию, выполняют статический анализ и тесты. APK создаётся только после успешного завершения этих операций. Результат находится в `build/app/outputs/flutter-apk/app-release.apk`. При следующей сборке файл заменяется, поэтому варианты APK удобно сохранять под разными именами.

Для установки через ADB каталог `platform-tools` Android SDK должен быть доступен через `Path`. Например, на Windows можно добавить `%ANDROID_HOME%\platform-tools`, предварительно задав `ANDROID_HOME` с путём к SDK. После подключения устройства выполняются команды:

```powershell
adb devices -l
adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-release.apk
```

Идентификатор устройства выбирается из вывода `adb devices -l`. После установки приложение открывается из меню Android. Для локальной проверки Release APK подписывается отладочным ключом, отдельная подпись для публикации в магазинах приложений не настроена.

В [GitHub Releases](https://github.com/lgtsnck/pmu-movie-catalog/releases) предусмотрена публикация демонстрационного APK версии 1.0.0 с синтетическими данными. Сборка с TMDB остаётся локальной, поскольку содержит токен. Для демонстрационного APK публикуется контрольная сумма SHA-256 после проверки установочного файла.

## Локальная конфигурация и токен

Действительные API-ключи и токены не хранятся в исходном коде и не публикуются в Git. В репозитории находится только шаблон `config/env.example.json`, а рабочая конфигурация хранится локально в `config/env.local.json`.

Передача токена через `--dart-define-from-file` позволяет не записывать его в исходники, но токен всё равно можно извлечь из скомпилированного приложения. Поэтому сборки с действительным токеном предназначены для личного использования. Для публичного приложения можно использовать серверный посредник, который хранит токен на сервере.

## TMDB Attribution

Источником информации о фильмах и изображений является [The Movie Database (TMDB)](https://www.themoviedb.org).

> This product uses the TMDB API but is not endorsed or certified by TMDB.

Movie Catalog — независимый некоммерческий учебный проект. Права на изображения и другие материалы принадлежат их правообладателям. Официальный логотип и уведомление TMDB размещены на экране «О приложении» и доступны на обоих языках. Условия использования приведены в ссылках ниже.

Иконка приложения основана на [Lucide Clapperboard](https://lucide.dev/icons/clapperboard) (ISC). [Лицензия](assets/licenses/lucide.txt) также доступна в приложении.

## Документация и источники

- [Flutter Documentation](https://docs.flutter.dev/)
- [Effective Dart](https://dart.dev/effective-dart)
- [BLoC Documentation](https://bloclibrary.dev/)
- [TMDB API Documentation](https://developer.themoviedb.org/docs/getting-started)
- [TMDB API — FAQ and attribution requirements](https://developer.themoviedb.org/docs/faq)
- [TMDB Terms of Use](https://www.themoviedb.org/terms-of-use)
- [TMDB Privacy Policy](https://www.themoviedb.org/privacy-policy)
- [TMDB API — Errors](https://developer.themoviedb.org/docs/errors)
- [TMDB Logos & Attribution](https://www.themoviedb.org/about/logos-attribution)
- [Dio](https://pub.dev/packages/dio)
- [json_serializable](https://pub.dev/packages/json_serializable)
- [SharedPreferences](https://pub.dev/packages/shared_preferences)
- [Flutter — Internationalizing apps](https://docs.flutter.dev/ui/internationalization)
- [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)
- [Lucide](https://lucide.dev/)
- [Mermaid](https://mermaid.js.org/)
- [GNU Make Manual](https://www.gnu.org/software/make/manual/)
