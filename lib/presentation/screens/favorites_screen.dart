import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../bloc/catalog/catalog_bloc.dart';
import '../bloc/favorites/favorites_cubit.dart';
import '../bloc/movie_details/movie_details_bloc.dart';
import '../widgets/movie_card.dart';
import '../widgets/status_panel.dart';
import 'movie_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _openMovie(BuildContext context, Movie movie) {
    final repository = context.read<MovieRepository>();
    final language = context.read<CatalogBloc>().state.language;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => MovieDetailsBloc(repository: repository)
            ..add(MovieDetailsRequested(movieId: movie.id, language: language)),
          child: MovieDetailsScreen(
            movieId: movie.id,
            language: language,
            title: movie.title,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Избранное')),
    body: SafeArea(
      child: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) => switch (state.status) {
          FavoritesStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          FavoritesStatus.failure => Center(
            child: StatusPanel(
              icon: Icons.error_outline,
              message: 'Не удалось загрузить избранное.',
              onRetry: () => context.read<FavoritesCubit>().load(),
            ),
          ),
          FavoritesStatus.ready =>
            state.movies.isEmpty
                ? const Center(
                    child: StatusPanel(
                      icon: Icons.favorite_border,
                      message: 'В избранном пока нет фильмов.',
                    ),
                  )
                : ListView.builder(
                    key: const ValueKey('favorites-results'),
                    padding: const EdgeInsets.all(16),
                    itemCount: state.movies.length,
                    itemBuilder: (context, index) {
                      final movie = state.movies[index];
                      return MovieCard(
                        key: ValueKey(movie.id),
                        movie: movie,
                        onTap: () => _openMovie(context, movie),
                      );
                    },
                  ),
        },
      ),
    ),
  );
}
