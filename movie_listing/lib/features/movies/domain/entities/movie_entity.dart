import 'package:equatable/equatable.dart';
import 'cast_entity.dart';

class MovieEntity extends Equatable {
  final String id;
  final String originalTitle;
  final String overview;
  final String releaseDate;
  final String posterPath;
  final List<CastEntity> casts;

  const MovieEntity({
    required this.id,
    required this.originalTitle,
    required this.overview,
    required this.releaseDate,
    required this.posterPath,
    required this.casts,
  });

  @override
  List<Object?> get props => [id];
}
