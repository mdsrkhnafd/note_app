import 'package:flutter/material.dart';
import 'package:note_app/screens/home_screen.dart';
import 'package:note_app/utils/colors.dart';

import '../services/auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final emailCon = TextEditingController();
  final passwordCon = TextEditingController();
  bool login = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: background),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Center(
              child: Text(
                login ? 'Login' : 'Register',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: emailCon,
              keyboardType: TextInputType.emailAddress,
              cursorColor: textColor, // 👈 Changes cursor color
              style: TextStyle(color: textColor), // 👈 Also make input text visible if background is dark
              decoration: InputDecoration(
                hintText: 'Email',
                hintStyle: TextStyle(color: textColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordCon,
              keyboardType: TextInputType.text,
              cursorColor: textColor, // 👈 Changes cursor color
              style: TextStyle(color: textColor), // 👈 Also make input text visible if background is dark
              decoration: InputDecoration(
                hintText: 'Password',
                hintStyle: TextStyle(color: textColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  bool success = login
                      ? await AuthSupa().login(emailCon.text, passwordCon.text)
                      : await AuthSupa().signUp(emailCon.text, passwordCon.text);

                  if (success) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => HomeScreen()),
                          (route) => false,
                    );
                  }
                } catch (e) {
                  debugPrint(e.toString());
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: textColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(login ? 'Login' : 'Sign Up'),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                setState(() {
                  login = !login;
                });
              },
              child: Text(
                login ? 'Create Account' : 'Already have an account?',
                style: TextStyle(color: primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
