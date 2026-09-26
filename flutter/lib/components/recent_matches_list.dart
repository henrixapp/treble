import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/classical_bloc.dart';
import '../model/db.dart';
import 'glass_container.dart';

class RecentMatchesList extends StatefulWidget {
  @override
  _RecentMatchesListState createState() => _RecentMatchesListState();
}

class _RecentMatchesListState extends State<RecentMatchesList> {
  Future<List<RecentMatchDisplayInfo>>? _recentMatches;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  void _loadMatches() {
    final bloc = BlocProvider.of<ClassicalBloc>(context);
    setState(() {
      _recentMatches = bloc.rep.getRecentMatches(limit: 20);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RecentMatchDisplayInfo>>(
      future: _recentMatches,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: Colors.white));
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error loading matches: ${snapshot.error}",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        final matches = snapshot.data ?? [];
        if (matches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.sports_esports, size: 64, color: Colors.white54),
                SizedBox(height: 16),
                Text(
                  "No matches played yet.\nStart a game to see your history!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, '/newGame');
                  },
                  child: Text("Start Game"),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: matches.length,
          itemBuilder: (context, index) {
            final match = matches[index];
            final dateFormat = DateFormat('MMM d, HH:mm');

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/specificMatchStatistics',
                    arguments: match,
                  );
                },
                child: GlassContainer(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            match.gameType == 0
                                ? "${match.baseScore}"
                                : "Cricket",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            dateFormat.format(match.date),
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Players: " +
                                  match.players
                                      .map((p) => p.displayName.value)
                                      .join(', '),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (match.winner != null) ...[
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.emoji_events,
                                    color: Colors.amber,
                                    size: 16,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    match.winner!.displayName.value + " won",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: Colors.white54),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
