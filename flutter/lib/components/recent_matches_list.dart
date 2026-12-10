import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/classical_bloc.dart';
import '../engines/game_statistics.dart';
import '../model/db.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class _GameModeBadgeStyle {
  final String primaryText;
  final String secondaryText;
  final Color color;

  const _GameModeBadgeStyle({
    required this.primaryText,
    required this.secondaryText,
    required this.color,
  });
}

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

  _GameModeBadgeStyle _badgeStyleForMatch(RecentMatchDisplayInfo match) {
    final profile = GameStatRegistry.profileFor(match.gameType);
    final primaryText = match.gameType == GameStatRegistry.gameTypeX01
        ? '${match.baseScore}'
        : profile.shortCode;
    final (secondaryText, color) = switch (match.gameType) {
      GameStatRegistry.gameTypeX01 => (profile.displayName, AppTheme.primaryCyan),
      GameStatRegistry.gameTypeCricket => (
        profile.displayName,
        AppTheme.accentEmerald,
      ),
      GameStatRegistry.gameTypeHalfIt => (
        profile.displayName,
        AppTheme.accentAmber,
      ),
      GameStatRegistry.gameTypeCheckoutPractice => (
        'Checkout',
        AppTheme.accentCoral,
      ),
      GameStatRegistry.gameTypeAimAssessment => (
        'Aim',
        const Color(0xFFA855F7),
      ),
      _ => (profile.displayName, AppTheme.accentEmerald),
    };
    return _GameModeBadgeStyle(
      primaryText: primaryText,
      secondaryText: secondaryText,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RecentMatchDisplayInfo>>(
      future: _recentMatches,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildSkeletonList();
        }
        if (snapshot.hasError) {
          return Center(
            child: GlassContainer(
              width: 340,
              height: 160,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppTheme.accentCoral,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Unable to load match history",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${snapshot.error}",
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }

        final matches = snapshot.data ?? [];
        if (matches.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 32,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCyan.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.radar_rounded,
                          size: 34,
                          color: AppTheme.primaryCyan,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Step up to the oche",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "No matches recorded yet. Launch a local X01, Cricket, or Checkout session, or challenge an opponent online.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(context, '/newGame');
                              },
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 20,
                              ),
                              label: const Text("Start Game"),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, '/remoteLobby');
                            },
                            icon: const Icon(Icons.public_rounded, size: 18),
                            label: const Text("Online"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: matches.length,
          itemBuilder: (context, index) {
            final match = matches[index];
            final dateFormat = DateFormat('MMM d · HH:mm');
            final badgeStyle = _badgeStyleForMatch(match);

            return Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: GlassContainer(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: EdgeInsets.zero,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/specificMatchStatistics',
                        arguments: match,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          // Game Mode Badge
                          Container(
                            width: 64,
                            height: 54,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: badgeStyle.color.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: badgeStyle.color.withValues(alpha: 0.35),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  badgeStyle.primaryText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.monoMetric(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: badgeStyle.color,
                                  ),
                                ),
                                Text(
                                  badgeStyle.secondaryText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: Colors.white54,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Players & Winner Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        match.players
                                            .map((p) => p.displayName.value)
                                            .join(' vs '),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.2,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (match.isRemote) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        key: Key(
                                          'remote_badge_${match.matchId}',
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryCyan
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                            color: AppTheme.primaryCyan
                                                .withValues(alpha: 0.4),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            Icon(
                                              Icons.public_rounded,
                                              color: AppTheme.primaryCyan,
                                              size: 11,
                                            ),
                                            SizedBox(width: 3),
                                            Text(
                                              "REMOTE",
                                              style: TextStyle(
                                                color: AppTheme.primaryCyan,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      dateFormat.format(match.date),
                                      style: AppTheme.monoMetric(
                                        fontSize: 12,
                                        color: Colors.white54,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (match.winner != null) ...[
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.accentAmber
                                              .withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.emoji_events_rounded,
                                              color: AppTheme.accentAmber,
                                              size: 12,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              match.winner!.displayName.value,
                                              style: const TextStyle(
                                                color: AppTheme.accentAmber,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white38,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: 4,
      itemBuilder: (context, index) {
        return GlassContainer(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(16),
          height: 86,
          child: Row(
            children: [
              Container(
                width: 60,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 140,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 90,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
