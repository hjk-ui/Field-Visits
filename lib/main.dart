import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'application/visits_controller.dart';
import 'data/visit_repository.dart';
import 'domain/visit.dart';
import 'presentation/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(VisitAdapter());
  final box = await Hive.openBox<Visit>('visits');
  runApp(
    ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(VisitRepository(box))],
      child: const FieldVisitApp(),
    ),
  );
}

class FieldVisitApp extends StatelessWidget {
  const FieldVisitApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xff176b5b);
    return MaterialApp(
      title: 'Field Visits',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xfff5f7f6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xfff5f7f6),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xffd6e0dc)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xffd6e0dc)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: seed, width: 1.6),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
