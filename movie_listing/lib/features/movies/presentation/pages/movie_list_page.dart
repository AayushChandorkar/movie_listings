import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/movie_entity.dart';
import '../bloc/movie_list_bloc.dart';
import '../bloc/movie_list_event.dart';
import '../bloc/movie_list_state.dart';
import 'movie_detail_page.dart';

const _bg = Color(0xFF200E0C);
const _surface = Color(0xFF2E1A18);
const _surfaceHigh = Color(0xFF3A2522);
const _primary = Color(0xFFE50914);
const _gold = Color(0xFFFFDB3C);
const _onSurface = Color(0xFFFFDAD5);
const _onSurfaceVar = Color(0xFFE9BCB6);
const _outline = Color(0xFFAF8782);

class MovieListPage extends StatefulWidget {
  const MovieListPage({super.key});

  @override
  State<MovieListPage> createState() => _MovieListPageState();
}

class _MovieListPageState extends State<MovieListPage> {
  final _scrollController = ScrollController();
  int _page = 1;
  bool _isFetching = false;
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<MovieListBloc>().add(FetchMovies(_page));
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final state = context.read<MovieListBloc>().state;
      if (state is MovieListLoaded && state.hasMore && !_isFetching) {
        _isFetching = true;
        _page++;
        context.read<MovieListBloc>().add(FetchMovies(_page));
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _goToDetail(BuildContext context, MovieEntity movie) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailPage(movie: movie)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: BlocConsumer<MovieListBloc, MovieListState>(
        listener: (_, state) {
          if (state is MovieListLoaded || state is MovieListError) _isFetching = false;
        },
        builder: (context, state) {
          if (state is MovieListLoading) {
            return const Center(child: CircularProgressIndicator(color: _primary));
          }
          if (state is MovieListError) {
            return Center(child: Text(state.message, style: const TextStyle(color: _onSurface)));
          }
          if (state is MovieListLoaded) {
            return _buildContent(context, state);
          }
          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MovieListLoaded state) {
    final movies = state.movies;
    final hero = movies.isNotEmpty ? movies.first : null;
    final trending = movies.length > 1 ? movies.sublist(1, movies.length.clamp(0, 7)) : <MovieEntity>[];
    final comingSoon = movies.length > 7 ? movies.sublist(7, movies.length.clamp(0, 11)) : <MovieEntity>[];

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        // App Bar
        SliverAppBar(
          backgroundColor: _surface,
          pinned: true,
          title: Text('CINESCOPE', style: GoogleFonts.bebasNeue(color: _onSurface, fontSize: 26, letterSpacing: 2)),
          actions: [
            IconButton(icon: const Icon(Icons.search, color: _onSurface), onPressed: () {}),
            const SizedBox(width: 4),
          ],
        ),

        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner
              if (hero != null) _HeroBanner(movie: hero, onTap: () => _goToDetail(context, hero)),

              const SizedBox(height: 24),

              // Trending Now
              if (trending.isNotEmpty) ...[
                _SectionHeader(title: 'TRENDING NOW', onSeeAll: () {}),
                const SizedBox(height: 12),
                SizedBox(
                  height: 210,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: trending.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _PosterCard(
                      movie: trending[i],
                      onTap: () => _goToDetail(context, trending[i]),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Coming Soon
              if (comingSoon.isNotEmpty) ...[
                _SectionHeader(title: 'COMING SOON', onSeeAll: () {}),
                const SizedBox(height: 12),
                SizedBox(
                  height: 130,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: comingSoon.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _ComingSoonCard(
                      movie: comingSoon[i],
                      onTap: () => _goToDetail(context, comingSoon[i]),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // All Movies Grid
              _SectionHeader(title: 'ALL MOVIES', onSeeAll: null),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: movies.length + (state.hasMore ? 1 : 0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, i) {
                    if (i == movies.length) {
                      return const Center(child: CircularProgressIndicator(color: _primary));
                    }
                    return _PosterCard(movie: movies[i], onTap: () => _goToDetail(context, movies[i]));
                  },
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final MovieEntity movie;
  final VoidCallback onTap;
  const _HeroBanner({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 260,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Poster
            movie.posterPath.isNotEmpty
                ? Image.network(movie.posterPath, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: _surfaceHigh))
                : Container(color: _surfaceHigh),

            // Gradient overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [_bg, Colors.transparent],
                  stops: [0.0, 0.6],
                ),
              ),
            ),

            // Content
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(4)),
                    child: Text('NOW PLAYING',
                        style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.originalTitle.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 32, letterSpacing: 1.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movie.releaseDate,
                    style: GoogleFonts.inter(color: _onSurfaceVar, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _PlayButton(),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _onSurface),
                          foregroundColor: _onSurface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        onPressed: onTap,
                        child: Text('More Info', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      onPressed: () {},
      icon: const Icon(Icons.play_arrow, size: 18),
      label: Text('Play', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14)),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.bebasNeue(color: _onSurface, fontSize: 22, letterSpacing: 1.2)),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text('See all', style: GoogleFonts.inter(color: _primary, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

class _PosterCard extends StatelessWidget {
  final MovieEntity movie;
  final VoidCallback onTap;
  const _PosterCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.expand(
                child: movie.posterPath.isNotEmpty
                    ? Image.network(movie.posterPath, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: _surfaceHigh, child: const Icon(Icons.movie, color: _outline)))
                    : Container(color: _surfaceHigh, child: const Icon(Icons.movie, color: _outline)),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            movie.originalTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(color: _onSurface, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          Text(
            movie.releaseDate,
            maxLines: 1,
            style: GoogleFonts.inter(color: _outline, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _ComingSoonCard extends StatelessWidget {
  final MovieEntity movie;
  final VoidCallback onTap;
  const _ComingSoonCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        decoration: BoxDecoration(color: _surfaceHigh, borderRadius: BorderRadius.circular(8)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (movie.posterPath.isNotEmpty)
              Positioned.fill(
                child: Image.network(movie.posterPath, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: _surfaceHigh)),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.85), Colors.transparent],
                ),
              ),
            ),
            Positioned(
              left: 10,
              bottom: 10,
              right: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(4)),
                    child: Text('COMING SOON',
                        style: GoogleFonts.inter(color: Color(0xFF221B00), fontSize: 9, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movie.originalTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      backgroundColor: _surface,
      selectedItemColor: _primary,
      unselectedItemColor: _outline,
      selectedLabelStyle: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.inter(fontSize: 10),
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Search'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border_rounded), label: 'Library'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
      ],
    );
  }
}
