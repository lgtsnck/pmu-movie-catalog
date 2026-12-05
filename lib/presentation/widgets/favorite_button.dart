import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../localization.dart';

import '../../domain/entities/movie.dart';
import '../bloc/favorites/favorites_cubit.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({required this.movie, super.key});

  final Movie movie;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<FavoritesCubit, FavoritesState>(
    builder: (context, state) {
      final selected = state.contains(movie.id);
      return IconButton(
        key: ValueKey('favorite-${movie.id}'),
        tooltip: selected
            ? context.l10n.removeFavorite
            : context.l10n.addFavorite,
        onPressed: state.status == FavoritesStatus.ready && !state.busy
            ? () async {
                // Capture the messenger before awaiting. A favorite card can
                // disappear from the widget tree as a result of this operation.
                final messenger = ScaffoldMessenger.of(context);
                final l10n = context.l10n;
                final result = await context.read<FavoritesCubit>().toggle(
                  movie,
                );
                if (!messenger.mounted || result == FavoriteChange.ignored) {
                  return;
                }
                final message = switch (result) {
                  FavoriteChange.added => l10n.favoriteAdded,
                  FavoriteChange.removed => l10n.favoriteRemoved,
                  FavoriteChange.failed => l10n.favoriteSaveError,
                  FavoriteChange.ignored => '',
                };
                messenger.hideCurrentSnackBar();
                messenger.showSnackBar(SnackBar(content: Text(message)));
              }
            : null,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            selected ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(selected),
            color: selected ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      );
    },
  );
}
