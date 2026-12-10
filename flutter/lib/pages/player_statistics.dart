import 'dart:math';

import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/components/heatmap.dart';
import 'package:treble/engines/game_statistics.dart';
import 'package:treble/model/db.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../components/glass_container.dart';
import '../components/treble_app_bar_title.dart';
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
  int _selectedGameType = GameStatRegistry.gameTypeX01;
  int _selectedLimit = 0; // 0 means all time
  int? _selectedLegStart = 501;
  int? _selectedInType = 0;
  int? _selectedOutType = 1;
  int? _selectedCricketNeededToOpen; // null = All
  String? _selectedCricketTargets; // null = All, 'standard' = 20..15+Bull
  bool _showMissMmProgression = false;

  String _avatarLink = "start";

  bool get isEditing => widget.isEditing;

  List<DMatchStatistic> _filteredMatchStats(
    List<dynamic> rawStats,
    int gameType,
  ) {
    var matchStats = rawStats.cast<DMatchStatistic>();
    if (matchStats.isEmpty) return const [];

    var filtered = matchStats.where((s) {
      if (gameType == GameStatRegistry.gameTypeX01) {
        if (_selectedLegStart != null && s.legStart != _selectedLegStart) {
          return false;
        }
        if (_selectedInType != null && s.inType != _selectedInType) {
          return false;
        }
        if (_selectedOutType != null && s.outType != _selectedOutType) {
          return false;
        }
      } else if (gameType == GameStatRegistry.gameTypeCricket) {
        final cfg = GameStatRegistry.decodeJsonMap(s.modeConfig);
        if (_selectedCricketNeededToOpen != null &&
            (cfg['neededToOpen'] as num?)?.toInt() !=
                _selectedCricketNeededToOpen) {
          return false;
        }
        if (_selectedCricketTargets == 'standard') {
          final targets = (cfg['targets'] as List?)
                  ?.whereType<num>()
                  .map((e) => e.toInt())
                  .toSet() ??
              const <int>{};
          const standard = {20, 19, 18, 17, 16, 15, 25};
          if (targets.length != standard.length ||
              !targets.containsAll(standard)) {
            return false;
          }
        }
      }
      return true;
    }).toList();

    if (_selectedLimit > 0) {
      filtered = filtered.take(_selectedLimit).toList();
    }
    return filtered;
  }

  Map<String, double> computeStats(
    List<dynamic> rawStats,
    int gameType,
  ) {
    final filtered = _filteredMatchStats(rawStats, gameType);
    if (filtered.isEmpty) return {};
    return GameStatRegistry.aggregateMatchStats(gameType, filtered);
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
        title: TrebleAppBarTitle(
          title: widget.player?.displayName.value ?? "Player Analytics",
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: BlocBuilder<PlayersStatBloc, PlayersStat>(
            builder: (context, state) {
              if (state is PlayersStatisticsState) {
                final activeGameType = state.gameType;
                final profile = GameStatRegistry.profileFor(activeGameType);
                final filteredMatches =
                    _filteredMatchStats(state.matchStats, activeGameType);
                var stats = computeStats(state.matchStats, activeGameType);
                return ListView(
                  padding: const EdgeInsets.all(14.0),
                  children: [
                    // Game Mode Selector
                    GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("GAME MODE", style: AppTheme.sectionLabel()),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: GameStatRegistry.careerProfiles.map((p) {
                              final selected = p.gameType == _selectedGameType;
                              return ChoiceChip(
                                label: Text(p.displayName),
                                selected: selected,
                                selectedColor:
                                    AppTheme.primaryCyan.withValues(alpha: 0.25),
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.05),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? AppTheme.primaryCyan
                                      : Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                                side: BorderSide(
                                  color: selected
                                      ? AppTheme.primaryCyan
                                      : AppTheme.borderSubtle,
                                ),
                                onSelected: (_) {
                                  if (_selectedGameType == p.gameType) return;
                                  setState(() {
                                    _selectedGameType = p.gameType;
                                  });
                                  context.read<PlayersStatBloc>().add(
                                        PlayersStatisticsEvent(
                                          state.player,
                                          gameType: p.gameType,
                                        ),
                                      );
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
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
                              if (activeGameType ==
                                  GameStatRegistry.gameTypeX01) ...[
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
                              if (activeGameType ==
                                  GameStatRegistry.gameTypeCricket) ...[
                                _buildFilterDropdown<int?>(
                                  label: "Open",
                                  value: _selectedCricketNeededToOpen,
                                  items: const [
                                    DropdownMenuItem(
                                      value: null,
                                      child: Text("Any Marks"),
                                    ),
                                    DropdownMenuItem(
                                      value: 3,
                                      child: Text("3 Marks"),
                                    ),
                                    DropdownMenuItem(
                                      value: 2,
                                      child: Text("2 Marks"),
                                    ),
                                    DropdownMenuItem(
                                      value: 1,
                                      child: Text("1 Mark"),
                                    ),
                                  ],
                                  onChanged: (v) => setState(
                                      () => _selectedCricketNeededToOpen = v),
                                ),
                                _buildFilterDropdown<String?>(
                                  label: "Targets",
                                  value: _selectedCricketTargets,
                                  items: const [
                                    DropdownMenuItem(
                                      value: null,
                                      child: Text("All Targets"),
                                    ),
                                    DropdownMenuItem(
                                      value: 'standard',
                                      child: Text("Standard (15–20 + Bull)"),
                                    ),
                                  ],
                                  onChanged: (v) => setState(
                                      () => _selectedCricketTargets = v),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (stats.isNotEmpty)
                      _buildCareerSummaryCard(profile, stats)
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
                            Text(
                              "No ${profile.displayName} matches recorded for the selected filters yet.",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (activeGameType ==
                            GameStatRegistry.gameTypeAimAssessment &&
                        filteredMatches.isNotEmpty)
                      _buildAimProgressionCard(filteredMatches),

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

  Widget _buildCareerSummaryCard(
    GameModeStatProfile profile,
    Map<String, double> stats,
  ) {
    final cardDescriptors = profile.cardDescriptors;
    final primary = cardDescriptors.take(3).toList();
    final secondary = cardDescriptors.skip(3).toList();
    final accents = [
      AppTheme.primaryCyan,
      AppTheme.accentEmerald,
      AppTheme.accentAmber,
    ];
    final icons = [
      Icons.analytics_outlined,
      Icons.bolt_rounded,
      Icons.adjust_rounded,
    ];

    return GlassContainer(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "${profile.displayName.toUpperCase()} SUMMARY",
                  style: AppTheme.sectionLabel(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "${stats["count"]?.toInt() ?? 0} matches analyzed",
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
              for (int i = 0; i < primary.length; i++)
                Expanded(
                  child: _buildStatItem(
                    primary[i].label,
                    primary[i].formatValue(stats[primary[i].key]),
                    icons[i % icons.length],
                    accents[i % accents.length],
                  ),
                ),
            ],
          ),
          if (secondary.isNotEmpty) ...[
            const Divider(height: 36),
            Text(
              "KEY HIGHLIGHTS",
              style: AppTheme.sectionLabel(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10.0,
              runSpacing: 10.0,
              alignment: WrapAlignment.center,
              children: secondary.map((d) {
                final val = (stats[d.key] ?? 0).toInt();
                return _buildMiniStat(
                  d.shortLabel,
                  val,
                  highlight: !d.isGoldWhenPositive && val > 0,
                  isGold: d.isGoldWhenPositive,
                );
              }).toList(),
            ),
          ],
        ],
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

  Widget _buildAimProgressionCard(List<DMatchStatistic> matches) {
    final chronological = [...matches]
      ..sort((a, b) => a.date.compareTo(b.date));
    final dateFmt = DateFormat('MMM d');

    final aimScoreDesc = GameStatRegistry.aimAssessmentProfile
        .descriptorFor('aim_score')!;
    final resultScoreDesc = GameStatRegistry.aimAssessmentProfile
        .descriptorFor('result_score')!;
    final avgMissDesc = GameStatRegistry.aimAssessmentProfile
        .descriptorFor('avg_miss_mm')!;

    final points = <({
      DateTime date,
      double aimScore,
      double resultScore,
      double avgMissMm,
      String grade,
    })>[];

    for (final m in chronological) {
      final extra = GameStatRegistry.decodeJsonMap(m.extraStats);
      final aimScore =
          aimScoreDesc.readFromMatchStat(m, decodedExtra: extra)?.toDouble() ??
          m.average;
      final resultScore =
          resultScoreDesc
              .readFromMatchStat(m, decodedExtra: extra)
              ?.toDouble() ??
          0.0;
      final avgMiss =
          avgMissDesc.readFromMatchStat(m, decodedExtra: extra)?.toDouble() ??
          0.0;
      final grade = (extra['aim_grade'] as String?) ?? '-';
      points.add((
        date: m.date,
        aimScore: aimScore,
        resultScore: resultScore,
        avgMissMm: avgMiss,
        grade: grade,
      ));
    }

    final firstVal = _showMissMmProgression
        ? points.first.avgMissMm
        : points.first.aimScore;
    final latestVal = _showMissMmProgression
        ? points.last.avgMissMm
        : points.last.aimScore;
    final delta = latestVal - firstVal;
    final bestVal = _showMissMmProgression
        ? points.map((p) => p.avgMissMm).reduce(min)
        : points.map((p) => p.aimScore).reduce(max);

    final spots = <FlSpot>[
      for (int i = 0; i < points.length; i++)
        FlSpot(
          i.toDouble() + 1,
          _showMissMmProgression ? points[i].avgMissMm : points[i].aimScore,
        ),
    ];

    final maxDataY = spots.map((s) => s.y).reduce(max);
    final maxY = _showMissMmProgression
        ? max(20.0, (maxDataY * 1.2).ceilToDouble())
        : 100.0;
    final maxX = max(2.0, points.length.toDouble());
    final lineColor = _showMissMmProgression
        ? AppTheme.accentEmerald
        : AppTheme.primaryCyan;

    final deltaPositiveIsGood =
        _showMissMmProgression ? delta <= 0 : delta >= 0;
    final deltaPrefix = delta >= 0 ? '+' : '';
    final unit = _showMissMmProgression ? ' mm' : '';

    return GlassContainer(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "AIM PROGRESSION",
                  style: AppTheme.sectionLabel(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              SegmentedButton<bool>(
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  textStyle: WidgetStateProperty.all(
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
                segments: const [
                  ButtonSegment(value: false, label: Text("Score")),
                  ButtonSegment(value: true, label: Text("Miss mm")),
                ],
                selected: {_showMissMmProgression},
                onSelectionChanged: (s) {
                  setState(() => _showMissMmProgression = s.first);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              Text(
                "Latest: ${latestVal.toStringAsFixed(1)}$unit (${points.last.grade}) · Result: ${points.last.resultScore.toStringAsFixed(1)}",
                style: AppTheme.monoMetric(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                "Best: ${bestVal.toStringAsFixed(1)}$unit",
                style: AppTheme.monoMetric(
                  fontSize: 12,
                  color: AppTheme.primaryCyan,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (points.length > 1)
                Text(
                  "Trend: $deltaPrefix${delta.toStringAsFixed(1)}$unit",
                  style: AppTheme.monoMetric(
                    fontSize: 12,
                    color: deltaPositiveIsGood
                        ? AppTheme.accentEmerald
                        : AppTheme.accentCoral,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minX: 1,
                maxX: maxX,
                minY: 0,
                maxY: maxY,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppTheme.surfaceElevated,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final idx = (spot.x.toInt() - 1).clamp(
                          0,
                          points.length - 1,
                        );
                        final pt = points[idx];
                        return LineTooltipItem(
                          '${dateFmt.format(pt.date)} (${pt.grade})\n'
                          'Aim: ${pt.aimScore.toStringAsFixed(1)} · Result: ${pt.resultScore.toStringAsFixed(1)} · ${pt.avgMissMm.toStringAsFixed(1)} mm',
                          AppTheme.monoMetric(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _showMissMmProgression ? (maxY / 4) : 25,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Colors.white10, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        if (value % 1 != 0) return const SizedBox.shrink();
                        final idx = value.toInt() - 1;
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Text(
                            '#${idx + 1}',
                            style: AppTheme.monoMetric(
                              color: Colors.white54,
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      interval: _showMissMmProgression ? (maxY / 4) : 25,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: AppTheme.monoMetric(
                            color: Colors.white54,
                            fontSize: 10,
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
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: lineColor,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: lineColor.withValues(alpha: 0.10),
                    ),
                  ),
                ],
              ),
              duration: const Duration(milliseconds: 350),
            ),
          ),
        ],
      ),
    );
  }
}
