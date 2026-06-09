import 'package:equatable/equatable.dart';

class CastEntity extends Equatable {
  final String originalName;
  final String character;
  final String profilePath;

  const CastEntity({required this.originalName, required this.character, required this.profilePath});

  @override
  List<Object?> get props => [originalName, character, profilePath];
}
