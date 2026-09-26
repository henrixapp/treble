import 'dart:io';

import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../main.dart';

typedef PlayerOnSaveCallback = Function(
    int? playerId, String name, String avatarLink);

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
  String? _description;
  String? _name;
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _avatarLink = "start";

  bool? _isMe;
  bool get isEditing => widget.isEditing;

  @override
  Widget build(BuildContext context) {
    final PlayerAddEditScreenArguments? args = ModalRoute.of(context)!
        .settings
        .arguments as PlayerAddEditScreenArguments?;
    final textTheme = Theme.of(context).textTheme;
    final String initial = initials();
    if (widget.player != null && _avatarLink == "start") {
      print(widget.player!.avatarLink.value);
      _avatarLink = widget.player!.avatarLink.value;
    }
    if (_avatarLink == "start") {
      _avatarLink = "";
    }
    //else _avatarLink ="";
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Bearbeiten' : 'Hinzufügen'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Align(
                    alignment: Alignment.topCenter,
                    child: _avatarLink == ""
                        ? CircleAvatar(
                            radius: 120,
                            foregroundColor:
                                Theme.of(context).colorScheme.onPrimary,
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Align(
                                    child: Text(initial,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 64,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary)),
                                    alignment: Alignment.center),
                                TextButton(
                                    onPressed: () async {
                                      var image = await ImagePicker().pickImage(
                                          source: ImageSource.gallery);
                                      if (image == null) return;
                                      image.saveTo(p.join(
                                          (await getApplicationDocumentsDirectory())
                                              .path,
                                          "player_" +
                                              image.hashCode.toString()));
                                      setState(() {
                                        _avatarLink = "player_" +
                                            image.hashCode.toString();
                                      });
                                    },
                                    child: Text("Drücke um Photo auszuwählen",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary)))
                              ],
                            ))
                        : CircleAvatar(
                            radius: 120,
                            backgroundImage: FileImage(
                                File(p.join(appDataPath, _avatarLink))),
                            backgroundColor: Colors.transparent,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                TextButton(
                                    onPressed: () async {
                                      var image = await ImagePicker().pickImage(
                                          source: ImageSource.gallery);
                                      if (image == null) return;
                                      image.saveTo(p.join(
                                          (await getApplicationDocumentsDirectory())
                                              .path,
                                          "player_" +
                                              image.hashCode.toString()));
                                      setState(() {
                                        _avatarLink = "player_" +
                                            image.hashCode.toString();
                                      });
                                    },
                                    child: Text("Drücke um Photo auszuwählen",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary))),
                                TextButton(
                                    onPressed: () async {
                                      setState(() {
                                        _avatarLink =
                                            ""; //BUG(henrik):deleteImage
                                      });
                                    },
                                    child: Text("Drücke um Photo zu entfernen",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary)))
                              ],
                            ),
                          )),
                TextFormField(
                  initialValue:
                      isEditing ? widget.player?.displayName.value : '',
                  autofocus: !isEditing,
                  style: textTheme.displayLarge,
                  decoration: InputDecoration(
                    hintText: 'Name',
                  ),
                  validator: (val) {
                    return val!.trim().isEmpty ? 'Braucht einen Namen.' : null;
                  },
                  onChanged: (value) => setState(() => _name = value),
                  onSaved: (value) => setState(() => _name = value),
                ),
              ],
            )),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: isEditing ? 'Bearbeitung abschließen' : 'Hinzufügen',
        child: Icon(isEditing ? Icons.check : Icons.add),
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _formKey.currentState!.save();
            widget.onSave(args?.playerId, _name ?? "", _avatarLink);
            Navigator.pop(context);
          }
        },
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
