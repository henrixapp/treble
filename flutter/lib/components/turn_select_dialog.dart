import 'dart:math';

import 'package:treble/components/phone_field.dart';
import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/dartboard/dartboard_bloc.dart';
import '../data/repositories/dartboard_repository.dart';
import '../engines/aim_assessment.dart';
import '../engines/game_logic_engine.dart';
import '../generated/service.pb.dart';
import '../theme/app_theme.dart';
import 'dartboard.dart';
import 'glass_container.dart';

typedef TurnSelect = void Function(List<Thrw> t);
typedef ThrwSelect = void Function(Thrw t);
typedef Hinter = List<String> Function(List<Thrw> t);

/// Unified Turn Input component handling 3-dart scoring, auto-ingestion,
/// slot corrections, and responsive keypad/dartboard layouts.
class TurnDialogSelect extends StatefulWidget {
  final TurnSelect turnSelect;
  final TurnSelect syncThrws;
  final ThrwSelect? selectAlternative;
  final List<Thrw> thrws;
  final Hinter hints;
  final List<Thrw> alternatives;
  final int? remainingScore;
  final InOutType? outType;
  final InOutType? inType;
  final double? width;
  final double? maxHeight;
  final GameLogicEngine? engine;
  final Mtch? match;
  final List<Score>? scoreBoard;
  final bool? isConnected;
  final bool showBoardToggle;

  const TurnDialogSelect({
    Key? key,
    required this.turnSelect,
    required this.hints,
    required this.thrws,
    required this.syncThrws,
    this.alternatives = const [],
    this.selectAlternative,
    this.remainingScore,
    this.outType = InOutType.double,
    this.inType = InOutType.single,
    this.width,
    this.maxHeight,
    this.engine,
    this.match,
    this.scoreBoard,
    this.isConnected,
    this.showBoardToggle = true,
  }) : super(key: key);

  @override
  _TurnDialogSelectState createState() => _TurnDialogSelectState();
}

typedef TurnInput = TurnDialogSelect;

class _TurnDialogSelectState extends State<TurnDialogSelect> {
  int? _selectedSlot;
  bool? _showBoardVisualizer;

  int? get _currentDartIndex {
    if (_isBust() || _isCheckout() || widget.thrws.length >= 3) {
      return null;
    }
    return widget.thrws.length;
  }

  bool _resolveIsConnected(BuildContext context) {
    if (widget.isConnected != null) {
      return widget.isConnected!;
    }
    try {
      final dartboardBloc = BlocProvider.of<DartboardBloc>(context);
      return dartboardBloc.state.connectionState ==
          BoardConnectionState.connected;
    } catch (_) {
      return false;
    }
  }

  bool _isVisualizerActive(bool connected) {
    if (!widget.showBoardToggle) {
      return false;
    }
    if (_showBoardVisualizer != null) {
      return _showBoardVisualizer!;
    }
    return connected;
  }

  @override
  void didUpdateWidget(covariant TurnDialogSelect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thrws.isNotEmpty && widget.thrws.isEmpty) {
      _showBoardVisualizer = null;
      _selectedSlot = null;
    }
    if (oldWidget.thrws.length != widget.thrws.length) {
      _selectedSlot = null;
    }
    if (oldWidget.isConnected != widget.isConnected) {
      _showBoardVisualizer = null;
    }
  }

  int _calculateTurnScore() {
    if (widget.engine != null) {
      return widget.engine!.calculateTurnScore(
        widget.thrws,
        match: widget.match,
        scoreBoard: widget.scoreBoard,
        remainingScore: widget.remainingScore,
      );
    }
    int sum = 0;
    for (var t in widget.thrws) {
      sum += t.simpleScore();
    }
    return sum;
  }

  bool _isCheckout() {
    if (widget.engine != null) {
      return widget.engine!.isCheckout(
        widget.thrws,
        match: widget.match,
        scoreBoard: widget.scoreBoard,
        remainingScore: widget.remainingScore,
      );
    }
    if (widget.remainingScore == null || widget.thrws.isEmpty) return false;
    int score = widget.remainingScore!;
    for (int i = 0; i < widget.thrws.length; i++) {
      var t = widget.thrws[i];
      score -= t.simpleScore();
      if (score == 0) {
        if (widget.outType == InOutType.double) {
          return t.multiplicity == Multiplicity.DOUBLE;
        }
        if (widget.outType == InOutType.master) {
          return t.multiplicity == Multiplicity.DOUBLE ||
              t.multiplicity == Multiplicity.TREBLE;
        }
        return true;
      }
    }
    return false;
  }

  bool _isBust() {
    if (widget.engine != null) {
      return widget.engine!.isBust(
        widget.thrws,
        match: widget.match,
        scoreBoard: widget.scoreBoard,
        remainingScore: widget.remainingScore,
      );
    }
    if (widget.remainingScore == null || widget.thrws.isEmpty) return false;
    int score = widget.remainingScore!;
    for (int i = 0; i < widget.thrws.length; i++) {
      var t = widget.thrws[i];
      score -= t.simpleScore();
      if (score < 0) return true;
      if (score == 1 && widget.outType != InOutType.single) return true;
      if (score == 0) {
        if (widget.outType == InOutType.double &&
            t.multiplicity != Multiplicity.DOUBLE) {
          return true;
        }
        if (widget.outType == InOutType.master &&
            t.multiplicity == Multiplicity.SINGLE) {
          return true;
        }
      }
    }
    return false;
  }

  String _formatThrw(Thrw t) {
    if (t.multiplicity == Multiplicity.MISS || t.section.value == 0) {
      return "Miss";
    }
    if (t.section.value == 25) {
      return t.multiplicity == Multiplicity.DOUBLE ? "50" : "25";
    }
    final mult = t.multiplicity == Multiplicity.TREBLE
        ? "T"
        : (t.multiplicity == Multiplicity.DOUBLE ? "D" : "");
    return "$mult${t.section.value}";
  }

  void _onDartEntered(int s, Multiplicity m) {
    final newThrw = Thrw(
      id: drift.Value<int>.absent(),
      multiplicity: m,
      section: s,
      turnId: null,
    );

    widget.selectAlternative?.call(newThrw);

    List<Thrw> newThrws = List<Thrw>.from(widget.thrws);
    if (_selectedSlot != null && _selectedSlot! < newThrws.length) {
      newThrws[_selectedSlot!] = newThrw;
    } else if (newThrws.length < 3 && !_isBust() && !_isCheckout()) {
      newThrws.add(newThrw);
    }

    widget.syncThrws(newThrws);

    setState(() {
      _selectedSlot = null;
    });
  }

  void _onUndo() {
    if (widget.thrws.isEmpty) return;

    List<Thrw> newThrws = List<Thrw>.from(widget.thrws);
    if (_selectedSlot != null && _selectedSlot! < newThrws.length) {
      newThrws.removeAt(_selectedSlot!);
    } else {
      newThrws.removeLast();
    }

    widget.syncThrws(newThrws);
    setState(() {
      _selectedSlot = null;
    });
  }

  void _onClearAll() {
    widget.thrws.clear();
    widget.syncThrws([]);
    setState(() {
      _selectedSlot = null;
      _showBoardVisualizer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final connected = _resolveIsConnected(context);
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final screenSize = MediaQuery.of(context).size;
    final calcWidth =
        widget.width ??
        (isPortrait ? screenSize.width * 0.96 : screenSize.width * 0.48);
    final availHeight =
        widget.maxHeight ?? (screenSize.height * (isPortrait ? 0.56 : 0.86));
    final isShortLandscape = !isPortrait && availHeight < 340.0;
    final isVisualizerActive =
        isShortLandscape && _showBoardVisualizer == null
            ? false
            : _isVisualizerActive(connected);
    final isBust = _isBust();
    final isCheckout = _isCheckout();
    final turnScore = _calculateTurnScore();
    final isTabletPane = calcWidth >= 460.0 && availHeight >= 480.0;
    final maxBoardCap = isTabletPane ? 400.0 : 240.0;
    final maxBoardFromHeight = max(120.0, availHeight - 196.0);
    final boardSize = min(
      calcWidth - 32.0,
      min(maxBoardFromHeight, maxBoardCap),
    ).clamp(120.0, maxBoardCap);
    final boardScale = 57800.0 / (boardSize * 0.95);
    final boardContainerHeight = boardSize + 20.0;
    final hintsList = widget.hints(widget.thrws);
    final throwScores = widget.engine != null
        ? widget.engine!.calculateThrowScores(
            widget.thrws,
            match: widget.match,
            scoreBoard: widget.scoreBoard,
            remainingScore: widget.remainingScore,
          )
        : widget.thrws.map((t) => t.simpleScore()).toList();

    return SizedBox(
      width: calcWidth,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Status Badge: Turn Score, Bust, Checkout, and Visualizer Toggle
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 4.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isBust
                          ? Colors.redAccent.withValues(alpha: 0.22)
                          : (isCheckout
                                ? Colors.greenAccent.withValues(alpha: 0.22)
                                : Colors.white.withValues(alpha: 0.06)),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isBust
                            ? Colors.redAccent
                            : (isCheckout
                                  ? Colors.greenAccent
                                  : AppTheme.borderSubtle),
                      ),
                    ),
                    child: Text(
                      isBust
                          ? "BUST (0 pts)"
                          : (isCheckout
                                ? "CHECKOUT! ($turnScore pts)"
                                : "Turn Score: $turnScore"),
                      style: AppTheme.monoMetric(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isBust
                            ? Colors.redAccent
                            : (isCheckout ? Colors.greenAccent : Colors.white),
                      ),
                    ),
                  ),
                  if (widget.showBoardToggle)
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.06),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: AppTheme.borderSubtle),
                        ),
                      ),
                      icon: Icon(
                        isVisualizerActive
                            ? Icons.dialpad_rounded
                            : Icons.radar_rounded,
                        size: 18,
                        color: Colors.cyanAccent,
                      ),
                      tooltip: isVisualizerActive
                          ? "Show Keypad"
                          : "Show Dartboard",
                      onPressed: () {
                        setState(() {
                          _showBoardVisualizer = !isVisualizerActive;
                        });
                      },
                    ),
                ],
              ),
            ),

            // Visual Slot Cards (Dart 1, Dart 2, Dart 3)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 4.0,
              ),
              child: Row(
                children: [0, 1, 2].map((int index) {
                  final isOccupied = index < widget.thrws.length;
                  final isCurrentFocus = _selectedSlot != null
                      ? _selectedSlot == index
                      : _currentDartIndex == index;
                  final isBustDart = isBust && index == widget.thrws.length - 1;
                  final thrw = isOccupied ? widget.thrws[index] : null;
                  final hintText =
                      (index < hintsList.length && hintsList[index].isNotEmpty)
                      ? hintsList[index]
                      : "--";

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() {
                            if (index < widget.thrws.length) {
                              _selectedSlot = index;
                            } else {
                              _selectedSlot = null;
                            }
                            _showBoardVisualizer = false;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isBustDart
                                ? Colors.red.withValues(alpha: 0.22)
                                : (isCurrentFocus
                                      ? Colors.cyan.withValues(alpha: 0.16)
                                      : AppTheme.surfaceSlate.withValues(
                                          alpha: 0.65,
                                        )),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isBustDart
                                  ? Colors.redAccent
                                  : (isCurrentFocus
                                        ? Colors.cyanAccent
                                        : (isOccupied
                                              ? Colors.white30
                                              : AppTheme.borderSubtle)),
                              width: (isCurrentFocus || isBustDart) ? 1.8 : 1.0,
                            ),
                            boxShadow: isCurrentFocus
                                ? [
                                    BoxShadow(
                                      color: Colors.cyanAccent.withValues(
                                        alpha: 0.14,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Dart ${index + 1}",
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 0.2,
                                  color: isBustDart
                                      ? Colors.redAccent
                                      : (isCurrentFocus
                                            ? Colors.cyanAccent
                                            : Colors.white54),
                                  fontWeight: (isCurrentFocus || isBustDart)
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isOccupied ? _formatThrw(thrw!) : hintText,
                                style: AppTheme.monoMetric(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: isOccupied
                                      ? (isBust
                                            ? Colors.redAccent
                                            : Colors.white)
                                      : Colors.white38,
                                ).copyWith(
                                  fontStyle: isOccupied
                                      ? FontStyle.normal
                                      : FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 2),
                              if (widget.engine is AimAssessmentEngine &&
                                  widget.match != null &&
                                  widget.scoreBoard != null)
                                GestureDetector(
                                  onTap: () => _onEditIntendedTarget(index),
                                  child: Builder(
                                    builder: (context) {
                                      final aimEngine =
                                          widget.engine as AimAssessmentEngine;
                                      final currP = aimEngine.currentPlayer(
                                        widget.match,
                                        widget.scoreBoard!,
                                      );
                                      final intended = aimEngine
                                          .intendedTargetForPendingSlot(
                                            widget.match!,
                                            widget.scoreBoard!,
                                            currP,
                                            widget.thrws,
                                            index,
                                          );
                                      final isOverridden =
                                          aimEngine.pendingSlotOverride(index) !=
                                          null;
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isOverridden
                                              ? Colors.amber.withValues(
                                                  alpha: 0.18,
                                                )
                                              : Colors.white.withValues(
                                                  alpha: 0.06,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          "Aim: ${intended?.label ?? hintText} ✎",
                                          style: AppTheme.monoMetric(
                                            fontSize: 10,
                                            color: isOverridden
                                                ? Colors.amberAccent
                                                : Colors.cyanAccent,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                )
                              else
                                Text(
                                  isOccupied
                                      ? "${(index < throwScores.length) ? throwScores[index] : thrw!.simpleScore()} pts"
                                      : "hint",
                                  style: AppTheme.monoMetric(
                                    fontSize: 10,
                                    color: isOccupied
                                        ? Colors.white70
                                        : Colors.white24,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Action Controls: Undo/Backspace, Clear All, and Submit
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 6.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                            onPressed: widget.thrws.isNotEmpty ? _onUndo : null,
                            icon: const Icon(Icons.backspace_outlined, size: 15),
                            label: const Text("Undo"),
                          ),
                          const SizedBox(width: 6),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                            onPressed:
                                widget.thrws.isNotEmpty ? _onClearAll : null,
                            child: const Text("Clear"),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyanAccent,
                      foregroundColor: const Color(0xFF061018),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    onPressed: widget.thrws.isNotEmpty
                        ? () => _handleSubmitPressed()
                        : null,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text(
                      "Submit",
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),

            // Dartboard Visualizer or Phone Keypad
            if (isVisualizerActive)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                child: GlassContainer(
                  height: boardContainerHeight,
                  child: Center(
                    child: SizedBox(
                      width: boardSize,
                      height: boardSize,
                      child: CustomPaint(
                        size: Size(boardSize, boardSize),
                        foregroundPainter: LinePainter(
                          {},
                          boardScale,
                          widget.alternatives.isNotEmpty
                              ? widget.alternatives
                              : widget.thrws,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              DartPhoneField(thrwSelected: _onDartEntered, width: calcWidth),
          ],
        ),
      ),
    );
  }

  Future<void> _onEditIntendedTarget(int slotIndex) async {
    final engine = widget.engine;
    if (engine is! AimAssessmentEngine ||
        widget.match == null ||
        widget.scoreBoard == null) {
      return;
    }
    final currP = engine.currentPlayer(widget.match, widget.scoreBoard!);
    final current = engine.intendedTargetForPendingSlot(
      widget.match!,
      widget.scoreBoard!,
      currP,
      widget.thrws,
      slotIndex,
    );
    final picked = await _showAimTargetPicker(context, initial: current);
    if (picked != null && mounted) {
      setState(() {
        engine.setPendingSlotOverride(slotIndex, picked);
      });
    }
  }

  Future<void> _handleSubmitPressed() async {
    final engine = widget.engine;
    if (engine is AimAssessmentEngine &&
        widget.match != null &&
        widget.scoreBoard != null) {
      final currP = engine.currentPlayer(widget.match, widget.scoreBoard!);
      final legIdx = widget.match!.games.isNotEmpty &&
              widget.match!.games.first.legs.isNotEmpty
          ? widget.match!.games.first.legs.length - 1
          : 0;

      final finalOverrides = <int, AimTarget>{};
      if (!engine.isScoringLeg(legIdx)) {
        final deviations = <int, ({AimTarget expected, Thrw actual})>{};
        for (int i = 0; i < widget.thrws.length; i++) {
          if (engine.pendingSlotOverride(i) != null) continue;
          final thrw = widget.thrws[i];
          if (thrw.xCoord.value == null || thrw.yCoord.value == null) continue;
          final expected = engine.intendedTargetForPendingSlot(
            widget.match!,
            widget.scoreBoard!,
            currP,
            widget.thrws,
            i,
          );
          if (expected != null &&
              AimAssessmentEngine.isRouteDeviation(expected, thrw)) {
            deviations[i] = (expected: expected, actual: thrw);
          }
        }

        if (deviations.isNotEmpty && mounted) {
          final confirmed = await _showDeviationDialog(
            context,
            deviations,
            finalOverrides,
          );
          if (!confirmed || !mounted) return;
        }
      }

      engine.commitTurnIntendedTargets(widget.match!, currP, finalOverrides);
    }

    widget.turnSelect(widget.thrws);
    if (mounted) {
      setState(() {
        _selectedSlot = null;
        _showBoardVisualizer = null;
      });
    }
  }

  Future<bool> _showDeviationDialog(
    BuildContext context,
    Map<int, ({AimTarget expected, Thrw actual})> deviations,
    Map<int, AimTarget> outOverrides,
  ) async {
    final chosen = <int, AimTarget>{
      for (final e in deviations.entries) e.key: e.value.expected,
    };

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.surfaceSlate,
              title: const Text('Confirm Aimed Targets'),
              content: SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Some throws landed off the default checkout route. Confirm what you aimed for:',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    ...deviations.entries.map((entry) {
                      final slotIdx = entry.key;
                      final dev = entry.value;
                      final selected = chosen[slotIdx]!;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dart ${slotIdx + 1}: Hit ${_formatThrw(dev.actual)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Default: ${dev.expected.label}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                final picked = await _showAimTargetPicker(
                                  ctx,
                                  initial: selected,
                                );
                                if (picked != null) {
                                  setDialogState(() {
                                    chosen[slotIdx] = picked;
                                  });
                                }
                              },
                              child: Text('Aimed: ${selected.label}'),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Confirm & Submit'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      outOverrides.addAll(chosen);
      return true;
    }
    return false;
  }

  Future<AimTarget?> _showAimTargetPicker(
    BuildContext context, {
    AimTarget? initial,
  }) async {
    Multiplicity selectedMult = initial?.multiplicity ?? Multiplicity.SINGLE;
    if (selectedMult == Multiplicity.MISS) selectedMult = Multiplicity.SINGLE;

    return showDialog<AimTarget>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setPickerState) {
            return AlertDialog(
              backgroundColor: AppTheme.surfaceSlate,
              title: const Text('Select Intended Target'),
              content: SizedBox(
                width: 340,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SegmentedButton<Multiplicity>(
                      segments: const [
                        ButtonSegment(
                          value: Multiplicity.SINGLE,
                          label: Text('Single'),
                        ),
                        ButtonSegment(
                          value: Multiplicity.DOUBLE,
                          label: Text('Double'),
                        ),
                        ButtonSegment(
                          value: Multiplicity.TREBLE,
                          label: Text('Treble'),
                        ),
                      ],
                      selected: {selectedMult},
                      onSelectionChanged: (s) {
                        setPickerState(() => selectedMult = s.first);
                      },
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (int n = 1; n <= 20; n++)
                          SizedBox(
                            width: 56,
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(ctx).pop(
                                AimTarget(n, selectedMult),
                              ),
                              child: Text(
                                AimTarget(n, selectedMult).label,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        SizedBox(
                          width: 72,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(ctx).pop(
                              const AimTarget(25, Multiplicity.SINGLE),
                            ),
                            child: const Text('25'),
                          ),
                        ),
                        SizedBox(
                          width: 72,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(ctx).pop(
                              const AimTarget(25, Multiplicity.DOUBLE),
                            ),
                            child: const Text('BULL'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(null),
                  child: const Text('Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
