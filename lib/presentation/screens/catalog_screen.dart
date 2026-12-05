import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../localization.dart';

import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../bloc/catalog/catalog_bloc.dart';
import '../bloc/movie_details/movie_details_bloc.dart';
import '../widgets/movie_card.dart';
import '../widgets/status_panel.dart';
import 'movie_details_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({this.isMock = false, super.key});

  final bool isMock;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _queryController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients ||
        _scrollController.position.extentAfter > 400) {
      return;
    }
    final bloc = context.read<CatalogBloc>();
    final state = bloc.state;
    if (state.hasNextPage &&
        state.activity == CatalogActivity.idle &&
        state.failure == null) {
      bloc.add(const CatalogNextPageRequested());
    }
  }

  void _changeQuery(String value) {
    context.read<CatalogBloc>().add(CatalogQueryChanged(value));
  }

  Future<void> _refresh() async {
    final bloc = context.read<CatalogBloc>();
    if (bloc.state.status == CatalogStatus.loading) return;
    // Subscribe before dispatch so even an immediate mock response is observed.
    final completion = bloc.stream.firstWhere(
      (state) =>
          state.activity != CatalogActivity.refreshing &&
          state.status != CatalogStatus.loading,
      orElse: () => bloc.state,
    );
    if (bloc.state.activity != CatalogActivity.refreshing) {
      bloc.add(const CatalogRefreshRequested());
    }
    await completion;
  }

  void _openMovie(Movie movie, String language) {
    FocusScope.of(context).unfocus();
    final repository = context.read<MovieRepository>();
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
    appBar: AppBar(
      title: Text(widget.isMock ? 'Movie Catalog · Mock' : 'Movie Catalog'),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              key: const ValueKey('catalog-search'),
              controller: _queryController,
              onChanged: _changeQuery,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              decoration: InputDecoration(
                hintText: context.l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _queryController,
                  builder: (context, value, child) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: context.l10n.clearSearch,
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _queryController.clear();
                            _changeQuery('');
                          },
                        ),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocConsumer<CatalogBloc, CatalogState>(
              listenWhen: (previous, current) =>
                  previous.query != current.query ||
                  previous.language != current.language,
              listener: (_, _) {
                if (_scrollController.hasClients) _scrollController.jumpTo(0);
              },
              builder: (context, state) => switch (state.status) {
                CatalogStatus.initial ||
                CatalogStatus.debouncing ||
                CatalogStatus.loading => const Center(
                  child: CircularProgressIndicator(),
                ),
                CatalogStatus.failure => Center(
                  child: StatusPanel(
                    icon: Icons.error_outline,
                    message: movieFailureMessage(context, state.failure),
                    onRetry: () => context.read<CatalogBloc>().add(
                      const CatalogRefreshRequested(),
                    ),
                  ),
                ),
                CatalogStatus.empty ||
                CatalogStatus.success => _buildResults(context, state),
              },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildResults(BuildContext context, CatalogState state) {
    final bloc = context.read<CatalogBloc>();
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        key: const ValueKey('catalog-results'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: state.movies.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.query.isEmpty
                        ? context.l10n.popularMovies
                        : context.l10n.searchResults,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(context.l10n.loadedCount(state.movies.length)),
                  if (state.activity == CatalogActivity.refreshing)
                    const LinearProgressIndicator(),
                  if (state.failure != null) ...[
                    const SizedBox(height: 8),
                    Text(movieFailureMessage(context, state.failure)),
                    TextButton(
                      onPressed: () =>
                          bloc.add(const CatalogRefreshRequested()),
                      child: Text(context.l10n.refreshList),
                    ),
                  ],
                ],
              ),
            );
          }
          if (index <= state.movies.length) {
            final movie = state.movies[index - 1];
            return MovieCard(
              key: ValueKey(movie.id),
              movie: movie,
              onTap: () => _openMovie(movie, state.language),
            );
          }
          if (state.status == CatalogStatus.empty) {
            return StatusPanel(
              icon: Icons.search_off,
              message: context.l10n.noMovies,
            );
          }
          if (state.activity == CatalogActivity.loadingMore) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state.hasNextPage) {
            return Center(
              child: TextButton(
                onPressed: state.activity == CatalogActivity.idle
                    ? () => bloc.add(const CatalogNextPageRequested())
                    : null,
                child: Text(
                  state.failure == null
                      ? context.l10n.loadMore
                      : context.l10n.retryPage,
                ),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(child: Text(context.l10n.allMoviesLoaded)),
          );
        },
      ),
    );
  }
}
