import 'dart:convert';
import 'package:hive/hive.dart';
import '../models/movie_model.dart';

abstract class MovieLocalDatasource {
  Future<List<MovieModel>?> getMovies(int page);
  Future<void> cacheMovies(int page, List<MovieModel> movies);
}

class MovieLocalDatasourceImpl implements MovieLocalDatasource {
  final Box box;
  MovieLocalDatasourceImpl(this.box);

  @override
  Future<List<MovieModel>?> getMovies(int page) async {
    final raw = box.get('movies_$page');
    if (raw == null) return null;
    final list = jsonDecode(raw as String) as List<dynamic>;
    return list.map((e) => MovieModel.fromJson(e)).toList();
  }

  @override
  Future<void> cacheMovies(int page, List<MovieModel> movies) async {
    await box.put('movies_$page', jsonEncode(movies.map((e) => e.toJson()).toList()));
  }
}
