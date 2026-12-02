# Movie Catalog

Мобильное приложение для поиска и просмотра информации о фильмах с использованием Flutter, Dart и The Movie Database (TMDB) API.

Проект разрабатывается в рамках курсовой работы по дисциплине «Программирование мобильных устройств» УлГТУ.

## Состояние проекта

Проект находится в разработке. Подготовлено окружение, проверены сборка и запуск базового Flutter-приложения на Android-эмуляторе.

Реализованы сущности и контракты Domain, сетевой слой Data, DTO, мапперы и репозитории для TMDB и синтетических данных. Статический анализ выполнен без замечаний, успешно пройдено 33 теста. Проверка трёх операций TMDB API из Dart завершилась успешно.

Следующий этап — управление состояниями с помощью BLoC и последующая интеграция с пользовательским интерфейсом.

## Функциональные возможности

Целевая функциональность приложения:
- Каталог популярных фильмов с постерами и основной информацией.
- Поиск фильмов по названию с Debounce.
- Серверная пагинация и обновление списка (pull-to-refresh).
- Просмотр подробной информации о фильме.
- Добавление и удаление фильмов из избранного с анимацией и уведомлениями Snackbar.
- Локальное хранение избранного и настроек пользователя.
- Локализация интерфейса и данных (RU/EN).
- Обработка состояний загрузки, отсутствия данных и ошибок.
- Собственная иконка приложения и раздел «О приложении».

## Технологический стек

### Окружение разработки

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
| Тестовое устройство | Medium Phone, Android 16 (API 36), x86_64 |

### Целевые технологии приложения

| Назначение | Технология |
| --- | --- |
| Пользовательский интерфейс | Flutter, Material Design |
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
| Автоматизация | Makefile (планируется) |

Версии зависимостей определяются в `pubspec.yaml` и фиксируются в `pubspec.lock`.

## Архитектура

Предусмотрено разделение приложения на три основных слоя:

- **Presentation** — экранные формы, виджеты, события, состояния и BLoC.
- **Domain** — сущности предметной области и интерфейсы репозиториев.
- **Data** — DTO, мапперы, реализации репозиториев, удалённые и локальные источники данных.

Слой Domain не зависит от конкретных реализаций сетевого клиента или локального хранилища. Для разработки и тестирования предусмотрен mock-репозиторий.

### Слой Domain

Реализованы следующие сущности предметной области:

| Сущность | Назначение |
| --- | --- |
| `Movie` | Основная информация о фильме |
| `MovieDetails` | Расширенная информация о фильме |
| `Genre` | Жанр фильма |
| `MoviePage` | Коллекция фильмов и метаданные пагинации |

Определены интерфейсы репозиториев:

- `MovieRepository` — получение каталога, поиск и получение подробной информации о фильмах.
- `FavoritesRepository` — управление избранными фильмами.

Сущности являются неизменяемыми. Логика определения доступности следующей страницы инкапсулирована в классе `MoviePage`. Категории ошибок сетевого репозитория определены в `MovieFailureKind`.

Слой Domain не зависит от Flutter, сетевого клиента, формата передачи данных и локального хранилища. Корректность реализации проверяется модульными тестами в каталоге `test/domain`.

### Слой Data

- `TmdbRemoteDataSource` — HTTP-запросы к TMDB через Dio.
- DTO — десериализация JSON с помощью `json_serializable`.
- `MovieMapper` — преобразование транспортных объектов в сущности Domain.
- `TmdbMovieRepository` — каталог, поиск, подробности и обработка ошибок.
- `MockMovieRepository` — альтернативный источник из 48 синтетических фильмов.

Общие компоненты конфигурации и HTTP-клиента находятся в `lib/core`. Сетевой репозиторий учитывает предел TMDB в 500 страниц. Локальное хранение пока не реализовано.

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

Локальная конфигурация исключается из Git. Перед добавлением токена проверьте правило исключения:

```powershell
git check-ignore -v config/env.local.json
```

### 3. Запуск приложения

Запустите Android-эмулятор или подключите Android-устройство:

```powershell
flutter devices
flutter run --dart-define-from-file=config/env.local.json
```

На текущем этапе запускается базовое приложение Flutter. Сетевой репозиторий реализован, но ещё не подключён к интерфейсу.

## Проверка качества кода

```powershell
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```

Исходный код оформляется в соответствии с рекомендациями [Effective Dart: Style](https://dart.dev/effective-dart/style).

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

## Безопасность конфигурации

- Действительные API-ключи и токены не должны храниться в исходном коде и публиковаться в Git.
- Файл `config/env.example.json` содержит только шаблон, а `config/env.local.json` предназначен исключительно для локальной разработки.
- Передача параметров через `--dart-define-from-file` предотвращает случайное размещение токена в исходниках, но не обеспечивает его секретность в скомпилированном приложении.
- Сборки с действительным токеном не предназначены для публичного распространения. Для промышленного применения следует рассмотреть серверный посредник с хранением секретов на сервере.

## TMDB Attribution

Источником информации о фильмах и изображений является [The Movie Database (TMDB)](https://www.themoviedb.org).

> This product uses the TMDB API but is not endorsed or certified by TMDB.

Проект является независимым учебным приложением, не связанным с TMDB. Использование API и предоставляемых материалов регулируется условиями TMDB. Права на изображения и другие материалы принадлежат соответствующим правообладателям.

При реализации раздела «О приложении» будет размещён официальный логотип TMDB и уведомление об использовании API в соответствии с требованиями атрибуции.

## Источники и технические референсы

- [Flutter Documentation](https://docs.flutter.dev/)
- [Effective Dart](https://dart.dev/effective-dart)
- [BLoC Documentation](https://bloclibrary.dev/)
- [TMDB API Documentation](https://developer.themoviedb.org/docs/getting-started)
- [TMDB API — FAQ and attribution requirements](https://developer.themoviedb.org/docs/faq)
- [TMDB Terms of Use](https://www.themoviedb.org/terms-of-use)
- [TMDB Privacy Policy](https://www.themoviedb.org/privacy-policy)
