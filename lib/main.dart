import 'package:flutter/material.dart';
import 'package:project/screens/login_screen.dart';
import 'package:project/screens/main_shell.dart';
import 'package:project/state/app_state.dart';
import 'package:project/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = await AppState.create();
  runApp(ChilzBakeryApp(appState: appState));
}

class ChilzBakeryApp extends StatelessWidget {
  const ChilzBakeryApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: appState,
      child: MaterialApp(
        title: 'ChilzBakery',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return state.isLoggedIn ? const MainShell() : const LoginScreen();
  }
}
