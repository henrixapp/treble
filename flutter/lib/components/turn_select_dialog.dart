import 'package:treble/components/phone_field.dart';
import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../generated/service.pb.dart';
import 'dartboard.dart';
import 'glass_container.dart';

// ignore: non_constant_identifier_names
typedef TurnSelect(List<Thrw> t);
typedef ThrwSelect(Thrw t);

typedef Hinter(List<Thrw> t);

class TurnDialogSelect extends StatefulWidget {
  final TurnSelect turnSelect;
  final TurnSelect syncThrws;
  final ThrwSelect selectAlternative;
  final List<Thrw> thrws;
  final Hinter hints;
  final List<Thrw> alternatives;
  const TurnDialogSelect({
    Key? key,
    required this.turnSelect,
    required this.hints,
    required this.thrws,
    required this.syncThrws,
    required this.alternatives,
    required this.selectAlternative,
  }) : super(key: key);
  @override
  _TurnDialogSelectState createState() {
    return new _TurnDialogSelectState();
  }
}

class _TurnDialogSelectState extends State<TurnDialogSelect> {
  int pos = 0;
  bool manual = false;
  bool shouldInform = false;

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
              [
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      widget.thrws.clear();
                      widget.syncThrws(widget.thrws);
                      manual = false;
                    });
                  },
                  child: Text("Clear"),
                ),
              ]..addAll(
                [0, 1, 2, 3].map((int index) {
                  if (index == 3) {
                    return OutlinedButton(
                      onPressed: () {
                        widget.turnSelect(widget.thrws);
                        setState(() {
                          pos = 0;
                          manual = false;
                        });
                      },
                      child: Text("Submit"),
                    );
                  }
                  var textNode = Text(
                    widget.hints(widget.thrws)[index] != ""
                        ? "${widget.hints(widget.thrws)[index]}"
                        : "--",
                  );
                  if (index < widget.thrws.length) {
                    var element = widget.thrws[index];
                    textNode = Text(
                      !(element.multiplicity == Multiplicity.DOUBLE &&
                              element.section.value == 0)
                          ? "${widget.thrws[index].section.value}${widget.thrws[index].multiplicity == Multiplicity.DOUBLE ? 'D' : (widget.thrws[index].multiplicity == Multiplicity.TREBLE ? 'T' : '')}"
                          : "${widget.hints(widget.thrws)[index]}",
                    );
                  }
                  if (pos == index) {
                    return ElevatedButton(
                      onPressed: () {
                        setState(() {
                          manual = true;
                          pos = index;
                        });
                      },
                      child: textNode,
                    );
                  }
                  return OutlinedButton(
                    onPressed: () {
                      setState(() {
                        manual = true;
                        pos = index;
                      });
                    },
                    child: textNode,
                  );
                }).toList(),
              ),
        ),
        manual
            ? DartPhoneField(
                thrwSelected: (int s, Multiplicity m) {
                  setState(() {
                    if (shouldInform) {
                      shouldInform = false;
                      widget.selectAlternative(
                        Thrw(
                          id: drift.Value<int>.absent(),
                          multiplicity: m,
                          section: s,
                          turnId: null,
                        ),
                      );
                    }
                    if (pos >= widget.thrws.length) {
                      widget.syncThrws(
                        widget.thrws +
                            [
                              Thrw(
                                id: drift.Value<int>.absent(),
                                multiplicity: m,
                                section: s,
                                turnId: null,
                              ),
                            ],
                      );
                    } else {
                      var thrws = widget.thrws;
                      thrws[pos] = Thrw(
                        id: drift.Value<int>.absent(),
                        multiplicity: m,
                        section: s,
                        turnId: null,
                      );
                      widget.syncThrws(thrws);
                    }
                    pos = (pos + 1) % 3;
                    manual = false;
                    shouldInform = false;
                  });
                },
              )
            : Column(
                children: []
                  ..addAll(
                    this.widget.alternatives.map(
                      (element) => ElevatedButton(
                        onPressed: () {
                          widget.selectAlternative(element);
                          setState(() {
                            manual = false;
                            shouldInform = false;
                            widget.selectAlternative(element);
                            if (pos >= widget.thrws.length) {
                              widget.syncThrws(widget.thrws + [element]);
                            } else {
                              var thrws = widget.thrws;
                              thrws[pos] = element;
                              widget.syncThrws(thrws);
                            }
                            pos = (pos + 1) % 3;
                          });
                        },
                        child: Text(
                          !(element.multiplicity == Multiplicity.DOUBLE &&
                                  element.section.value == 0)
                              ? "${element.section.value}${element.multiplicity == Multiplicity.DOUBLE ? 'D' : (element.multiplicity == Multiplicity.TREBLE ? 'T' : '')}"
                              : "(Miss)",
                        ),
                      ),
                    ),
                  )
                  ..add(
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          manual = true;
                          shouldInform = true;
                        });
                      },
                      child: Text("Manual"),
                    ),
                  )
                  ..add(
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          widget.selectAlternative(
                            Thrw(
                              id: drift.Value<int>.absent(),
                              multiplicity: Multiplicity.TREBLE,
                              section: 0,
                              turnId: null,
                            ),
                          );
                        });
                      },
                      child: Text("Hand"),
                    ),
                  )
                  ..add(
                    SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: GlassContainer(
                        height: 320,
                        child: Padding(
                          padding: EdgeInsets.all(10.0),
                          child: Center(
                            child: CustomPaint(
                              size: Size(300, 300),
                              foregroundPainter: LinePainter(
                                {},
                                200,
                                this.widget.alternatives,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ),
      ],
    );
  }
}
