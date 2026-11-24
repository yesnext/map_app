import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/user_profile.dart';

class AuthProfileSync extends StatefulWidget {
  final Widget child;
  const AuthProfileSync({required this.child, super.key});

  @override
  State<AuthProfileSync> createState() => _AuthProfileSyncState();
}

class _AuthProfileSyncState extends State<AuthProfileSync> {
  String? _lastUid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    if (user?.uid != null && user!.uid != _lastUid) {
      _lastUid = user.uid;
      _ensureProfile(user.uid, user.email ?? '');
    }
  }

  Future<void> _ensureProfile(String uid, String email) async {
    final userService = context.read<UserService>();
    int attempts = 0;
    while (attempts < 5) {
      try {
        final existing = await userService.getUserById(uid);
        if (existing == null) {
          final emailClean = email.toLowerCase();
          final profile = UserProfile(uid: uid, email: emailClean, name: emailClean.split('@').first);
          // ignore: avoid_print
          print('AuthProfileSync: creating profile for $uid ($emailClean)');
          await userService.createUserProfile(profile);
        }
        return; // Success
      } catch (e) {
        attempts++;
        // ignore: avoid_print
        print('AuthProfileSync: failed to ensure profile for $uid (attempt $attempts): $e');
        if (attempts >= 5) break;
        await Future.delayed(Duration(seconds: 1 * attempts));
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
