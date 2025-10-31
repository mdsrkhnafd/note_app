import 'package:flutter/material.dart';
import 'package:note_app/screens/auth_screen.dart';
import 'package:note_app/services/auth.dart';
import 'package:note_app/services/notes.dart';
import 'package:note_app/utils/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: "https://bdzimzphdqnxmkawjtrx.supabase.co",
    anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJkemltenBoZHFueG1rYXdqdHJ4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAzMDQ1MTYsImV4cCI6MjA3NTg4MDUxNn0.UcoybrnUajhaADM0AfQooiqhU1so6nlZmy5IyVdY5Hc",
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Note App',
      theme: ThemeData(
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.dark(primary: primary),
        useMaterial3: true,
      ),
      home: Supabase.instance.client.auth.currentUser != null ? HomeScreen() : AuthScreen()
    );
  }
}
