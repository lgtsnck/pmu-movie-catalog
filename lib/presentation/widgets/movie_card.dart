import 'package:material_ui/material_ui.dart';

import '../localization.dart';

import '../../domain/entities/movie.dart';
import 'movie_artwork.dart';
import 'favorite_button.dart';

class MovieCard extends StatelessWidget {
  const MovieCard({required this.movie, required this.onTap, super.key});

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final year = movie.releaseDate?.year;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 82,
                height: 123,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: MovieArtwork(path: movie.posterPath),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (movie.originalTitle != movie.title) ...[
                      const SizedBox(height: 4),
                      Text(
                        movie.originalTitle,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(year?.toString() ?? context.l10n.unknownYear),
                        Text(
                          movie.voteCount == 0
                              ? context.l10n.unrated
                              : '★ ${movie.voteAverage.toStringAsFixed(1)}',
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              FavoriteButton(movie: movie),
            ],
          ),
        ),
      ),
    );
  }
}
