
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SQLite Web initialization for Chrome
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const NumberGuessingApp());
}

class NumberGuessingApp extends StatelessWidget {
  const NumberGuessingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Number Guessing Game',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFF100044),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7025F5),
          brightness: Brightness.dark,
        ),
      ),
      home: const MainScreen(),
    );
  }
}
