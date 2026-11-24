import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/journal_view_model.dart';
import '../widgets/journal_card.dart';
import 'journal_edit_view.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<JournalViewModel>();
    final pinned = vm.pinned;
    final others = vm.others;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Journals', style: TextStyle(color: Colors.black)),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        // removed the duplicate menu button on the right per UX request
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.search, size: 18, color: Colors.grey),
                    SizedBox(width: 8),
                    Expanded(child: Text('Hinted search text', style: TextStyle(color: Colors.grey))),
                  ],
                ),
              ),
            ),

            if (pinned.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Pinned', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              Column(children: pinned.map((e) => JournalCard(entry: e)).toList()),
            ],

            if (others.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Previous', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              Column(children: others.map((e) => JournalCard(entry: e)).toList()),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const JournalEdit()));
        },
        backgroundColor: Colors.black,
        child: const Icon(Icons.add),
      ),
    );
  }
}
