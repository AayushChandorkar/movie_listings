import '../entities/movie_entity.dart';
import '../repositories/movie_repository.dart';

class GetMoviesUseCase {
  final MovieRepository repository;
  GetMoviesUseCase(this.repository);

  Future<List<MovieEntity>> call(int page) => repository.getMovies(page);
}
