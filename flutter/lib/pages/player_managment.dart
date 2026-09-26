import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/components/player_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlayerManagment extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    return _PlayerManagmentState();
  }
}

class _PlayerManagmentState extends State<PlayerManagment> {
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.pushNamed(context, "/addPlayer");
          },
          child: Icon(Icons.person_add),
          backgroundColor: Colors.green,
        ),
        appBar: AppBar(
          title: Text("Players"),
        ),
        body: BlocBuilder<PlayersBloc, PlayersState>(builder: (context, state) {
          if (state is PlayersLoaded) {
            return ListView.builder(
                itemCount: state.players.length,
                itemBuilder: (context, index) {
                  final player = state.players[index];
                  return PlayerItem(
                    player: player,
                    onTap: () {
                      //go to stats
                    },
                  );
                });
          }
          return Text("Loading");
        }));
  }
}
