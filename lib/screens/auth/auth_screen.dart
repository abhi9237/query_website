import 'package:flutter/material.dart';
import 'package:query/widgets/auth/login_form.dart';
import 'package:query/widgets/auth/signup_form.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF090D17), Color(0xFF0E1424), Color(0xFF121B2F)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: isLogin
                      ? LoginForm(
                          onSwitch: () => setState(() => isLogin = false),
                        )
                      : SignUpForm(
                          onSwitch: () => setState(() => isLogin = true),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
