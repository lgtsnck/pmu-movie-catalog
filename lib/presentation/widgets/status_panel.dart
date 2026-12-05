import 'package:material_ui/material_ui.dart';

import '../../domain/errors/movie_repository_exception.dart';

/// Temporary Russian copy, to be migrated to generated localizations.
String movieFailureMessage(MovieFailureKind? failure) => switch (failure) {
  MovieFailureKind.network => 'Нет соединения с сервером.',
  MovieFailureKind.timeout => 'Сервер не ответил вовремя.',
  MovieFailureKind.unauthorized => 'Не удалось авторизоваться в TMDB.',
  MovieFailureKind.forbidden => 'Доступ к данным ограничен.',
  MovieFailureKind.notFound => 'Фильм не найден.',
  MovieFailureKind.rateLimited => 'Слишком много запросов. Повторите позже.',
  MovieFailureKind.server => 'Сервис временно недоступен.',
  MovieFailureKind.invalidResponse => 'Получен некорректный ответ сервера.',
  MovieFailureKind.cancelled => 'Запрос отменён.',
  MovieFailureKind.unexpected || null => 'Не удалось загрузить данные.',
};

class StatusPanel extends StatelessWidget {
  const StatusPanel({
    required this.message,
    required this.icon,
    this.onRetry,
    super.key,
  });

  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 40, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Повторить')),
        ],
      ],
    ),
  );
}
