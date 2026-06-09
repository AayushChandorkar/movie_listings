import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/movie_entity.dart';

const _bg = Color(0xFF200E0C);
const _surface = Color(0xFF2E1A18);
const _surfaceHigh = Color(0xFF3A2522);
const _primary = Color(0xFFE50914);
const _gold = Color(0xFFFFDB3C);
const _onSurface = Color(0xFFFFDAD5);
const _onSurfaceVar = Color(0xFFE9BCB6);
const _outline = Color(0xFFAF8782);

class MovieDetailPage extends StatelessWidget {
  final MovieEntity movie;
  const MovieDetailPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _HeroSliver(movie: movie),
          SliverToBoxAdapter(child: _DetailBody(movie: movie)),
        ],
      ),
      bottomNavigationBar: _BottomNav(),
    );
  }
}

class _HeroSliver extends StatelessWidget {
  final MovieEntity movie;
  const _HeroSliver({required this.movie});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: _surface,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.favorite_border_rounded, color: Colors.white, size: 22),
              onPressed: () {},
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            movie.posterPath.isNotEmpty
                ? Image.network(movie.posterPath, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: _surfaceHigh))
                : Container(color: _surfaceHigh),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [_bg, Colors.transparent],
                  stops: [0.0, 0.55],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final MovieEntity movie;
  const _DetailBody({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            movie.originalTitle.toUpperCase(),
            style: GoogleFonts.bebasNeue(color: _onSurface, fontSize: 34, letterSpacing: 1.5),
          ),
          const SizedBox(height: 6),

          // Rating + meta row
          Row(
            children: [
              const Icon(Icons.star_rounded, color: _gold, size: 18),
              const SizedBox(width: 4),
              Text('8.5', style: GoogleFonts.inter(color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Text('•  ${movie.releaseDate}',
                  style: GoogleFonts.inter(color: _onSurfaceVar, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),

          // Genre chips
          Wrap(
            spacing: 8,
            children: ['Action', 'Drama', 'Thriller']
                .map((g) => _Chip(label: g))
                .toList(),
          ),
          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {},
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: Text('WATCH NOW',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _outline),
                  foregroundColor: _onSurface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                ),
                onPressed: () {},
                icon: const Icon(Icons.add, size: 18),
                label: Text('Watchlist', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Synopsis
          _SectionTitle('SYNOPSIS'),
          const SizedBox(height: 8),
          Text(
            movie.overview.isNotEmpty ? movie.overview : 'No synopsis available.',
            style: GoogleFonts.inter(color: _onSurfaceVar, fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 28),

          // Cast
          if (movie.casts.isNotEmpty) ...[
            _SectionTitle('CAST'),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: movie.casts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (_, i) {
                  final cast = movie.casts[i];
                  return Column(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: _surfaceHigh,
                        backgroundImage: cast.profilePath.isNotEmpty
                            ? NetworkImage(cast.profilePath)
                            : null,
                        child: cast.profilePath.isEmpty
                            ? const Icon(Icons.person, color: _outline, size: 28)
                            : null,
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 68,
                        child: Text(
                          cast.originalName,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(color: _onSurfaceVar, fontSize: 10),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
          ],

          // More info row
          Row(
            children: [
              _InfoBadge(label: 'HD'),
              const SizedBox(width: 8),
              _InfoBadge(label: 'CC'),
              const SizedBox(width: 8),
              _InfoBadge(label: 'PG-13'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: GoogleFonts.bebasNeue(color: _onSurface, fontSize: 20, letterSpacing: 1.2));
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _surfaceHigh,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _outline.withOpacity(0.3)),
      ),
      child: Text(label.toUpperCase(),
          style: GoogleFonts.inter(color: _outline, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  const _InfoBadge({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: _outline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label,
          style: GoogleFonts.inter(color: _outline, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class _BottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: _surface,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavIcon(icon: Icons.home_rounded, label: 'Home', active: false),
          _NavIcon(icon: Icons.search_rounded, label: 'Search', active: false),
          _NavIcon(icon: Icons.favorite_border_rounded, label: 'Library', active: false),
          _NavIcon(icon: Icons.person_outline_rounded, label: 'Profile', active: false),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  const _NavIcon({required this.icon, required this.label, required this.active});
  @override
  Widget build(BuildContext context) {
    final color = active ? _primary : _outline;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.inter(color: color, fontSize: 10)),
      ],
    );
  }
}
