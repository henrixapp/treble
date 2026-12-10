import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/remote/remote_auth_bloc.dart';
import '../../bloc/remote/remote_auth_event.dart';
import '../../bloc/remote/remote_auth_state.dart';
import '../../components/glass_container.dart';
import '../../components/remote_server_settings_dialog.dart';
import '../../components/treble_app_bar_title.dart';
import '../../theme/app_theme.dart';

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
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TrebleAppBarTitle(
          title: _isRegister ? 'Create Remote Account' : 'Remote Darts Login',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Server Settings',
            onPressed: () => RemoteServerSettingsDialog.show(context),
          ),
        ],
      ),
      body: BlocConsumer<RemoteAuthBloc, RemoteAuthState>(
        listener: (context, state) {
          if (state is RemoteAuthenticated) {
            Navigator.of(context).pushReplacementNamed('/remoteLobby');
          } else if (state is RemoteAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.accentCoral,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is RemoteAuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: GlassContainer(
                  padding: const EdgeInsets.all(28.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppTheme.primaryCyan.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.public_rounded,
                            size: 32,
                            color: AppTheme.primaryCyan,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _isRegister
                            ? 'Create Player Identity'
                            : 'Sign in to Treble Online',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isRegister
                            ? 'Compete in live WebRTC matches against remote boards.'
                            : 'Enter your credentials to join or host remote rooms.',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: _isRegister
                              ? 'Username'
                              : 'Username or Email',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 14),
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _displayNameController,
                          decoration: const InputDecoration(
                            labelText: 'Display Name (Gamertag)',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          if (_isRegister) {
                            context.read<RemoteAuthBloc>().add(
                              RemoteRegisterSubmitted(
                                username: _usernameController.text.trim(),
                                email: _emailController.text.trim(),
                                password: _passwordController.text,
                                displayName: _displayNameController.text.trim(),
                              ),
                            );
                          } else {
                            context.read<RemoteAuthBloc>().add(
                              RemoteLoginSubmitted(
                                usernameOrEmail: _usernameController.text
                                    .trim(),
                                password: _passwordController.text,
                              ),
                            );
                          }
                        },
                        child: Text(
                          _isRegister ? 'Create Account' : 'Sign In',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () =>
                            setState(() => _isRegister = !_isRegister),
                        child: Text(
                          _isRegister
                              ? 'Already have an account? Sign in'
                              : "Don't have an account? Create one",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
