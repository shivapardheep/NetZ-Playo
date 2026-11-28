import 'package:flutter/material.dart';
import 'screens/academy_screen.dart';
import 'screens/games_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/venues_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/auth_service.dart';
import 'theme/nz_theme.dart';
import 'widgets/nz_bottom_nav.dart';

class NetzZeptoApp extends StatefulWidget {
  const NetzZeptoApp({super.key});

  @override
  State<NetzZeptoApp> createState() => _NetzZeptoAppState();
}

class _NetzZeptoAppState extends State<NetzZeptoApp> {
  final _auth = AuthService();
  bool _welcomed = false;

  @override
  void initState() {
    super.initState();
    _auth.tryRestore();
  }

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Net Z',
      debugShowCheckedModeBanner: false,
      theme: NZ.build(),
      home: !_welcomed
          ? WelcomeScreen(onComplete: () => setState(() => _welcomed = true))
          : ListenableBuilder(
              listenable: _auth,
              builder: (context, _) {
                if (_auth.loading) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (!_auth.loggedIn) {
                  return LoginScreen(auth: _auth);
                }
                return NZShell(auth: _auth);
              },
            ),
    );
  }
}

class NZShell extends StatefulWidget {
  const NZShell({super.key, required this.auth});
  final AuthService auth;

  @override
  State<NZShell> createState() => _NZShellState();
}

class _NZShellState extends State<NZShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          const VenuesScreen(),
          const GamesScreen(),
          const AcademyScreen(),
          ProfileScreen(auth: widget.auth),
        ],
      ),
      bottomNavigationBar: NZBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
