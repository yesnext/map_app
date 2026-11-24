import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'view_models/journal_view_model.dart';
import 'view_models/map_view_model.dart';
import 'services/journal_service.dart';
import 'views/welcome_view.dart';
import 'services/user_service.dart';
import 'services/friends_service.dart';
import 'view_models/friends_view_model.dart';
import 'views/map_view.dart';
import 'widgets/auth_profile_sync.dart';
import 'services/auth_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
      webExperimentalForceLongPolling: true,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        Provider(create: (_) => JournalService()),
        Provider(create: (_) => UserService()),
        Provider(create: (_) => FriendsService()),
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
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final initial = auth.currentUser == null ? const WelcomeScreen() : const MapScreen();
    return MaterialApp(
      title: 'Journal App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: initial is MapScreen ? AuthProfileSync(child: initial) : initial,
      debugShowCheckedModeBanner: false,
    );
  }
}

// WelcomeScreen moved to views/welcome_view.dart

// LoginScreen moved to views/login_view.dart

// Signup moved to views/signup_view.dart

// MapScreen moved to views/map_view.dart



// NOTE: Journal screen, JournalCard and JournalEdit widgets have been split
// into separate files under lib/views and lib/widgets to follow MVVM.
// ProfileScreen moved to views/profile_view.dart


// EditProfile moved to views/edit_profile_view.dart

// JournalEntry, JournalScreen, and JournalCard were moved to dedicated files.

// FriendsScreen and FindFriendsScreen moved to views/friends_view.dart

// SearchPill widget extracted to `lib/widgets/search_pill.dart`.

// FriendTile widget extracted to `lib/widgets/friend_tile.dart`.

