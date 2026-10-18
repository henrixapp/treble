import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/remote/remote_auth_bloc.dart';
import '../../bloc/remote/remote_auth_event.dart';
import '../../bloc/remote/remote_auth_state.dart';
import '../../components/remote_server_settings_dialog.dart';

class RemoteLoginPage extends StatefulWidget {
  const RemoteLoginPage({Key? key}) : super(key: key);

  @override
  State<RemoteLoginPage> createState() => _RemoteLoginPageState();
}

class _RemoteLoginPageState extends State<RemoteLoginPage> {
  bool _isRegister = false;
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isRegister ? 'Register Remote Account' : 'Remote Darts Login'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Server Settings',
            onPressed: () => RemoteServerSettingsDialog.show(context),
          ),
        ],
      ),
      body: BlocConsumer<RemoteAuthBloc, RemoteAuthState>(
        listener: (context, state) {
          if (state is RemoteAuthenticated) {
            Navigator.of(context).pop();
          } else if (state is RemoteAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is RemoteAuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.sports_esports, size: 72, color: Colors.blueAccent),
                const SizedBox(height: 16),
                Text(
                  _isRegister ? 'Create Your Player Identity' : 'Welcome Back',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: _isRegister ? 'Username' : 'Username or Email',
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (_isRegister) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _displayNameController,
                    decoration: const InputDecoration(
                      labelText: 'Display Name (Gamertag)',
                      prefixIcon: const Icon(Icons.badge),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    if (_isRegister) {
                      context.read<RemoteAuthBloc>().add(RemoteRegisterSubmitted(
                            username: _usernameController.text.trim(),
                            email: _emailController.text.trim(),
                            password: _passwordController.text,
                            displayName: _displayNameController.text.trim(),
                          ));
                    } else {
                      context.read<RemoteAuthBloc>().add(RemoteLoginSubmitted(
                            usernameOrEmail: _usernameController.text.trim(),
                            password: _passwordController.text,
                          ));
                    }
                  },
                  child: Text(_isRegister ? 'Register' : 'Login'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _isRegister = !_isRegister),
                  child: Text(_isRegister
                      ? 'Already have an account? Login'
                      : "Don't have an account? Register"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
