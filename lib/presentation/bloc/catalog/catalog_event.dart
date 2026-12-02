part of 'catalog_bloc.dart';

sealed class CatalogEvent {
  const CatalogEvent();
}

final class CatalogStarted extends CatalogEvent {
  const CatalogStarted();
}

final class CatalogQueryChanged extends CatalogEvent {
  const CatalogQueryChanged(this.query);

  final String query;
}

final class CatalogLanguageChanged extends CatalogEvent {
  const CatalogLanguageChanged(this.language);

  final String language;
}

/// Reloads page one and also serves as a retry after an initial failure.
final class CatalogRefreshRequested extends CatalogEvent {
  const CatalogRefreshRequested();
}

final class CatalogNextPageRequested extends CatalogEvent {
  const CatalogNextPageRequested();
}

/// Carries the request generation captured before debouncing.
final class _SearchRequested extends CatalogEvent {
  const _SearchRequested(this.generation);

  final int generation;
}
