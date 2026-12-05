import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../localization.dart';

import '../../domain/entities/movie_details.dart';
import '../bloc/movie_details/movie_details_bloc.dart';
import '../widgets/movie_artwork.dart';
import '../widgets/favorite_button.dart';
import '../widgets/status_panel.dart';

class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({
    required this.movieId,
    required this.language,
    required this.title,
    super.key,
  });

  final int movieId;
  final String language;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: BlocBuilder<MovieDetailsBloc, MovieDetailsState>(
        builder: (context, state) => Text(
          state.details?.movie.title ?? title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      actions: [
        BlocBuilder<MovieDetailsBloc, MovieDetailsState>(
          builder: (context, state) =>
              state.status == MovieDetailsStatus.success
              ? FavoriteButton(movie: state.details!.movie)
              : const SizedBox.shrink(),
        ),
      ],
    ),
    body: SafeArea(
      child: BlocBuilder<MovieDetailsBloc, MovieDetailsState>(
        builder: (context, state) => switch (state.status) {
          MovieDetailsStatus.initial || MovieDetailsStatus.loading =>
            const Center(child: CircularProgressIndicator()),
          MovieDetailsStatus.failure => Center(
            child: StatusPanel(
              icon: Icons.error_outline,
              message: movieFailureMessage(context, state.failure),
              onRetry: () => context.read<MovieDetailsBloc>().add(
                MovieDetailsRequested(movieId: movieId, language: language),
              ),
            ),
          ),
          MovieDetailsStatus.success => _DetailsContent(
            details: state.details!,
          ),
        },
      ),
    ),
  );
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({required this.details});

  final MovieDetails details;

  @override
  Widget build(BuildContext context) {
    final movie = details.movie;
    final theme = Theme.of(context);
    final year = movie.releaseDate?.year;
    final runtime = details.runtimeMinutes;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: MovieArtwork(
              path: movie.backdropPath ?? movie.posterPath,
              isBackdrop: movie.backdropPath != null,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(movie.title, style: theme.textTheme.headlineSmall),
        if (movie.originalTitle != movie.title) ...[
          const SizedBox(height: 6),
          Text(movie.originalTitle, style: theme.textTheme.titleMedium),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (year != null) Chip(label: Text('$year')),
            if (runtime != null && runtime > 0)
              Chip(label: Text(context.l10n.runtimeMinutes(runtime))),
            Chip(
              label: Text(
                movie.voteCount == 0
                    ? context.l10n.unrated
                    : '★ ${movie.voteAverage.toStringAsFixed(1)} / 10',
              ),
            ),
            if (movie.voteCount > 0)
              Chip(label: Text(context.l10n.voteCount(movie.voteCount))),
          ],
        ),
        if (details.genres.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final genre in details.genres) Chip(label: Text(genre.name)),
            ],
          ),
        ],
        const SizedBox(height: 24),
        Text(context.l10n.overview, style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Text(
          movie.overview.trim().isEmpty
              ? context.l10n.noOverview
              : movie.overview,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}
