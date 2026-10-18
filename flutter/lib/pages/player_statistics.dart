import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/components/heatmap.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../components/glass_container.dart';
import '../theme/app_theme.dart';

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
  int _selectedLimit = 0; // 0 means all time
  int? _selectedLegStart = 501;
  int? _selectedInType = 0;
  int? _selectedOutType = 1;

  String _avatarLink = "start";

  bool get isEditing => widget.isEditing;

  Map<String, double> computeStats(List<dynamic> rawStats) {
    var matchStats = rawStats.cast<DMatchStatistic>();
    if (matchStats.isEmpty) return {};

    var filtered = matchStats.where((s) {
      if (_selectedLegStart != null && s.legStart != _selectedLegStart) {
        return false;
      }
      if (_selectedInType != null && s.inType != _selectedInType) return false;
      if (_selectedOutType != null && s.outType != _selectedOutType) {
        return false;
      }
      return true;
    }).toList();

    if (_selectedLimit > 0) {
      filtered = filtered.take(_selectedLimit).toList();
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
      "count": count.toDouble(),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (widget.player != null && _avatarLink == "start") {
      _avatarLink = widget.player!.avatarLink.value;
    }
    if (_avatarLink == "start") {
      _avatarLink = "";
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.player?.displayName.value ?? "Player Analytics"),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: BlocBuilder<PlayersStatBloc, PlayersStat>(
            builder: (context, state) {
              if (state is PlayersStatisticsState) {
                var stats = computeStats(state.matchStats);
                return ListView(
                  padding: const EdgeInsets.all(14.0),
                  children: [
                    // Inline Filter Bar
                    GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("FILTER TELEMETRY", style: AppTheme.sectionLabel()),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildFilterDropdown<int>(
                                label: "Sample",
                                value: _selectedLimit,
                                items: const [
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text("All Time"),
                                  ),
                                  DropdownMenuItem(
                                    value: 10,
                                    child: Text("Last 10"),
                                  ),
                                  DropdownMenuItem(
                                    value: 5,
                                    child: Text("Last 5"),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedLimit = v ?? 0),
                              ),
                              _buildFilterDropdown<int?>(
                                label: "Format",
                                value: _selectedLegStart,
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text("All X01"),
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
                                onChanged: (v) =>
                                    setState(() => _selectedLegStart = v),
                              ),
                              _buildFilterDropdown<int?>(
                                label: "In",
                                value: _selectedInType,
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text("Any In"),
                                  ),
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text("Single In"),
                                  ),
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text("Double In"),
                                  ),
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text("Master In"),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedInType = v),
                              ),
                              _buildFilterDropdown<int?>(
                                label: "Out",
                                value: _selectedOutType,
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text("Any Out"),
                                  ),
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text("Single Out"),
                                  ),
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text("Double Out"),
                                  ),
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text("Master Out"),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedOutType = v),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (stats.isNotEmpty)
                      GlassContainer(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "PERFORMANCE SUMMARY",
                                  style: AppTheme.sectionLabel(),
                                ),
                                Text(
                                  "${stats["count"]!.toInt()} matches analyzed",
                                  style: AppTheme.monoMetric(
                                    fontSize: 12,
                                    color: AppTheme.primaryCyan,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem(
                                  "3-Dart Avg",
                                  stats["average"]!.toStringAsFixed(2),
                                  Icons.analytics_outlined,
                                  AppTheme.primaryCyan,
                                ),
                                _buildStatItem(
                                  "First 9 Avg",
                                  stats["firstNine"]!.toStringAsFixed(2),
                                  Icons.filter_9_rounded,
                                  AppTheme.accentEmerald,
                                ),
                                _buildStatItem(
                                  "Checkout",
                                  "${stats["checkout"]!.toStringAsFixed(1)}%",
                                  Icons.adjust_rounded,
                                  AppTheme.accentAmber,
                                ),
                              ],
                            ),
                            const Divider(height: 36),
                            Text(
                              "HIGH-SCORING VISITS",
                              style: AppTheme.sectionLabel(),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10.0,
                              runSpacing: 10.0,
                              alignment: WrapAlignment.center,
                              children: [
                                _buildMiniStat("60+", stats["plus60"]!.toInt()),
                                _buildMiniStat("80+", stats["plus80"]!.toInt()),
                                _buildMiniStat(
                                  "100+",
                                  stats["plus100"]!.toInt(),
                                  highlight: true,
                                ),
                                _buildMiniStat(
                                  "120+",
                                  stats["plus120"]!.toInt(),
                                  highlight: true,
                                ),
                                _buildMiniStat(
                                  "140+",
                                  stats["plus140"]!.toInt(),
                                  highlight: true,
                                ),
                                _buildMiniStat(
                                  "180",
                                  stats["plus180"]!.toInt(),
                                  isGold: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    else
                      GlassContainer(
                        padding: const EdgeInsets.all(28.0),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.filter_alt_off_outlined,
                              size: 36,
                              color: Colors.white38,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "No records match these filters",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Try selecting 'All X01' or 'Any Out' above to view all recorded matches.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),

                    GlassContainer(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "THROW DISPERSION HEATMAP",
                            style: AppTheme.sectionLabel(),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: HeatMap(
                              state.thrwsStatistics,
                              state.thrownDarts,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          dropdownColor: AppTheme.surfaceElevated,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String title,
    String value,
    IconData icon,
    Color accentColor,
  ) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accentColor, size: 20),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: AppTheme.scoreDisplay(fontSize: 24, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white60,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniStat(
    String title,
    int count, {
    bool highlight = false,
    bool isGold = false,
  }) {
    final color = isGold
        ? AppTheme.accentAmber
        : (highlight ? AppTheme.primaryCyan : Colors.white70);

    return Container(
      width: 92,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isGold
            ? AppTheme.accentAmber.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isGold
              ? AppTheme.accentAmber.withValues(alpha: 0.4)
              : AppTheme.borderSubtle,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count.toString(),
            style: AppTheme.monoMetric(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
