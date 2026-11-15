import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../bloc/classical_bloc.dart';
import '../components/glass_container.dart';
import '../components/heatmap.dart';
import '../model/db.dart';
import '../repository.dart';
import '../theme/app_theme.dart';

class SpecificMatchStatistics extends StatefulWidget {
  final RecentMatchDisplayInfo matchInfo;

  SpecificMatchStatistics({required this.matchInfo});

  @override
  _SpecificMatchStatisticsState createState() =>
      _SpecificMatchStatisticsState();
}

class _SpecificMatchStatisticsState extends State<SpecificMatchStatistics> {
  final List<Color> _playerColors = [
    AppTheme.primaryCyan,
    AppTheme.accentEmerald,
    AppTheme.accentAmber,
    AppTheme.accentCoral,
  ];

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<ClassicalBloc>(context);
    final dateFormat = DateFormat('MMM d, yyyy · HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text("Match Analytics")),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([
          bloc.rep.getStatisticsForMatch(widget.matchInfo.matchId),
          bloc.rep.getMatchTurnsGroupedByPlayer(widget.matchInfo.matchId),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                "Error loading match telemetry",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final stats = (snapshot.data?[0] as List<DMatchStatistic>?) ?? [];
          final turnData = (snapshot.data?[1] as Map<int, List<Turn>>?) ?? {};

          if (stats.isEmpty) {
            return Center(
              child: GlassContainer(
                width: 340,
                height: 150,
                padding: const EdgeInsets.all(24),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.insights_rounded,
                      color: Colors.white38,
                      size: 32,
                    ),
                    SizedBox(height: 10),
                    Text(
                      "No statistics recorded for this match.",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            );
          }

          final Map<int, Player> playerMap = {
            for (var player in widget.matchInfo.players)
              player.id.value: player,
          };

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Match Header Banner
                    GlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryCyan.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.primaryCyan.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              widget.matchInfo.gameType == 0
                                  ? "${widget.matchInfo.baseScore}"
                                  : "CRK",
                              style: AppTheme.monoMetric(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryCyan,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.matchInfo.gameType == 0
                                      ? "X01 Match (${widget.matchInfo.baseScore})"
                                      : "Cricket Match",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dateFormat.format(widget.matchInfo.date),
                                  style: AppTheme.monoMetric(
                                    color: Colors.white54,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.matchInfo.winner != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.accentAmber.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.accentAmber.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.emoji_events_rounded,
                                    color: AppTheme.accentAmber,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.matchInfo.winner!.displayName.value,
                                    style: const TextStyle(
                                      color: AppTheme.accentAmber,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Radar Comparison
                    GlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "PLAYER PROFILE COMPARISON",
                            style: AppTheme.sectionLabel(),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 310,
                            child: _buildRadarChart(stats, playerMap),
                          ),
                          const SizedBox(height: 16),
                          Center(child: _buildLegend(stats, playerMap)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Turn Score Trajectory
                    GlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "VISIT SCORING TRAJECTORY",
                            style: AppTheme.sectionLabel(),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 280,
                            child: _buildLineChart(stats, turnData, playerMap),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        "INDIVIDUAL BREAKDOWN",
                        style: AppTheme.sectionLabel(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...stats.map(
                      (stat) => _buildPlayerStatCard(
                        stat,
                        playerMap[stat.playerId],
                        stats.indexOf(stat),
                        turnData[stat.playerId] ?? const [],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<ThrwStats> _buildThrowStats(List<Thrw> throws) {
    final counts = <String, int>{};
    final sampleByKey = <String, Thrw>{};
    for (final thrw in throws) {
      final key = '${thrw.section.value}_${thrw.multiplicity.value}';
      counts[key] = (counts[key] ?? 0) + 1;
      sampleByKey.putIfAbsent(key, () => thrw);
    }
    return [
      for (final entry in counts.entries)
        ThrwStats(entry.value, sampleByKey[entry.key]!),
    ];
  }

  Widget _buildPlayerStatCard(
    DMatchStatistic stat,
    Player? player,
    int index,
    List<Turn> playerTurns,
  ) {
    final color = _playerColors[index % _playerColors.length];
    final throws = [for (final turn in playerTurns) ...turn.thrws];
    final throwStats = _buildThrowStats(throws);

    final statsColumn = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatValue("3-Dart Avg", stat.average.toStringAsFixed(1)),
            _buildStatValue(
              "First 9",
              stat.firstNineAverage.toStringAsFixed(1),
            ),
            _buildStatValue(
              "Checkout",
              "${stat.checkoutPercentage.toStringAsFixed(1)}%",
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatValue("60+", stat.plus60.toString(), small: true),
            _buildStatValue("80+", stat.plus80.toString(), small: true),
            _buildStatValue("100+", stat.plus100.toString(), small: true),
            _buildStatValue("140+", stat.plus140.toString(), small: true),
            _buildStatValue("180", stat.plus180.toString(), small: true),
          ],
        ),
      ],
    );

    final heatMapSection = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("THROW DISPERSION", style: AppTheme.sectionLabel(fontSize: 10)),
          const SizedBox(height: 8),
          HeatMap(throwStats, throws),
        ],
      ),
    );

    return GlassContainer(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                player?.displayName.value ?? "Player",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 600) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: statsColumn),
                    const SizedBox(width: 20),
                    heatMapSection,
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  statsColumn,
                  const SizedBox(height: 16),
                  heatMapSection,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatValue(String label, String value, {bool small = false}) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white54, fontSize: small ? 11 : 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.monoMetric(
            color: Colors.white,
            fontSize: small ? 15 : 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(List<DMatchStatistic> stats, Map<int, Player> playerMap) {
    return Wrap(
      spacing: 18,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: stats.map((s) {
        final player = playerMap[s.playerId];
        final idx = stats.indexOf(s);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: _playerColors[idx % _playerColors.length],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              player?.displayName.value ?? "Player",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildRadarChart(
    List<DMatchStatistic> stats,
    Map<int, Player> playerMap,
  ) {
    return RadarChart(
      RadarChartData(
        radarShape: RadarShape.polygon,
        radarBackgroundColor: Colors.transparent,
        borderData: FlBorderData(show: false),
        radarBorderData: const BorderSide(color: Colors.white24, width: 1.5),
        tickBorderData: const BorderSide(color: Colors.white10, width: 1),
        gridBorderData: const BorderSide(color: Colors.white12, width: 1),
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
        titleTextStyle: const TextStyle(
          color: Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        dataSets: stats.map((stat) {
          final idx = stats.indexOf(stat);
          final color = _playerColors[idx % _playerColors.length];
          return RadarDataSet(
            fillColor: color.withValues(alpha: 0.22),
            borderColor: color,
            borderWidth: 2,
            entryRadius: 3,
            dataEntries: [
              RadarEntry(value: stat.average.clamp(0, 100)),
              RadarEntry(value: stat.firstNineAverage.clamp(0, 100)),
              RadarEntry(value: stat.checkoutPercentage.clamp(0, 100)),
              RadarEntry(value: (stat.plus100 * 10.0).clamp(0, 100)),
              RadarEntry(value: (stat.plus140 * 20.0).clamp(0, 100)),
            ],
          );
        }).toList(),
      ),
      duration: const Duration(milliseconds: 400),
    );
  }

  Widget _buildLineChart(
    List<DMatchStatistic> stats,
    Map<int, List<Turn>> turnData,
    Map<int, Player> playerMap,
  ) {
    if (turnData.isEmpty) {
      return const Center(
        child: Text(
          "No turn-by-turn data available",
          style: TextStyle(color: Colors.white54),
        ),
      );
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
        final score = (turns[i].score.value ?? 0).toDouble();
        spots.add(FlSpot(i.toDouble() + 1, score));
      }

      if (spots.isNotEmpty) {
        lineBarsData.add(
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.08),
            ),
          ),
        );
      }
    }

    maxX = (maxX < 5) ? 5 : maxX + 1;

    return LineChart(
      LineChartData(
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppTheme.surfaceElevated,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  'Turn ${spot.x.toInt()}\n${spot.y.toInt()} pts',
                  AppTheme.monoMetric(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }).toList();
            },
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: 30,
          verticalInterval: 1,
          getDrawingHorizontalLine: (value) {
            return const FlLine(color: Colors.white10, strokeWidth: 1);
          },
          getDrawingVerticalLine: (value) {
            return const FlLine(color: Colors.white10, strokeWidth: 1);
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value % 1 != 0 || value == 0 || value >= maxX) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    value.toInt().toString(),
                    style: AppTheme.monoMetric(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 60,
              reservedSize: 38,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: AppTheme.monoMetric(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.white12, width: 1),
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
