import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';

import '../widgets/search_pill.dart';
import '../widgets/friend_tile.dart';
import '../view_models/friends_view_model.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FriendsViewModel>();
    final friends = vm.friends;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text('Friends', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: friends.length,
                separatorBuilder: (_,__) => const Divider(height: 1),
                itemBuilder: (context, idx) {
                  final fwp = friends[idx];
                  final p = fwp.profile;
                  final status = fwp.friend.status;
                  return FriendTile(
                    name: p?.name ?? fwp.friend.friendUid,
                    avatarAsset: p?.avatarUrl ?? 'lib/assets/profile.jpg',
                    onTap: () {},
                    trailing: status == 'pending'
                        ? Row(mainAxisSize: MainAxisSize.min, children: [
                            TextButton(
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                try {
                                  await vm.acceptRequest(fwp.friend.friendUid);
                                  messenger.showSnackBar(const SnackBar(content: Text('Friend request accepted')));
                                } catch (e) {
                                  messenger.showSnackBar(SnackBar(content: Text('Failed to accept: $e')));
                                }
                              },
                              child: const Text('Accept'),
                            ),
                            TextButton(
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                try {
                                  await vm.declineRequest(fwp.friend.friendUid);
                                  messenger.showSnackBar(const SnackBar(content: Text('Friend request declined')));
                                } catch (e) {
                                  messenger.showSnackBar(SnackBar(content: Text('Failed to decline: $e')));
                                }
                              },
                              child: const Text('Decline'),
                            ),
                          ])
                        : status == 'requested'
                            ? TextButton(
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(context);
                                  try {
                                    await vm.cancelRequest(fwp.friend.friendUid);
                                    messenger.showSnackBar(const SnackBar(content: Text('Friend request cancelled')));
                                  } catch (e) {
                                    messenger.showSnackBar(SnackBar(content: Text('Failed to cancel: $e')));
                                  }
                                },
                                child: const Text('Cancel'),
                              )
                            : TextButton(
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(context);
                                  try {
                                    await vm.removeFriend(fwp.friend.friendUid);
                                    messenger.showSnackBar(const SnackBar(content: Text('Friend removed')));
                                  } catch (e) {
                                    messenger.showSnackBar(SnackBar(content: Text('Failed to remove: $e')));
                                  }
                                },
                                child: const Text('Remove'),
                              ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: FloatingActionButton.extended(
          onPressed: () {
              Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FindFriendsScreen()),
            );
          },
          backgroundColor: Colors.black,
          label: const Text('Add Friend',style: TextStyle(color: Colors.white),),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class FindFriendsScreen extends StatefulWidget {
  const FindFriendsScreen({super.key});

  @override
  State<FindFriendsScreen> createState() => _FindFriendsScreenState();
}

class _FindFriendsScreenState extends State<FindFriendsScreen> {
  final TextEditingController _searchCtl = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;


  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text('Find Friends', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchCtl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search by email',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    suffixIcon: IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _loading ? null : () async {
                      final userService = context.read<UserService>();
                      setState(() { _loading = true; _error = null; _result = null; });
                      try {
                        final query = _searchCtl.text.trim().toLowerCase();
                        // debug
                        // ignore: avoid_print
                        print('FindFriendsScreen: searching for $query');
                        final user = await userService.findByEmail(query);
                        if (user != null) {
                          setState(() { _result = user.toMap(); });
                        } else {
                          setState(() { _error = 'No user found'; });
                        }
                      } catch (e) {
                        setState(() { _error = e.toString(); });
                      } finally {
                        setState(() { _loading = false; });
                      }
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error != null) Padding(padding: const EdgeInsets.all(8.0), child: Text(_error!, style: TextStyle(color: Colors.red))),
            if (_result != null) Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: 1,
                separatorBuilder: (_,__) => const Divider(height: 1),
                itemBuilder: (context, idx) {
                  final r = _result!;
                  return FriendTile(
                    name: r['name'] ?? r['email'] ?? r['uid'] ?? 'User',
                    avatarAsset: 'lib/assets/profile.jpg',
                    onTap: () {},
                    trailing: TextButton(
                      onPressed: () async {
                        final vm = context.read<FriendsViewModel>();
                        final messenger = ScaffoldMessenger.of(context);
                        final auth = context.read<AuthService>();
                        try {
                          final me = auth.currentUser?.uid;
                          if (me == null) throw Exception('Not signed in');
                          if (me == r['uid']) {
                            messenger.showSnackBar(const SnackBar(content: Text('You cannot add yourself as a friend')));
                            return;
                          }
                          await vm.sendRequest(r['uid']);
                          messenger.showSnackBar(const SnackBar(content: Text('Friend request sent')));
                        } catch (e) {
                          messenger.showSnackBar(SnackBar(content: Text('Failed to send friend request: $e')));
                        }
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Add'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: FloatingActionButton(
          onPressed: () {},
          backgroundColor: Colors.black,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
