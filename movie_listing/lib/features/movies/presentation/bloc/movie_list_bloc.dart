import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/usecases/get_movies_usecase.dart';
import 'movie_list_event.dart';
import 'movie_list_state.dart';

class MovieListBloc extends Bloc<MovieListEvent, MovieListState> {
  final GetMoviesUseCase getMovies;
  final List<MovieEntity> _movies = [];

  MovieListBloc(this.getMovies) : super(MovieListInitial()) {
    on<FetchMovies>(_onFetch);
  }

  Future<void> _onFetch(FetchMovies event, Emitter<MovieListState> emit) async {
    if (event.page == 1) {
      _movies.clear();
      emit(MovieListLoading());
    }
    try {
      final result = await getMovies(event.page);
      _movies.addAll(result);
      emit(MovieListLoaded(movies: List.from(_movies), hasMore: result.isNotEmpty));
    } catch (e) {
      emit(MovieListError(e.toString()));
    }
  }
}
