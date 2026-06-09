import '../../domain/entities/cast_entity.dart';

class CastModel extends CastEntity {
  const CastModel({required super.originalName, required super.character, required super.profilePath});

  factory CastModel.fromJson(Map<String, dynamic> json) => CastModel(
        originalName: json['original_name'] ?? '',
        character: json['character'] ?? '',
        profilePath: json['profile_path'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'original_name': originalName,
        'character': character,
        'profile_path': profilePath,
      };
}
