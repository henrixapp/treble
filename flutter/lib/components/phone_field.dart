import 'package:material_ui/material_ui.dart';
import '../generated/service.pb.dart';
import '../theme/app_theme.dart';

typedef ThrwSelect(int s, Multiplicity m);

class DartPhoneField extends StatefulWidget {
  final ThrwSelect thrwSelected;
  final double? width;

  const DartPhoneField({Key? key, required this.thrwSelected, this.width})
    : super(key: key);

  @override
  _DartPhoneFieldState createState() {
    return _DartPhoneFieldState();
  }
}

class _DartPhoneFieldState extends State<DartPhoneField> {
  int section = 10;
  Multiplicity multiplicity = Multiplicity.SINGLE;

  Widget buttons(int smaller, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: Iterable.generate(count, (i) => smaller + i)
            .map(
              (i) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.white.withValues(alpha: 0.05),
                      side: BorderSide(
                        color: multiplicity == Multiplicity.TREBLE
                            ? AppTheme.primaryCyan.withValues(alpha: 0.35)
                            : (multiplicity == Multiplicity.DOUBLE
                                  ? AppTheme.accentAmber.withValues(alpha: 0.35)
                                  : AppTheme.borderSubtle),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        section = i;
                      });
                      widget.thrwSelected(i, multiplicity);
                      setState(() {
                        multiplicity = Multiplicity.SINGLE;
                      });
                    },
                    child: Text(
                      "${i}${fromMultiplicityToString(multiplicity)}",
                      style: AppTheme.monoMetric(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final calcWidth =
        widget.width ??
        (isPortrait
            ? MediaQuery.of(context).size.width * 0.95
            : MediaQuery.of(context).size.width * 0.5);

    return Container(
      width: calcWidth,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buttons(1, 4),
                  buttons(5, 4),
                  buttons(9, 4),
                  buttons(13, 4),
                  buttons(17, 4),
                  Padding(
                    padding: const EdgeInsets.only(top: 2.5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2.5,
                            ),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                backgroundColor: AppTheme.boardGreen.withValues(
                                  alpha: 0.16,
                                ),
                                side: BorderSide(
                                  color: AppTheme.boardGreen.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                widget.thrwSelected(25, Multiplicity.SINGLE);
                              },
                              child: Text(
                                "25",
                                style: AppTheme.monoMetric(
                                  fontSize: 15,
                                  color: AppTheme.accentEmerald,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2.5,
                            ),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                backgroundColor: AppTheme.boardRed.withValues(
                                  alpha: 0.16,
                                ),
                                side: BorderSide(
                                  color: AppTheme.boardRed.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                widget.thrwSelected(25, Multiplicity.DOUBLE);
                              },
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  "50",
                                  style: AppTheme.monoMetric(
                                    fontSize: 15,
                                    color: AppTheme.accentCoral,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 62,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: multiplicity == Multiplicity.DOUBLE
                            ? AppTheme.accentAmber.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.06),
                        side: BorderSide(
                          color: multiplicity == Multiplicity.DOUBLE
                              ? AppTheme.accentAmber
                              : AppTheme.borderSubtle,
                          width: multiplicity == Multiplicity.DOUBLE ? 2 : 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          if (multiplicity != Multiplicity.DOUBLE) {
                            multiplicity = Multiplicity.DOUBLE;
                          } else {
                            multiplicity = Multiplicity.SINGLE;
                          }
                        });
                      },
                      child: Text(
                        "D",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: multiplicity == Multiplicity.DOUBLE
                              ? AppTheme.accentAmber
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: multiplicity == Multiplicity.TREBLE
                            ? AppTheme.primaryCyan.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.06),
                        side: BorderSide(
                          color: multiplicity == Multiplicity.TREBLE
                              ? AppTheme.primaryCyan
                              : AppTheme.borderSubtle,
                          width: multiplicity == Multiplicity.TREBLE ? 2 : 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          if (multiplicity != Multiplicity.TREBLE) {
                            multiplicity = Multiplicity.TREBLE;
                          } else {
                            multiplicity = Multiplicity.SINGLE;
                          }
                        });
                      },
                      child: Text(
                        "T",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: multiplicity == Multiplicity.TREBLE
                              ? AppTheme.primaryCyan
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2.5),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: Colors.white.withValues(alpha: 0.04),
                          side: const BorderSide(color: AppTheme.borderSubtle),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          widget.thrwSelected(0, Multiplicity.MISS);
                        },
                        child: Text(
                          "0",
                          style: AppTheme.monoMetric(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String fromMultiplicityToString(Multiplicity multiplicity) {
    if (multiplicity == Multiplicity.DOUBLE) {
      return "D";
    }
    if (multiplicity == Multiplicity.TREBLE) {
      return "T";
    }
    return "";
  }
}
