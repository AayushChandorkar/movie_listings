import 'package:dio/dio.dart';
import '../models/movie_model.dart';

abstract class MovieRemoteDatasource {
  Future<List<MovieModel>> getMovies(int page);
}

class MovieRemoteDatasourceImpl implements MovieRemoteDatasource {
  final Dio dio;
  MovieRemoteDatasourceImpl(this.dio);

  @override
  Future<List<MovieModel>> getMovies(int page) async {
    final res = await dio.get('/movies/paginated', queryParameters: {'page': page});
    final data = res.data['data'] as List<dynamic>;
    return data.map((e) => MovieModel.fromJson(e)).toList();
  }
}
