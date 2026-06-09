import '../../domain/entities/movie_entity.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_local_datasource.dart';
import '../datasources/movie_remote_datasource.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDatasource remote;
  final MovieLocalDatasource local;

  MovieRepositoryImpl({required this.remote, required this.local});

  @override
  Future<List<MovieEntity>> getMovies(int page) async {
    try {
      final movies = await remote.getMovies(page);
      await local.cacheMovies(page, movies);
      return movies;
    } catch (_) {
      final cached = await local.getMovies(page);
      if (cached != null) return cached;
      rethrow;
    }
  }
}
