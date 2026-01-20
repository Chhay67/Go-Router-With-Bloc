import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_bloc.dart';
import '../route/routes.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _passwordCtrl;

  @override
  void initState() {
    super.initState();
    _usernameCtrl = TextEditingController();
    _passwordCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _login() {
    context.read<AuthBloc>().add(
          AuthLoginEvent(
            username: _usernameCtrl.text,
            password: _passwordCtrl.text,
          ),
        );
  }

  void _navigateAfterLogin() {
    final raw = GoRouterState.of(context).uri.queryParameters['from'];
    if (raw == null || raw.isEmpty) {
      context.goNamed(Routes.dashboard.name);
      return;
    }

    final from = Uri.decodeComponent(raw);
    // Use raw path navigation for deep links, preserves query params
    context.go(from);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              _navigateAfterLogin();
            }
          },
          builder: (context, state) {
            final loading = state is AuthLoading;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _usernameCtrl,
                  decoration: const InputDecoration(labelText: 'Username'),
                  enabled: !loading,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordCtrl,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  enabled: !loading,
                  onSubmitted: (_) => loading ? null : _login(),
                ),
                const SizedBox(height: 16),

                if (state is AuthFailure) ...[
                  Text(state.message, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                ],

                ElevatedButton(
                  onPressed: loading ? null : _login,
                  child: Text(loading ? 'Loading...' : 'Login'),
                ),
                const SizedBox(height: 12),

                OutlinedButton(
                  onPressed: loading ? null : () => context.read<AuthBloc>().add(AuthLogoutEvent()),
                  child: const Text('Logout'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
