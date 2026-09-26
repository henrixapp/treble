import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/components/heatmap.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../components/glass_container.dart';

typedef PlayerOnSaveCallback =
    Function(int playerId, String name, String avatarLink);

class PlayerStatisticsArguments {
  final int playerId;
  const PlayerStatisticsArguments(this.playerId);
}

class PlayerStatistics extends StatefulWidget {
  final bool isEditing;
  final PlayerOnSaveCallback? onSave;
  final Player? player;

  PlayerStatistics({Key? key, this.onSave, this.isEditing = false, this.player})
    : super(key: key);

  @override
  _PlayerStatisticsState createState() => _PlayerStatisticsState();
}

class _PlayerStatisticsState extends State<PlayerStatistics> {
  String? _name;
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _selectedLimit = 0; // 0 means all time
  int? _selectedLegStart = 501;
  int? _selectedInType = 0;
  int? _selectedOutType = 1;

  String _avatarLink = "start";

  bool get isEditing => widget.isEditing;
  @override
  void initState() {
    super.initState();
  }

  // Filter and compute stats
  Map<String, double> computeStats(List<dynamic> rawStats) {
    var matchStats = rawStats.cast<DMatchStatistic>();
    if (matchStats.isEmpty) return {};

    var filtered = matchStats.where((s) {
      if (_selectedLegStart != null && s.legStart != _selectedLegStart)
        return false;
      if (_selectedInType != null && s.inType != _selectedInType) return false;
      if (_selectedOutType != null && s.outType != _selectedOutType)
        return false;
      return true;
    }).toList();

    if (_selectedLimit > 0) {
      filtered = matchStats.take(_selectedLimit).toList();
    }

    if (filtered.isEmpty) return {};

    double sumAvg = 0;
    double sumFirstNine = 0;
    double sumCheckout = 0;
    int sum60 = 0, sum80 = 0, sum100 = 0, sum120 = 0, sum140 = 0, sum180 = 0;

    for (var s in filtered) {
      sumAvg += s.average;
      sumFirstNine += s.firstNineAverage;
      sumCheckout += s.checkoutPercentage;
      sum60 += s.plus60;
      sum80 += s.plus80;
      sum100 += s.plus100;
      sum120 += s.plus120;
      sum140 += s.plus140;
      sum180 += s.plus180;
    }

    int count = filtered.length;
    return {
      "average": sumAvg / count,
      "firstNine": sumFirstNine / count,
      "checkout": sumCheckout / count,
      "plus60": sum60.toDouble(),
      "plus80": sum80.toDouble(),
      "plus100": sum100.toDouble(),
      "plus120": sum120.toDouble(),
      "plus140": sum140.toDouble(),
      "plus180": sum180.toDouble(),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (widget.player != null && _avatarLink == "start")
      _avatarLink = widget.player!.avatarLink.value;
    if (_avatarLink == "start") {
      _avatarLink = "";
    }
    //else _avatarLink ="";
    return Scaffold(
      appBar: AppBar(title: Text(widget.player!.displayName.value)),
      body: BlocBuilder<PlayersStatBloc, PlayersStat>(
        builder: (context, state) {
          if (state is PlayersStatisticsState) {
            var stats = computeStats(state.matchStats);
            return ListView(
              padding: const EdgeInsets.all(12.0),
              children: [
                ExpansionTile(
                  title: Text(
                    "Refine Statistics",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Timeframe:"),
                              DropdownButton<int>(
                                value: _selectedLimit,
                                items: const [
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text("All Time"),
                                  ),
                                  DropdownMenuItem(
                                    value: 10,
                                    child: Text("Last 10 Matches"),
                                  ),
                                  DropdownMenuItem(
                                    value: 5,
                                    child: Text("Last 5 Matches"),
                                  ),
                                ],
                                onChanged: (val) {
                                  setState(() {
                                    _selectedLimit = val ?? 0;
                                  });
                                },
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Start Score:"),
                              DropdownButton<int?>(
                                value: _selectedLegStart,
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text("Any"),
                                  ),
                                  DropdownMenuItem(
                                    value: 301,
                                    child: Text("301"),
                                  ),
                                  DropdownMenuItem(
                                    value: 501,
                                    child: Text("501"),
                                  ),
                                  DropdownMenuItem(
                                    value: 701,
                                    child: Text("701"),
                                  ),
                                ],
                                onChanged: (val) {
                                  setState(() {
                                    _selectedLegStart = val;
                                  });
                                },
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("In Mode:"),
                              DropdownButton<int?>(
                                value: _selectedInType,
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text("Any"),
                                  ),
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text("Single"),
                                  ),
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text("Double"),
                                  ),
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text("Master"),
                                  ),
                                ],
                                onChanged: (val) {
                                  setState(() {
                                    _selectedInType = val;
                                  });
                                },
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Out Mode:"),
                              DropdownButton<int?>(
                                value: _selectedOutType,
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text("Any"),
                                  ),
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text("Single"),
                                  ),
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text("Double"),
                                  ),
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text("Master"),
                                  ),
                                ],
                                onChanged: (val) {
                                  setState(() {
                                    _selectedOutType = val;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                if (stats.isNotEmpty)
                  GlassContainer(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatItem(
                                "Average",
                                stats["average"]!.toStringAsFixed(2),
                                Icons.speed,
                              ),
                              _buildStatItem(
                                "First 9",
                                stats["firstNine"]!.toStringAsFixed(2),
                                Icons.filter_9,
                              ),
                              _buildStatItem(
                                "Checkout",
                                "${stats["checkout"]!.toStringAsFixed(1)}%",
                                Icons.point_of_sale,
                              ),
                            ],
                          ),
                          Divider(height: 32, color: Colors.white24),
                          Wrap(
                            spacing: 12.0,
                            runSpacing: 12.0,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildMiniStat(
                                "60+",
                                stats["plus60"]!.toInt(),
                                Icons.score,
                              ),
                              _buildMiniStat(
                                "80+",
                                stats["plus80"]!.toInt(),
                                Icons.score,
                              ),
                              _buildMiniStat(
                                "100+",
                                stats["plus100"]!.toInt(),
                                Icons.star_border,
                              ),
                              _buildMiniStat(
                                "120+",
                                stats["plus120"]!.toInt(),
                                Icons.star_border,
                              ),
                              _buildMiniStat(
                                "140+",
                                stats["plus140"]!.toInt(),
                                Icons.star_half,
                              ),
                              _buildMiniStat(
                                "180",
                                stats["plus180"]!.toInt(),
                                Icons.star,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(
                      child: Text("No records match this timeframe."),
                    ),
                  ),
                SizedBox(height: 16),
                Text(
                  state.player.displayName.value,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 10),
                GlassContainer(
                  child: Padding(
                    padding: EdgeInsets.all(10.0),
                    child: Center(
                      child: HeatMap(state.thrwsStatistics, state.thrownDarts),
                    ),
                  ),
                ),
              ],
            );
          }
          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(title, style: TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildMiniStat(String title, int count, IconData icon) {
    return Container(
      width: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: Theme.of(context).colorScheme.secondary,
              ),
              SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            count.toString(),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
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
