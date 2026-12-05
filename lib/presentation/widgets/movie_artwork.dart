import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Uses a fixed TMDB CDN host. No API credentials are sent to the image CDN.
class MovieArtwork extends StatelessWidget {
  const MovieArtwork({required this.path, this.isBackdrop = false, super.key});

  final String? path;
  final bool isBackdrop;

  @override
  Widget build(BuildContext context) {
    final imagePath = path;
    if (imagePath == null ||
        !RegExp(r'^/[a-zA-Z0-9_-]+\.(jpg|jpeg|png|webp)$')
            .hasMatch(imagePath)) {
      return const _ArtworkPlaceholder();
    }
    final size = isBackdrop ? 'w780' : 'w500';
    return CachedNetworkImage(
      imageUrl: 'https://image.tmdb.org/t/p/$size$imagePath',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) => const _ArtworkPlaceholder(),
      errorWidget: (_, _, _) => const _ArtworkPlaceholder(),
    );
  }
}

class _ArtworkPlaceholder extends StatelessWidget {
  const _ArtworkPlaceholder();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: const Center(child: Icon(Icons.movie_outlined, size: 32)),
  );
}
