import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/auth_wrapper.dart';
import 'services/seed_data.dart';

// Conditional import: use firebase_options.dart if it exists, otherwise use stub
// To use this, you need to create firebase_options.dart by running:
// dart pub global run flutterfire_cli:flutterfire configure
import 'firebase_options_stub.dart' 
    if (dart.library.io) 'firebase_options.dart' 
    if (dart.library.html) 'firebase_options.dart'
    as firebase_options;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: firebase_options.DefaultFirebaseOptions.currentPlatform,
    );
    print('✓ Firebase initialized successfully!');
  } catch (e) {
    print('');
    print('═══════════════════════════════════════════════════════════');
    print('⚠️  Firebase Configuration Required');
    print('═══════════════════════════════════════════════════════════');
    print('');
    print('Error: $e');
    print('');
    print('To set up Firebase, choose one of these options:');
    print('');
    print('Option 1 (Recommended): Run the setup script');
    print('  Windows PowerShell: .\setup_firebase.ps1');
    print('  Linux/Mac: ./setup_firebase.sh');
    print('');
    print('Option 2: Manual setup');
    print('  1. Run: firebase login');
    print('  2. Run: dart pub global run flutterfire_cli:flutterfire configure');
    print('  3. Follow the prompts to select/create a Firebase project');
    print('');
    print('Option 3: Manual configuration');
    print('  See FIREBASE_SETUP.md for detailed manual setup instructions');
    print('');
    print('═══════════════════════════════════════════════════════════');
    print('');
    // Continue anyway - the app will show errors when trying to use Firebase
  }
  
  // Seed data on app startup
  await SeedDataService.seedData();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grace Tailor Studio',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}
