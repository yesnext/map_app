import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'friends_view.dart';
import 'journal_screen.dart';
import 'map_view.dart';
import 'edit_profile_view.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/user_profile.dart';
import 'welcome_view.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 0;
  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final auth = context.read<AuthService>();
    final userService = context.read<UserService>();
    final uid = auth.currentUser?.uid;

    if (uid != null) {
      final profile = await userService.getUserById(uid);
      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }





  void _onItemTapped(int idx) {
    setState(() => _selectedIndex = idx);

    // navigate to the corresponding screen
    switch (idx) {
      case 0:
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MapScreen()));
        break;
      case 1:
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FriendsScreen()));
        break;
      case 2:
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const JournalScreen()));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _profile?.name ?? 'No Name';
    final email = _profile?.email ?? 'No Email';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18),
                    onPressed: () async {
                      if (_profile == null) return;
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EditProfile(
                            initialName: name,
                            initialEmail: email,
                            initialAvatarUrl: _profile?.avatarUrl,
                          ),
                        ),
                      );
                      
                      if (result is Map<String, dynamic>) {
                        final newName = result['name'] as String?;
                        final newEmail = result['email'] as String?;
                        final newAvatarUrl = result['avatarUrl'] as String?;
                        
                        if (newName != null || newEmail != null || newAvatarUrl != null) {
                          final userService = context.read<UserService>();
                          final auth = context.read<AuthService>();
                          final uid = auth.currentUser?.uid;
                          
                          if (uid != null) {
                            await userService.updateProfile(uid, name: newName, email: newEmail, avatarUrl: newAvatarUrl);
                            _loadProfile(); // Reload to confirm updates
                          }
                        }
                      }
                    },
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Profile',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, size: 18),
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final auth = context.read<AuthService>();
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Sign out'),
                          content: const Text('Are you sure you want to sign out?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sign Out')),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await auth.signOut();
                        if (!mounted) return;
                        navigator.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomeScreen()), (r) => false);
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            const Spacer(),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: _profile?.avatarUrl != null 
                        ? (_profile!.avatarUrl!.startsWith('http') 
                            ? NetworkImage(_profile!.avatarUrl!) 
                            : AssetImage(_profile!.avatarUrl!) as ImageProvider)
                        : const AssetImage('lib/assets/profile.jpg'),
                    backgroundColor: Colors.grey[200],
                  ),
                ],
              ),

            const SizedBox(height: 18),

            // info list
            if (!_isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _infoRow(Icons.person, 'Name', name),
                    const SizedBox(height: 12),
                    _infoRow(Icons.email, 'E-Mail', email),
                  ],
                ),
              ),
            const Spacer(),
            const Spacer(),
            const Spacer(),
          ],
        ),
      ),

      bottomNavigationBar: SizedBox(
        height: 84,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              top: 8,
              child: BottomAppBar(
                elevation: 0,
                color: Colors.white,
                shape: const CircularNotchedRectangle(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      icon: Icon(Icons.map, color: _selectedIndex == 0 ? Colors.black : Colors.grey),
                      onPressed: () => _onItemTapped(0),
                    ),
                    IconButton(
                      icon: Icon(Icons.group, color: _selectedIndex == 1 ? Colors.black : Colors.grey),
                      onPressed: () => _onItemTapped(1),
                    ),
                    IconButton(
                      icon: Icon(Icons.book, color: _selectedIndex == 2 ? Colors.black : Colors.grey),
                      onPressed: () => _onItemTapped(2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}
