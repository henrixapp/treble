import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../bloc/classical_bloc.dart';
import '../model/db.dart';
import '../components/glass_container.dart';

class SpecificMatchStatistics extends StatefulWidget {
  final RecentMatchDisplayInfo matchInfo;

  SpecificMatchStatistics({required this.matchInfo});

  @override
  _SpecificMatchStatisticsState createState() => _SpecificMatchStatisticsState();
}

class _SpecificMatchStatisticsState extends State<SpecificMatchStatistics> {
  final List<Color> _playerColors = [
    Colors.amber,
    Colors.cyan,
    Colors.pinkAccent,
    Colors.lightGreenAccent,
  ];

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<ClassicalBloc>(context);
    final dateFormat = DateFormat('MMM d, yyyy - HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text("Match Details"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([
          bloc.rep.getStatisticsForMatch(widget.matchInfo.matchId),
          bloc.rep.getMatchTurnsGroupedByPlayer(widget.matchInfo.matchId),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.white));
          }
          if (snapshot.hasError) {
             return Center(child: Text("Error loading stats", style: TextStyle(color: Colors.white)));
          }

          final stats = (snapshot.data?[0] as List<DMatchStatistic>?) ?? [];
          final turnData = (snapshot.data?[1] as Map<int, List<Turn>>?) ?? {};
          
          if (stats.isEmpty) {
             return Center(child: Text("No statistics recorded for this match.", style: TextStyle(color: Colors.white)));
          }

          // Map players by playerId to easily link them to stats
          final Map<int, Player> playerMap = {
            for (var player in widget.matchInfo.players) player.id.value: player
          };

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassContainer(
                   padding: EdgeInsets.all(16),
                   child: Column(
                      children: [
                         Text(
                            widget.matchInfo.gameType == 0 ? "X01" : "Cricket",
                            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)
                         ),
                         SizedBox(height: 8),
                         Text(
                            dateFormat.format(widget.matchInfo.date),
                            style: TextStyle(color: Colors.white70, fontSize: 16)
                         ),
                         if (widget.matchInfo.winner != null) ...[
                            SizedBox(height: 16),
                            Row(
                               mainAxisAlignment: MainAxisAlignment.center,
                               children: [
                                  Icon(Icons.emoji_events, color: Colors.amber, size: 24),
                                  SizedBox(width: 8),
                                  Text(
                                    "${widget.matchInfo.winner!.displayName.value} won!",
                                    style: TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.w600)
                                  )
                               ]
                            )
                         ],
                      ]
                   )
                ),
                SizedBox(height: 24),
                GlassContainer(
                   padding: EdgeInsets.all(16),
                   child: Column(
                      children: [
                         Text("Player Overview", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                         SizedBox(height: 24),
                         Container(
                           height: 350,
                           child: _buildRadarChart(stats, playerMap),
                         ),
                         SizedBox(height: 24),
                         _buildLegend(stats, playerMap),
                      ]
                   )
                ),
                SizedBox(height: 24),
                GlassContainer(
                   padding: EdgeInsets.all(16),
                   child: Column(
                      children: [
                         Text("Turns Overview", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                         SizedBox(height: 24),
                         Container(
                           height: 300,
                           child: _buildLineChart(stats, turnData, playerMap),
                         ),
                      ]
                   )
                ),
                SizedBox(height: 24),
                Text("Detailed Metrics", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                ...stats.map((stat) => _buildPlayerStatCard(stat, playerMap[stat.playerId], stats.indexOf(stat))),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlayerStatCard(DMatchStatistic stat, Player? player, int index) {
     return Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: GlassContainer(
           padding: EdgeInsets.all(16),
           child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Row(
                    children: [
                       Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                             color: _playerColors[index % _playerColors.length],
                             shape: BoxShape.circle,
                          )
                       ),
                       SizedBox(width: 8),
                       Text(
                          player?.displayName.value ?? "Unknown", 
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                       ),
                    ]
                 ),
                 Divider(color: Colors.white24, height: 24),
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceAround,
                   children: [
                      _buildStatValue("Avg", stat.average.toStringAsFixed(1)),
                      _buildStatValue("First 9", stat.firstNineAverage.toStringAsFixed(1)),
                      _buildStatValue("Checkout", "${stat.checkoutPercentage.toStringAsFixed(1)}%"),
                   ]
                 ),
                 SizedBox(height: 16),
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceAround,
                   children: [
                      _buildStatValue("60+", stat.plus60.toString(), small: true),
                      _buildStatValue("80+", stat.plus80.toString(), small: true),
                      _buildStatValue("100+", stat.plus100.toString(), small: true),
                      _buildStatValue("140+", stat.plus140.toString(), small: true),
                      _buildStatValue("180", stat.plus180.toString(), small: true),
                   ]
                 )
              ]
           )
        )
     );
  }

  Widget _buildStatValue(String label, String value, {bool small = false}) {
     return Column(
        children: [
           Text(label, style: TextStyle(color: Colors.white54, fontSize: small ? 12 : 14)),
           SizedBox(height: 4),
           Text(value, style: TextStyle(color: Colors.white, fontSize: small ? 16 : 22, fontWeight: FontWeight.bold)),
        ]
     );
  }

  Widget _buildLegend(List<DMatchStatistic> stats, Map<int, Player> playerMap) {
     return Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: stats.map((s) {
           final player = playerMap[s.playerId];
           final idx = stats.indexOf(s);
           return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                 Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                       color: _playerColors[idx % _playerColors.length],
                       shape: BoxShape.circle
                    )
                 ),
                 SizedBox(width: 4),
                 Text(player?.displayName.value ?? "Unknown", style: TextStyle(color: Colors.white)),
              ]
           );
        }).toList()
     );
  }

  Widget _buildRadarChart(List<DMatchStatistic> stats, Map<int, Player> playerMap) {
    return RadarChart(
      RadarChartData(
        radarShape: RadarShape.polygon,
        radarBackgroundColor: Colors.transparent,
        borderData: FlBorderData(show: false),
        radarBorderData: const BorderSide(color: Colors.white24, width: 2),
        tickBorderData: const BorderSide(color: Colors.white12, width: 1),
        gridBorderData: const BorderSide(color: Colors.white24, width: 1),
        ticksTextStyle: const TextStyle(color: Colors.transparent),
        tickCount: 5,
        titlePositionPercentageOffset: 0.15,
        getTitle: (index, angle) {
          switch (index) {
            case 0:
              return const RadarChartTitle(text: 'Average', angle: 0);
            case 1:
              return const RadarChartTitle(text: 'First 9', angle: 0);
            case 2:
              return const RadarChartTitle(text: 'Checkout %', angle: 0);
            case 3:
              return const RadarChartTitle(text: '100+', angle: 0);
            case 4:
              return const RadarChartTitle(text: '140+', angle: 0);
            default:
              return const RadarChartTitle(text: '');
          }
        },
        titleTextStyle: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
        dataSets: stats.map((stat) {
          final idx = stats.indexOf(stat);
          final color = _playerColors[idx % _playerColors.length];
          // We normalize the values for radar charting. Usually 0-100 is good? Wait!
          // Average up to ~100
          // First 9 up to ~100
          // Checkout up to 100%
          // 100+ count could be up to 10 (scale down if needed, but multiplying by 10 makes it 0-100)
          // 140+ count could be up to 5 (multiply by 20 makes it 0-100)
          return RadarDataSet(
            fillColor: color.withOpacity(0.3),
            borderColor: color,
            entryRadius: 3,
            dataEntries: [
              RadarEntry(value: stat.average.clamp(0, 100)),
              RadarEntry(value: stat.firstNineAverage.clamp(0, 100)),
              RadarEntry(value: stat.checkoutPercentage.clamp(0, 100)),
              RadarEntry(value: (stat.plus100 * 10.0).clamp(0, 100)), // Scale up for visual balance
              RadarEntry(value: (stat.plus140 * 20.0).clamp(0, 100)), // Scale up for visual balance
            ],
          );
        }).toList(),
      ),
      swapAnimationDuration: const Duration(milliseconds: 400),
    );
  }

  Widget _buildLineChart(List<DMatchStatistic> stats, Map<int, List<Turn>> turnData, Map<int, Player> playerMap) {
    if (turnData.isEmpty) {
       return Center(child: Text("No turn data available", style: TextStyle(color: Colors.white54)));
    }

    double maxX = 0;
    double maxY = 180;

    List<LineChartBarData> lineBarsData = [];
    
    for (var stat in stats) {
       final idx = stats.indexOf(stat);
       final color = _playerColors[idx % _playerColors.length];
       final turns = turnData[stat.playerId] ?? [];
       
       if (turns.length > maxX) maxX = turns.length.toDouble();
       
       List<FlSpot> spots = [];
       for (int i = 0; i < turns.length; i++) {
          final score = turns[i].simpleScore().toDouble();
          spots.add(FlSpot(i.toDouble() + 1, score)); 
       }
       
       if (spots.isNotEmpty) {
          lineBarsData.add(
             LineChartBarData(
                spots: spots,
                isCurved: true,
                color: color,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: true),
                belowBarData: BarAreaData(show: false),
             )
          );
       }
    }

    maxX = (maxX < 5) ? 5 : maxX + 1; 

    return LineChart(
      LineChartData(
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
             getTooltipColor: (_) => Colors.blueGrey.withOpacity(0.8),
             getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                   return LineTooltipItem(
                      'Turn ${spot.x.toInt()}\nScore: ${spot.y.toInt()}',
                      const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                   );
                }).toList();
             }
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: 20,
          verticalInterval: 1,
          getDrawingHorizontalLine: (value) {
            return const FlLine(color: Colors.white12, strokeWidth: 1);
          },
          getDrawingVerticalLine: (value) {
            return const FlLine(color: Colors.white12, strokeWidth: 1);
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value % 1 != 0 || value == 0 || value >= maxX) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(value.toInt().toString(), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 40,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                return Text(value.toInt().toString(), style: const TextStyle(color: Colors.white54, fontSize: 12));
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.white24, width: 1),
        ),
        minX: 1,
        maxX: maxX,
        minY: 0,
        maxY: maxY,
        lineBarsData: lineBarsData,
      ),
      duration: const Duration(milliseconds: 400),
    );
  }
}
