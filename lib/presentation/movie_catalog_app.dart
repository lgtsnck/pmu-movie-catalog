import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/repositories/movie_repository.dart';
import 'bloc/catalog/catalog_bloc.dart';
import 'screens/catalog_screen.dart';
import 'theme/app_theme.dart';

/// Application composition root. Owns the root BLoC and client lifecycle.
class MovieCatalogApp extends StatefulWidget {
  const MovieCatalogApp({
    required this.repository,
    this.isMock = false,
    this.onDispose,
    super.key,
  });

  final MovieRepository repository;
  final bool isMock;
  final VoidCallback? onDispose;

  @override
  State<MovieCatalogApp> createState() => _MovieCatalogAppState();
}

class _MovieCatalogAppState extends State<MovieCatalogApp> {
  @override
  void dispose() {
    widget.onDispose?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepositoryProvider<MovieRepository>.value(
        value: widget.repository,
        child: BlocProvider(
          create: (_) =>
              CatalogBloc(repository: widget.repository)
                ..add(const CatalogStarted()),
          child: MaterialApp(
            title: 'Movie Catalog',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.dark(),
            home: CatalogScreen(isMock: widget.isMock),
          ),
        ),
      );
}
