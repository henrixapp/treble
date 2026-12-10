import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/remote_game_repository.dart';

class RemoteServerSettingsDialog extends StatefulWidget {
  const RemoteServerSettingsDialog({Key? key}) : super(key: key);

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const RemoteServerSettingsDialog(),
    );
  }

  @override
  State<RemoteServerSettingsDialog> createState() => _RemoteServerSettingsDialogState();
}

class _RemoteServerSettingsDialogState extends State<RemoteServerSettingsDialog> {
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late bool _isSecure;

  @override
  void initState() {
    super.initState();
    final repo = context.read<RemoteGameRepository>();
    _hostController = TextEditingController(text: repo.host);
    _portController = TextEditingController(text: repo.port.toString());
    _isSecure = repo.isSecure;
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.dns, color: Colors.blueAccent),
          SizedBox(width: 8),
          Text('Game Server Settings'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Configure the remote game server host and encryption settings for online multiplayer.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hostController,
              decoration: const InputDecoration(
                labelText: 'Server Domain or IP',
                hintText: 'e.g. game.mydomain.com or 192.168.1.50',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.cloud),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _portController,
              decoration: const InputDecoration(
                labelText: 'Port',
                hintText: '443 (TLS) or 50052',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Use TLS (Secure gRPC)'),
              subtitle: const Text('Required for public HTTPS domains (port 443)'),
              value: _isSecure,
              onChanged: (val) {
                setState(() {
                  _isSecure = val;
                  if (val && _portController.text == '50052') {
                    _portController.text = '443';
                  } else if (!val && _portController.text == '443') {
                    _portController.text = '50052';
                  }
                });
              },
            ),
            const Divider(),
            const Text('Presets:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 4),
            Row(
              children: [
                ActionChip(
                  label: const Text('Local (50052)'),
                  onPressed: () {
                    setState(() {
                      _hostController.text = '127.0.0.1';
                      _portController.text = '50052';
                      _isSecure = false;
                    });
                  },
                ),
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('Cloud (443 / TLS)'),
                  onPressed: () {
                    setState(() {
                      if (_hostController.text == '127.0.0.1') {
                        _hostController.text = '';
                      }
                      _portController.text = '443';
                      _isSecure = true;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final host = _hostController.text.trim();
            final port = int.tryParse(_portController.text.trim()) ?? 50052;
            if (host.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Server host cannot be empty')),
              );
              return;
            }

            final repo = context.read<RemoteGameRepository>();
            await repo.updateEndpoint(
              host: host,
              port: port,
              isSecure: _isSecure,
            );

            if (mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Updated server: $host:$port (${_isSecure ? 'TLS' : 'Insecure'})'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
