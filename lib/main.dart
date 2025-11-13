import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sa7/firebase_options.dart';
import 'package:sa7/screens/first_login_screen.dart';
import 'package:sa7/screens/game_screen.dart';
import 'package:sa7/screens/home_screen.dart';
import 'package:sa7/screens/pre_game_screen.dart';
import 'package:sa7/services/user_service.dart';
import 'package:sa7/services/game_service.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize UserService singleton
  await UserService.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext _) {
    return MaterialApp(
      title: 'Codenames',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00897B),
          primary: const Color(0xFF00897B),
          secondary: const Color(0xFF26A69A),
          surface: const Color(0xFFE0F2F1),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: UserService.instance.isUserInitialized
          ? const HomeScreen()
          : FirstLoginScreen(
              onLoginComplete: (context) {
                // Navigate to HomeScreen after first login
                Navigator.of(context).pushReplacementNamed('/home');
              },
            ),
      routes: {
        '/home': (context) => const HomeScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/pre-game') {
          final gameCode = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => PreGameScreen(gameCode: gameCode),
          );
        }
        if (settings.name == '/game') {
          final gameCode = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => GameScreen(gameCode: gameCode),
          );
        }
        return null;
      },
    );
  }
}