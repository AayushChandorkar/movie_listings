import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import '../../features/movies/data/datasources/movie_local_datasource.dart';
import '../../features/movies/data/datasources/movie_remote_datasource.dart';
import '../../features/movies/data/repositories/movie_repository_impl.dart';
import '../../features/movies/domain/repositories/movie_repository.dart';
import '../../features/movies/domain/usecases/get_movies_usecase.dart';
import '../../features/movies/presentation/bloc/movie_list_bloc.dart';
import '../constants/app_constants.dart';

final sl = GetIt.instance;

Future<void> init(Box box) async {
  sl.registerFactory(() => MovieListBloc(sl()));
  sl.registerLazySingleton(() => GetMoviesUseCase(sl()));
  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(remote: sl(), local: sl()),
  );
  sl.registerLazySingleton<MovieRemoteDatasource>(
    () => MovieRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<MovieLocalDatasource>(
    () => MovieLocalDatasourceImpl(box),
  );
  sl.registerLazySingleton(
    () => Dio(BaseOptions(baseUrl: AppConstants.baseUrl)),
  );
}
