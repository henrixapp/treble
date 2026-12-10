import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'dartboard.dart';

class HeatMap extends StatefulWidget {
  final List<ThrwStats> thrwsStatistics;
  final List<Thrw> darts;

  HeatMap(this.thrwsStatistics, this.darts);

  @override
  State<StatefulWidget> createState() {
    return HeatMapState();
  }
}

class HeatMapState extends State<HeatMap> {
  @override
  Widget build(BuildContext context) {
    if (widget.thrwsStatistics.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.blur_circular_rounded,
                size: 36,
                color: Colors.white24,
              ),
              const SizedBox(height: 8),
              Text(
                "No throw dispersion data yet",
                style: AppTheme.sectionLabel(color: Colors.white38),
              ),
            ],
          ),
        ),
      );
    }

    final maxScore = widget.thrwsStatistics
        .reduce((curr, next) => curr.count > next.count ? curr : next)
        .count;

    final Map<String, Color> mess = {};

    for (int i = 0; i < 20; i++) {
      final j = order[i];
      mess["${j}_1"] = const Color(0xFF0EA5E9).withAlpha(40);
      mess["${j}_2"] = const Color(0xFF0EA5E9).withAlpha(40);
      mess["${j}_3"] = const Color(0xFF0EA5E9).withAlpha(40);

      if (i % 2 == 1) {
        mess["${j}_1_b"] = AppTheme.boardBlack;
        mess["${j}_2_b"] = AppTheme.boardRed.withValues(alpha: 0.7);
        mess["${j}_3_b"] = AppTheme.boardRed.withValues(alpha: 0.7);
      } else {
        mess["${j}_1_b"] = const Color(0xFF283040);
        mess["${j}_2_b"] = AppTheme.boardGreen.withValues(alpha: 0.7);
        mess["${j}_3_b"] = AppTheme.boardGreen.withValues(alpha: 0.7);
      }
    }

    mess["25_1_b"] = AppTheme.boardGreen;
    mess["25_2_b"] = AppTheme.boardRed;
    mess["0_0"] = AppTheme.accentAmber;

    for (final element in widget.thrwsStatistics) {
      final intensity = (element.count) / (maxScore + 0.1);
      mess["${element.thrw.section.value}_${element.thrw.multiplicity.value}"] =
          Color.lerp(
            AppTheme.primaryCyan,
            AppTheme.accentCoral,
            intensity,
          )!.withAlpha(170);
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Center(
        child: CustomPaint(
          size: const Size(240, 240),
          foregroundPainter: LinePainter(mess, 265, widget.darts),
        ),
      ),
    );
  }
}
