import 'package:equatable/equatable.dart';
import '../../domain/entities/movie_entity.dart';

abstract class MovieListState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MovieListInitial extends MovieListState {}

class MovieListLoading extends MovieListState {}

class MovieListLoaded extends MovieListState {
  final List<MovieEntity> movies;
  final bool hasMore;
  MovieListLoaded({required this.movies, this.hasMore = true});
  @override
  List<Object?> get props => [movies, hasMore];
}

class MovieListError extends MovieListState {
  final String message;
  MovieListError(this.message);
  @override
  List<Object?> get props => [message];
}
