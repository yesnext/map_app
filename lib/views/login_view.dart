import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/user_profile.dart';
import 'signup_view.dart';
import 'map_view.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userCtl = TextEditingController();
  final TextEditingController _passCtl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _userCtl.dispose();
    _passCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            children: [
              const SizedBox(height: 28),
              const Text('Welcome Back!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('Enter your login details', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 24),

              TextField(
                controller: _userCtl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person),
                  hintText: 'Enter username',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtl,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Enter Password',
                  filled: true,
                  prefixIcon: const Icon(Icons.lock),
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
                SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                    onPressed: _loading ? null : () async {
                      final email = _userCtl.text.trim();
                      final password = _passCtl.text;
                      final navigator = Navigator.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        final authService = context.read<AuthService>();
                        final userService = context.read<UserService>();
                      setState(() { _loading = true; _error = null; });
                      try {
                          final cred = await authService.signInWithEmail(email, password);
                          final uid = cred.user?.uid;
                          if (uid != null) {
                            final existing = await userService.getUserById(uid);
                            if (existing == null) {
                              final emailClean = email.toLowerCase();
                              final profile = UserProfile(uid: uid, email: emailClean, name: emailClean.split('@').first);
                              await userService.createUserProfile(profile);
                            }
                          }
                        if (!mounted) return;
                        navigator.pushReplacement(MaterialPageRoute(builder: (_) => const MapScreen()));
                      } on FirebaseAuthException catch (e) {
                        String message = e.message ?? 'An unknown error occurred';
                        if (e.code == 'unknown-error') {
                          message += '\n(Hint: Check if SHA-1 fingerprint is added in Firebase Console)';
                        }
                        setState(() { _error = message; });
                        messenger.showSnackBar(SnackBar(content: Text('Login failed: $message')));
                      } on Exception catch (e) {
                        setState(() { _error = e.toString(); });
                        messenger.showSnackBar(SnackBar(content: Text('Login failed: $_error')));
                      } finally {
                        if (mounted) setState(() { _loading = false; });
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                    child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Login'),
                ),
              ),

              const SizedBox(height: 12),
              const Text('Or', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account?'),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignupScreen()));
                    },
                    child: const Text('Sign up'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
