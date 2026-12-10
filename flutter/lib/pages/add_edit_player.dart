import 'dart:io';

import 'package:treble/components/glass_container.dart';
import 'package:treble/model/db.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../main.dart';
import '../components/treble_app_bar_title.dart';
import '../theme/app_theme.dart';

typedef PlayerOnSaveCallback =
    Function(int? playerId, String name, String avatarLink);

class PlayerAddEditScreenArguments {
  final int playerId;
  const PlayerAddEditScreenArguments(this.playerId);
}

class PlayerAddEditScreen extends StatefulWidget {
  final bool isEditing;
  final PlayerOnSaveCallback onSave;
  final Player? player;

  PlayerAddEditScreen({
    Key? key,
    required this.onSave,
    this.isEditing = false,
    this.player,
  }) : super(key: key);

  @override
  _PlayerAddEditScreenState createState() => _PlayerAddEditScreenState();
}

class _PlayerAddEditScreenState extends State<PlayerAddEditScreen> {
  String? _name;
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _avatarLink = "start";

  bool get isEditing => widget.isEditing;

  @override
  void initState() {
    super.initState();
    if (widget.player != null) {
      _name = widget.player!.displayName.value;
    }
  }

  Future<void> _pickAvatar() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final filename = "player_${image.hashCode}";
    await image.saveTo(p.join(dir.path, filename));
    setState(() {
      _avatarLink = filename;
    });
  }

  @override
  Widget build(BuildContext context) {
    final PlayerAddEditScreenArguments? args =
        ModalRoute.of(context)!.settings.arguments
            as PlayerAddEditScreenArguments?;
    final String initial = initials();
    if (widget.player != null && _avatarLink == "start") {
      _avatarLink = widget.player!.avatarLink.value;
    }
    if (_avatarLink == "start") {
      _avatarLink = "";
    }

    final hasAvatar = _avatarLink.isNotEmpty && appDataPath != null;

    return Scaffold(
      appBar: AppBar(
        title: TrebleAppBarTitle(
          title: isEditing ? 'Edit Player Profile' : 'New Player Profile',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: GlassContainer(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: AppTheme.primaryCyan.withValues(
                                alpha: 0.45,
                              ),
                              width: 2,
                            ),
                            image: hasAvatar
                                ? DecorationImage(
                                    image: FileImage(
                                      File(p.join(appDataPath, _avatarLink)),
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: !hasAvatar
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      initial.isEmpty ? "?" : initial,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 38,
                                        color: AppTheme.primaryCyan,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Icon(
                                      Icons.camera_alt_outlined,
                                      size: 16,
                                      color: Colors.white54,
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: _pickAvatar,
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 16,
                          ),
                          label: const Text("Choose Photo"),
                        ),
                        if (_avatarLink.isNotEmpty)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _avatarLink = "";
                              });
                            },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: AppTheme.accentCoral,
                            ),
                            label: const Text(
                              "Remove",
                              style: TextStyle(color: AppTheme.accentCoral),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text("PLAYER DETAILS", style: AppTheme.sectionLabel()),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: isEditing
                          ? widget.player?.displayName.value
                          : '',
                      autofocus: !isEditing,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Display Name',
                        hintText: 'e.g., Player 1',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (val) {
                        return val == null || val.trim().isEmpty
                            ? 'Please enter a player name.'
                            : null;
                      },
                      onChanged: (value) => setState(() => _name = value),
                      onSaved: (value) => setState(() => _name = value),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: Icon(
                        isEditing ? Icons.check_rounded : Icons.add_rounded,
                      ),
                      label: Text(
                        isEditing ? 'Save Changes' : 'Create Player',
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          widget.onSave(
                            args?.playerId,
                            _name ?? "",
                            _avatarLink,
                          );
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String initials() {
    if (_name == null) return "";
    return _name!.split(" ").map((p) {
      if (p.isEmpty) {
        return "";
      }
      return p[0].toUpperCase();
    }).join();
  }
}
