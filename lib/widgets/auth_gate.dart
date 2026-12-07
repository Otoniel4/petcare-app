import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/auth/login_screen.dart';
import '../screens/home_screen.dart';

/// Muestra el inicio de sesión o la app según haya una sesión activa.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final sesion = snapshot.data?.session ?? auth.currentSession;
        return sesion == null ? const LoginScreen() : const HomeScreen();
      },
    );
  }
}
