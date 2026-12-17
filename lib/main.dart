import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'services/tmdb_service.dart';

const _background = Color(0xFF080D0A);
const _surface = Color(0xFF171D18);
const _muted = Color(0xFFA3AAA4);
const _accent = Color(0xFF62A879);
const _metallic = Color(0xFFB9C09B);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(
    NontoninApp(
      service: TmdbService(dotenv.env['TMDB_READ_ACCESS_TOKEN'] ?? ''),
    ),
  );
}

class NontoninApp extends StatelessWidget {
  const NontoninApp({super.key, required this.service});

  final TmdbService service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nontonin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _accent,
          brightness: Brightness.dark,
          surface: _surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _surface,
          indicatorColor: _accent.withValues(alpha: 0.18),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: NontoninHomePage(service: service),
    );
  }
}

class NontoninHomePage extends StatefulWidget {
  const NontoninHomePage({super.key, required this.service});

  final TmdbService service;

  @override
  State<NontoninHomePage> createState() => _NontoninHomePageState();
}

class _NontoninHomePageState extends State<NontoninHomePage> {
  int _selectedTab = 0;
  String _searchQuery = '';
  Future<List<MovieSummary>>? _searchFuture;
  late Map<MovieCategory, Future<List<MovieSummary>>> _movieFutures;
  final Set<int> _savedIds = {};
  final Map<int, MovieSummary> _moviesById = {};

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  void _loadMovies() {
    _movieFutures = {
      for (final category in MovieCategory.values)
        category: widget.service.fetchMovies(category),
    };
  }

  void _retryMovies() {
    setState(_loadMovies);
  }

  void _search(String query) {
    final trimmedQuery = query.trim();
    setState(() {
      _searchQuery = trimmedQuery;
      _searchFuture = trimmedQuery.isEmpty
          ? null
          : widget.service.searchMovies(trimmedQuery);
    });
  }

  void _toggleSaved(MovieSummary movie) {
    setState(() {
      if (!_savedIds.add(movie.id)) {
        _savedIds.remove(movie.id);
      }
      _moviesById[movie.id] = movie;
    });
  }

  void _showMovieDetails(MovieSummary movie) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MovieBackdrop(movie: movie, height: 245),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: _metallic),
                        const SizedBox(width: 5),
                        Text(
                          movie.voteAverage.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (movie.releaseDate != null) ...[
                          const SizedBox(width: 14),
                          Text(
                            '${movie.releaseDate!.year}',
                            style: const TextStyle(color: _muted),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      movie.overview.isEmpty
                          ? 'Sinopsis belum tersedia.'
                          : movie.overview,
                      style: const TextStyle(
                        color: _muted,
                        height: 1.55,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          _toggleSaved(movie);
                          Navigator.pop(context);
                        },
                        icon: Icon(
                          _savedIds.contains(movie.id)
                              ? Icons.bookmark_remove
                              : Icons.bookmark_add_outlined,
                        ),
                        label: Text(
                          _savedIds.contains(movie.id)
                              ? 'Hapus dari watchlist'
                              : 'Simpan ke watchlist',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildHome(), _buildSearchPage(), _buildWatchlistPage()];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _selectedTab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Cari',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Watchlist',
          ),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return CustomScrollView(
      key: const PageStorageKey('home'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.play_arrow_rounded, size: 29),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NONTONIN',
                        style: TextStyle(
                          letterSpacing: 2,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Temukan cerita favoritmu',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Cari film',
                  onPressed: () => setState(() => _selectedTab = 1),
                  icon: const Icon(Icons.search_rounded),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildFeaturedMovie()),
        for (final category in MovieCategory.values)
          SliverToBoxAdapter(child: _buildMovieSection(category)),
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
      ],
    );
  }

  Widget _buildFeaturedMovie() {
    return FutureBuilder<List<MovieSummary>>(
      future: _movieFutures[MovieCategory.popular],
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _featuredError(snapshot.error);
        }
        if (!snapshot.hasData) {
          return Container(
            height: 390,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final movie = snapshot.data!.first;
        _moviesById[movie.id] = movie;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: 390,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _NetworkMovieImage(
                    path: movie.backdropPath ?? movie.posterPath,
                    size: 'w780',
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x22000000),
                          Color(0x44000000),
                          Color(0xF2080D0A),
                        ],
                        stops: [0, 0.4, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'PILIHAN HARI INI',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 9,
                    right: 9,
                    child: _SaveButton(
                      saved: _savedIds.contains(movie.id),
                      onPressed: () => _toggleSaved(movie),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: _metallic,
                              size: 19,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              movie.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (movie.releaseDate != null) ...[
                              const SizedBox(width: 12),
                              Text(
                                '${movie.releaseDate!.year}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 9),
                        Text(
                          movie.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          movie.overview.isEmpty
                              ? 'Buka untuk melihat informasi film.'
                              : movie.overview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            height: 1.35,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () => _showMovieDetails(movie),
                          icon: const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                          ),
                          label: const Text('Lihat detail'),
                          style: FilledButton.styleFrom(
                            backgroundColor: _metallic,
                            foregroundColor: _background,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 17,
                              vertical: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _featuredError(Object? error) {
    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, color: _muted, size: 32),
            const SizedBox(height: 10),
            const Text('Film belum bisa dimuat'),
            TextButton(onPressed: _retryMovies, child: const Text('Coba lagi')),
            if (error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '$error',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieSection(MovieCategory category) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category.label,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: _muted),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 246,
            child: FutureBuilder<List<MovieSummary>>(
              future: _movieFutures[category],
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: TextButton.icon(
                      onPressed: _retryMovies,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Gagal memuat. Coba lagi'),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final movies = snapshot.data!;
                if (movies.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada film untuk ditampilkan.',
                      style: TextStyle(color: _muted),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: movies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 13),
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    _moviesById[movie.id] = movie;
                    return _MoviePosterCard(
                      movie: movie,
                      saved: _savedIds.contains(movie.id),
                      onTap: () => _showMovieDetails(movie),
                      onSave: () => _toggleSaved(movie),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchPage() {
    return CustomScrollView(
      key: const PageStorageKey('search'),
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 18),
            child: Text(
              'Cari film',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Judul film yang kamu cari...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: _surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        if (_searchFuture == null)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'Cari film favoritmu di sini',
                style: TextStyle(color: _muted),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: FutureBuilder<List<MovieSummary>>(
              future: _searchFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                    child: Text(
                      'Pencarian gagal: ${snapshot.error}',
                      style: const TextStyle(color: _muted),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final movies = snapshot.data!;
                if (movies.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Text('Tidak ada hasil untuk "$_searchQuery".'),
                  );
                }
                return SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final movie = movies[index];
                    _moviesById[movie.id] = movie;
                    return _MoviePosterCard(
                      movie: movie,
                      saved: _savedIds.contains(movie.id),
                      onTap: () => _showMovieDetails(movie),
                      onSave: () => _toggleSaved(movie),
                    );
                  }, childCount: movies.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.57,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 16,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildWatchlistPage() {
    final savedMovies = _savedIds
        .map((id) => _moviesById[id])
        .whereType<MovieSummary>()
        .toList();

    return CustomScrollView(
      key: const PageStorageKey('watchlist'),
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Text(
              'Watchlist',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        if (savedMovies.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bookmark_border_rounded, size: 54, color: _muted),
                SizedBox(height: 12),
                Text(
                  'Watchlist kamu masih kosong',
                  style: TextStyle(color: _muted),
                ),
                SizedBox(height: 5),
                Text(
                  'Simpan film yang ingin kamu tonton nanti.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                final movie = savedMovies[index];
                return _MoviePosterCard(
                  movie: movie,
                  saved: true,
                  onTap: () => _showMovieDetails(movie),
                  onSave: () => _toggleSaved(movie),
                );
              }, childCount: savedMovies.length),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.57,
                crossAxisSpacing: 14,
                mainAxisSpacing: 16,
              ),
            ),
          ),
      ],
    );
  }
}

class _MoviePosterCard extends StatelessWidget {
  const _MoviePosterCard({
    required this.movie,
    required this.saved,
    required this.onTap,
    required this.onSave,
  });

  final MovieSummary movie;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 145,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: _NetworkMovieImage(
                      path: movie.posterPath,
                      size: 'w342',
                    ),
                  ),
                  Positioned(
                    top: 7,
                    right: 7,
                    child: _SaveButton(saved: saved, onPressed: onSave),
                  ),
                  Positioned(
                    left: 7,
                    bottom: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: _metallic,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            movie.voteAverage.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 3),
            Text(
              movie.releaseDate == null
                  ? 'Tanggal belum tersedia'
                  : '${movie.releaseDate!.year}',
              style: const TextStyle(color: _muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _MovieBackdrop extends StatelessWidget {
  const _MovieBackdrop({required this.movie, required this.height});

  final MovieSummary movie;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _NetworkMovieImage(
            path: movie.backdropPath ?? movie.posterPath,
            size: 'w780',
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, _surface],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NetworkMovieImage extends StatelessWidget {
  const _NetworkMovieImage({required this.path, required this.size});

  final String? path;
  final String size;

  @override
  Widget build(BuildContext context) {
    if (path == null || path!.isEmpty) {
      return const ColoredBox(
        color: _surface,
        child: Center(
          child: Icon(Icons.movie_outlined, color: _muted, size: 42),
        ),
      );
    }

    return Image.network(
      'https://image.tmdb.org/t/p/$size$path',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const ColoredBox(
        color: _surface,
        child: Center(
          child: Icon(Icons.broken_image_outlined, color: _muted, size: 34),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.saved, required this.onPressed});

  final bool saved;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: saved ? 'Hapus dari watchlist' : 'Simpan ke watchlist',
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        icon: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: saved ? _accent : Colors.white,
          size: 20,
        ),
      ),
    );
  }
}
