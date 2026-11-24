import 'package:flutter/material.dart';

class EditProfile extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final String? initialAvatarUrl;

  const EditProfile({super.key, this.initialName = 'Amy Young', this.initialEmail = 'amyyoung@random.com', this.initialAvatarUrl});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  late final TextEditingController _nameCtl;
  late final TextEditingController _emailCtl;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _nameCtl = TextEditingController(text: widget.initialName);
    _emailCtl = TextEditingController(text: widget.initialEmail);
    _avatarUrl = widget.initialAvatarUrl;
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _emailCtl.dispose();
    super.dispose();
  }

  InputDecoration _pillDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[200],
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [ 
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Edit Profile',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: _avatarUrl != null 
                        ? (_avatarUrl!.startsWith('http') 
                            ? NetworkImage(_avatarUrl!) 
                            : AssetImage(_avatarUrl!) as ImageProvider)
                        : const AssetImage('lib/assets/profile.jpg'),
                    backgroundColor: Colors.transparent,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _showAvatarSelection,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // form fields centered vertically-ish
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Name', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(controller: _nameCtl, decoration: _pillDecoration('Amy Young')),

                  const SizedBox(height: 18),

                  const Text('E-Mail', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(controller: _emailCtl, decoration: _pillDecoration('amyyoung@random.com')),
                ],
              ),
            ),

            const Spacer(),

            // Confirm/Save button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 12.0),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final name = _nameCtl.text.trim();
                    final email = _emailCtl.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a name')));
                      return;
                    }
                    // Return updated values to the previous screen
                    Navigator.of(context).pop({'name': name, 'email': email, 'avatarUrl': _avatarUrl});
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                  child: const Text('Save Changes', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showAvatarSelection() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        height: 200,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Choose an Avatar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _avatarOption('lib/assets/avatar_dog.png'),
                _avatarOption('lib/assets/avatar_cat.png'),
                _avatarOption('lib/assets/avatar_bear.png'),
                _avatarOption('lib/assets/avatar_rabbit.png'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarOption(String assetPath) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        setState(() => _avatarUrl = assetPath);
      },
      child: CircleAvatar(
        radius: 30,
        backgroundImage: AssetImage(assetPath),
        backgroundColor: Colors.grey[200],
      ),
    );
  }
}
