import 'package:material_ui/material_ui.dart';

import '../localization.dart';

import '../../domain/errors/movie_repository_exception.dart';

/// Maps domain failures to localized messages.
String movieFailureMessage(BuildContext context, MovieFailureKind? failure) =>
    switch (failure) {
      MovieFailureKind.network => context.l10n.networkError,
      MovieFailureKind.timeout => context.l10n.timeoutError,
      MovieFailureKind.unauthorized => context.l10n.unauthorizedError,
      MovieFailureKind.forbidden => context.l10n.forbiddenError,
      MovieFailureKind.notFound => context.l10n.notFoundError,
      MovieFailureKind.rateLimited => context.l10n.rateLimitError,
      MovieFailureKind.server => context.l10n.serverError,
      MovieFailureKind.invalidResponse => context.l10n.invalidResponseError,
      MovieFailureKind.cancelled => context.l10n.cancelledError,
      MovieFailureKind.unexpected || null => context.l10n.unexpectedError,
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
          FilledButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ],
    ),
  );
}
