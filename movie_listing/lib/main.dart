import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection.dart' as di;
import 'features/movies/presentation/bloc/movie_list_bloc.dart';
import 'features/movies/presentation/pages/movie_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await Hive.initFlutter();
  final box = await Hive.openBox(AppConstants.moviesBox);
  await di.init(box);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineScope',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: BlocProvider(
        create: (_) => di.sl<MovieListBloc>(),
        child: const MovieListPage(),
      ),
    );
  }

  ThemeData _buildTheme() {
    const bg = Color(0xFF200E0C);
    const surface = Color(0xFF2E1A18);
    const primary = Color(0xFFE50914);
    const onSurface = Color(0xFFFFDAD5);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        background: bg,
        surface: surface,
        primary: primary,
        onPrimary: Colors.white,
        onSurface: onSurface,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.bebasNeue(color: onSurface, fontSize: 48, letterSpacing: 1.0),
        headlineLarge: GoogleFonts.bebasNeue(color: onSurface, fontSize: 32, letterSpacing: 1.0),
        headlineMedium: GoogleFonts.bebasNeue(color: onSurface, fontSize: 28, letterSpacing: 1.0),
        titleMedium: GoogleFonts.inter(color: onSurface, fontSize: 18, fontWeight: FontWeight.w600),
        bodyMedium: GoogleFonts.inter(color: onSurface, fontSize: 16),
        bodySmall: GoogleFonts.inter(color: const Color(0xFFE9BCB6), fontSize: 14),
        labelSmall: GoogleFonts.inter(color: const Color(0xFFAF8782), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.8),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        titleTextStyle: GoogleFonts.bebasNeue(color: onSurface, fontSize: 28, letterSpacing: 1.5),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: Color(0xFFAF8782),
      ),
    );
  }
}
