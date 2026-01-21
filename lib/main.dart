import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/home.dart';
import 'pages/profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ThemeData customDarkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF121212),
  primaryColor: const Color(0xFF1DB954),
  cardColor: const Color(0xFF1E1E1E),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1F1F1F),
    foregroundColor: Colors.white,
  ),
  iconTheme: const IconThemeData(color: Colors.white70),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white70),
    bodyMedium: TextStyle(color: Colors.white60),
    titleLarge: TextStyle(color: Colors.white),
  ),
  dividerColor: Colors.grey,
  colorScheme: const ColorScheme.dark(
    primary: Color(0xFF1DB954),
    secondary: Colors.tealAccent,
    surface: Color(0xFF1E1E1E),
    // ignore: deprecated_member_use
    background: Color(0xFF121212),
  ),
);

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: currentMode,
          navigatorObservers: [routeObserver], 
          home: const HomePage()
        );
      },
    );
  }
}

Future<Widget> getStartPage() async {
  final auth = FirebaseAuth.instance;
  final user = auth.currentUser;

  if (user != null) {
    final snapshot = await FirebaseFirestore.instance
        .collection('volunteer')
        .where('email', isEqualTo: user.email)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final volunteerData = snapshot.docs.first.data();
      return ProfileOptions(volunteer: volunteerData);
    }
  }

  return const HomePage();
}
