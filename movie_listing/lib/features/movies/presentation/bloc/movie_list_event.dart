import 'package:equatable/equatable.dart';

abstract class MovieListEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchMovies extends MovieListEvent {
  final int page;
  FetchMovies(this.page);
  @override
  List<Object?> get props => [page];
}
