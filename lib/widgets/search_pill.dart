import 'package:flutter/material.dart';

class SearchPill extends StatelessWidget {
  final String hint;
  final bool showBack;
  final VoidCallback? onBack;
  const SearchPill({required this.hint, this.showBack = false, this.onBack, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.pink[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 28, height: 28),
              icon: const Icon(Icons.arrow_back, size: 18, color: Colors.grey),
              onPressed: onBack ?? () => Navigator.of(context).pop(),
            )
          else
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 28, height: 28),
              icon: const Icon(Icons.menu, size: 18, color: Colors.grey),
              onPressed: onBack ?? () {},
            ),
          const SizedBox(width: 8),
          Expanded(child: Text(hint, style: const TextStyle(color: Colors.grey))),
          const SizedBox(width: 8),
          const Icon(Icons.search, size: 18, color: Colors.grey),
        ],
      ),
    );
  }
}
