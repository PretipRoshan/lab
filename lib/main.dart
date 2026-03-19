import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // You MUST have this file generated from flutterfire!
import 'Screen/home_screen.dart'; // Adjust this import to match your app
import 'package:provider/provider.dart';
import 'models/event_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // This initializes Firebase using your generated options file
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase Init Error: $e');
  }

  runApp(
    // Wrap MyApp with the Provider
    ChangeNotifierProvider(
      create: (context) => EventProvider(),
      child: const Lab(),
    ),
  );
}
class Lab extends StatelessWidget {
  const Lab({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
    );
  }
}