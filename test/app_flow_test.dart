import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Import App Code
import 'package:journal_map/main.dart'; // For MyApp and ViewModels
import 'package:journal_map/services/auth_service.dart';
import 'package:journal_map/services/user_service.dart';
import 'package:journal_map/services/friends_service.dart';
import 'package:journal_map/services/journal_service.dart';
import 'package:journal_map/view_models/journal_view_model.dart';
import 'package:journal_map/view_models/friends_view_model.dart';
import 'package:journal_map/view_models/map_view_model.dart';
import 'package:journal_map/models/journal_entry.dart';
import 'package:journal_map/models/user_profile.dart';
import 'package:journal_map/models/friend.dart';

// --- MOCKS ---

class MockAuthService extends ChangeNotifier implements AuthService {
  @override
  User? user;
  
  @override
  User? get currentUser => user; // Simulate logged out state

  @override
  Future<UserCredential> signInWithEmail(String email, String password) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {
    notifyListeners();
  }

  @override
  Future<UserCredential> signUpWithEmail(String email, String password) async {
    throw UnimplementedError();
  }
}

class MockJournalService implements JournalService {
  @override
  Future<String> addJournal(String uid, JournalEntry entry) async => 'mock_id';

  @override
  Future<void> deleteJournal(String uid, String id) async {}

  @override
  Stream<List<JournalEntry>> streamJournals(String uid) => const Stream.empty();

  @override
  Stream<List<JournalEntry>> streamPublicJournals(String uid) => const Stream.empty();

  @override
  Future<void> updateJournal(String uid, String id, JournalEntry entry) async {}
}

class MockUserService implements UserService {
  @override
  Future<void> createUserProfile(UserProfile profile) async {}

  @override
  Future<UserProfile?> findByEmail(String email) async => null;

  @override
  Future<UserProfile?> getUserById(String uid) async => null;

  @override
  Future<List<UserProfile>> listUsers({int limit = 50}) async => [];

  @override
  Stream<UserProfile?> streamUser(String uid) => const Stream.empty();

  @override
  Future<void> updateLocation(String uid, double lat, double lng) async {}

  @override
  Future<void> updateProfile(String uid, {String? name, String? email, String? avatarUrl}) async {}
}

class MockFriendsService implements FriendsService {
  @override
  Future<void> acceptRequest(String currentUid, String fromUid) async {}

  @override
  Future<void> cancelRequest(String currentUid, String toUid) async {}

  @override
  Future<void> declineRequest(String currentUid, String fromUid) async {}

  @override
  Future<void> removeFriend(String currentUid, String friendUid) async {}

  @override
  Future<void> sendRequest(String fromUid, String toUid) async {}

  @override
  Stream<List<Friend>> streamFriends(String uid) => const Stream.empty();

  @override
  Stream<List<Friend>> streamIncomingRequests(String uid) => const Stream.empty();
}

void main() {
  testWidgets('App Flow Test: Welcome -> Login', (WidgetTester tester) async {
    // Build the app with mocked services
    // Replicates the MultiProvider setup from main.dart but with mocks
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>(create: (_) => MockAuthService()),
          Provider<JournalService>(create: (_) => MockJournalService()),
          Provider<UserService>(create: (_) => MockUserService()),
          Provider<FriendsService>(create: (_) => MockFriendsService()),

          // Proxies can remain real because they just consume the services we mocked above
          ChangeNotifierProxyProvider2<AuthService, UserService, FriendsViewModel>(
            create: (context) => FriendsViewModel(context.read<FriendsService>(), context.read<UserService>()),
            update: (context, auth, userService, vm) {
              vm ??= FriendsViewModel(context.read<FriendsService>(), userService);
              vm.updateUser(auth.currentUser?.uid);
              return vm;
            },
          ),
          ChangeNotifierProxyProvider2<AuthService, JournalService, JournalViewModel>(
            create: (context) => JournalViewModel(context.read<JournalService>()),
            update: (context, auth, service, vm) {
              vm ??= JournalViewModel(service);
              vm.updateUser(auth.currentUser?.uid);
              return vm;
            },
          ),
          ChangeNotifierProxyProvider3<AuthService, JournalService, FriendsViewModel, MapViewModel>(
            create: (context) => MapViewModel(context.read<JournalService>(), context.read<FriendsViewModel>()),
            update: (context, auth, journalService, friendsVM, vm) {
              vm ??= MapViewModel(journalService, friendsVM);
              vm.updateUser(auth.currentUser?.uid);
              return vm;
            },
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Initial Settlement
    await tester.pumpAndSettle();

    // Verify we are on Welcome Screen
    expect(find.text('Travel, Live, Journal'), findsOneWidget);

    // Find and Tap 'Next'
    final nextBtn = find.widgetWithText(ElevatedButton, 'Next');
    expect(nextBtn, findsOneWidget);
    await tester.tap(nextBtn);

    // Wait for navigation
    await tester.pumpAndSettle();

    // Verify we are on Login Screen
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Enter your login details'), findsOneWidget);
    // Find login button to confirm screen state
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });
}
