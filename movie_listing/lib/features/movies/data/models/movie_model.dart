import '../../domain/entities/movie_entity.dart';
import 'cast_model.dart';

class MovieModel extends MovieEntity {
  const MovieModel({
    required super.id,
    required super.originalTitle,
    required super.overview,
    required super.releaseDate,
    required super.posterPath,
    required super.casts,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) => MovieModel(
        id: json['id'] ?? '',
        originalTitle: json['original_title'] ?? '',
        overview: json['overview'] ?? '',
        releaseDate: json['release_date'] ?? '',
        posterPath: json['poster_path'] ?? '',
        casts: (json['casts'] as List<dynamic>?)
                ?.map((e) => CastModel.fromJson(e))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'original_title': originalTitle,
        'overview': overview,
        'release_date': releaseDate,
        'poster_path': posterPath,
        'casts': casts.map((e) => (e as CastModel).toJson()).toList(),
      };
}
