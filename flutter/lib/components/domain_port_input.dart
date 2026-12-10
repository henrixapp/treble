import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class DomainPortInput extends StatefulWidget {
  final void Function(String domain, int port) onSubmit;

  const DomainPortInput({super.key, required this.onSubmit});

  @override
  State<DomainPortInput> createState() => _DomainPortInputState();
}

class _DomainPortInputState extends State<DomainPortInput> {
  final _formKey = GlobalKey<FormState>();
  final _domainController = TextEditingController();
  final _portController = TextEditingController();

  @override
  void dispose() {
    _domainController.dispose();
    _portController.dispose();
    super.dispose();
  }

  void _submit() {
    // Check if both fields pass their validation rules
    if (_formKey.currentState!.validate()) {
      widget.onSubmit(
        _domainController.text.trim(),
        int.parse(_portController.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- Domain Input ---
          TextFormField(
            controller: _domainController,
            decoration: const InputDecoration(
              labelText: 'Domain or IP Address',
              hintText: 'e.g., example.com or 192.168.1.1',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.language),
            ),
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a domain or IP address';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // --- Port Input ---
          TextFormField(
            controller: _portController,
            decoration: const InputDecoration(
              labelText: 'Port',
              hintText: 'e.g., 8080',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.settings_ethernet),
            ),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            // Restrict input to digits only to prevent accidental characters
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onFieldSubmitted: (_) => _submit(),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a port';
              }
              final port = int.tryParse(value);
              if (port == null || port < 1 || port > 65535) {
                return 'Please enter a valid port (1 - 65535)';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          // --- Submit Button ---
          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
}
