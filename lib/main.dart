import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'widgets/firebase_options.dart';
import 'widgets/auth.dart';
import 'screens/HomePage.dart';
import 'screens/authPage.dart';
import 'app_theme.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlayZone',
      debugShowCheckedModeBanner: false,
     
      theme: AppTheme.gamingTheme,
     
      home: StreamBuilder(
        stream: Auth().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return const HomePage();
          } else {
            return const AuthPage();
          }
        },
      ),
    );
  }
}
