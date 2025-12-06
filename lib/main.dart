import 'package:flutter/material.dart';
import 'package:battleships/views/loginview.dart';

void main() {
  runApp(const BattleshipsApp());
}

class BattleshipsApp extends StatelessWidget {
  const BattleshipsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Battleships',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color.fromARGB(255, 69, 138, 129),
        hintColor: const Color.fromARGB(255, 77, 186, 161),
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[850],
          foregroundColor: const Color.fromARGB(255, 87, 150, 136), 
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color.fromARGB(255, 91, 165, 149), 
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white, backgroundColor: const Color.fromARGB(255, 68, 93, 90),
          ),
        ),
      ),
      home: const logview(),
    );
  }
}
