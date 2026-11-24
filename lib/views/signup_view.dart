import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/user_profile.dart';
import 'map_view.dart';
import 'login_view.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _emailCtl = TextEditingController();
  final TextEditingController _passCtl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtl.dispose();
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
              const Text('Welcome!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('Enter your details', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 24),

              TextField(
                controller: _emailCtl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email),
                  hintText: 'Enter Email',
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
                  prefixIcon: const Icon(Icons.lock),
                  hintText: 'Enter Password',
                  filled: true,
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
                    final email = _emailCtl.text.trim();
                    final password = _passCtl.text;
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    final authService = context.read<AuthService>();
                    final userService = context.read<UserService>();
                    setState(() { _loading = true; _error = null; });
                    // debug
                    // ignore: avoid_print
                    print('SignupScreen: signing up with email=$email');
                    try {
                      final cred = await authService.signUpWithEmail(email, password);
                      final uid = cred.user?.uid;
                      if (uid != null) {
                        final emailClean = email.toLowerCase();
                        final profile = UserProfile(uid: uid, email: emailClean, name: emailClean.split('@').first);
                        await userService.createUserProfile(profile);
                      }
                      if (!mounted) return;
                      navigator.pushReplacement(MaterialPageRoute(builder: (_) => const MapScreen()));
                    } on Exception catch (e) {
                      setState(() { _error = e.toString(); });
                      messenger.showSnackBar(SnackBar(content: Text('Signup failed: $_error')));
                    } finally {
                      if (mounted) setState(() { _loading = false; });
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                  child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Sign up'),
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
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
                    },
                    child: const Text('Login'),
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
