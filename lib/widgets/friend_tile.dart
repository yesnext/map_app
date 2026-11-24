import 'package:flutter/material.dart';

class FriendTile extends StatelessWidget {
  final String name;
  final String avatarAsset;
  final VoidCallback onTap;
  final Widget? trailing;
  const FriendTile({required this.name, required this.avatarAsset, required this.onTap, this.trailing, super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundImage: AssetImage(avatarAsset),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: trailing,
    );
  }
}
