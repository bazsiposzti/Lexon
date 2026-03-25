import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'screens/game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor:      Colors.transparent,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const LexonApp());
}

class LexonApp extends StatelessWidget {
  const LexonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:                  'LEXON',
      debugShowCheckedModeBanner: false,
      theme:                  AppTheme.dark,
      home:                   const GameScreen(),
    );
  }
}