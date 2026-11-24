import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/journal_entry.dart';
import '../view_models/journal_view_model.dart';
import '../views/journal_edit_view.dart';

class JournalCard extends StatelessWidget {
  final JournalEntry entry;
  const JournalCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: () {
          // open the edit page for this entry
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => JournalEdit(entry: entry)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.icon, color: Colors.black54, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(entry.subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(entry.tag, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(entry.pinned ? Icons.push_pin : Icons.push_pin_outlined),
                        onPressed: () async {
                          final vm = context.read<JournalViewModel>();
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await vm.togglePin(entry);
                          } catch (e) {
                            messenger.showSnackBar(SnackBar(content: Text('Failed to update: $e')));
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.grey),
                        onPressed: () async {
                          final vm = context.read<JournalViewModel>();
                          final navigator = Navigator.of(context);
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Entry'),
                              content: const Text('Are you sure you want to delete this entry?'),
                              actions: [
                                TextButton(onPressed: () => navigator.pop(false), child: const Text('Cancel')),
                                TextButton(onPressed: () => navigator.pop(true), child: const Text('Delete')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await vm.deleteEntry(entry.id!);
                          }
                        },
                      ),
                    ],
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
