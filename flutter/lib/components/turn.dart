import 'package:treble/components/phone_field.dart';
import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import '../generated/service.pb.dart';

// ignore: non_constant_identifier_names
typedef TurnSelect(List<Thrw> t);
typedef Hinter(List<Thrw> t);

class TurnDialog extends StatefulWidget {
  final TurnSelect turnSelect;
  final TurnSelect syncThrws;
  final List<Thrw> thrws;
  final Hinter hints;

  const TurnDialog({
    Key? key,
    required this.turnSelect,
    required this.hints,
    required this.thrws,
    required this.syncThrws,
  }) : super(key: key);
  @override
  _TurnDialogState createState() {
    return new _TurnDialogState();
  }
}

class _TurnDialogState extends State<TurnDialog> {
  int pos = 0;
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(8),
          child: Padding(
            padding: EdgeInsets.all(4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  [
                    Padding(
                      padding: EdgeInsets.all(4),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.all(16),
                        ),
                        onPressed: () {
                          setState(() {
                            widget.thrws.clear();
                            widget.syncThrws(widget.thrws);
                          });
                        },
                        child: Icon(Icons.clear, size: 20),
                      ),
                    ),
                  ]..addAll(
                    [0, 1, 2, 3]
                        .map((int index) {
                          if (index == 3) {
                            return OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.all(16),
                              ),
                              onPressed: () {
                                widget.turnSelect(widget.thrws);
                                setState(() {
                                  pos = 0;
                                });
                              },
                              child: Icon(Icons.send, size: 20),
                            );
                          }
                          var textNode = Text(
                            widget.hints(widget.thrws)[index] != ""
                                ? "${widget.hints(widget.thrws)[index]}"
                                : "--",
                            style: DefaultTextStyle.of(
                              context,
                            ).style.apply(fontStyle: FontStyle.italic),
                          );
                          if (index < widget.thrws.length) {
                            var element = widget.thrws[index];
                            textNode = Text(
                              !(element.multiplicity == Multiplicity.DOUBLE &&
                                      element.section.value == 0)
                                  ? "${widget.thrws[index].section.value}${widget.thrws[index].multiplicity == Multiplicity.DOUBLE ? 'D' : (widget.thrws[index].multiplicity == Multiplicity.TREBLE ? 'T' : '')}"
                                  : "${widget.hints(widget.thrws)[index]}",
                              style:
                                  !(element.multiplicity ==
                                          Multiplicity.DOUBLE &&
                                      element.section.value == 0)
                                  ? null
                                  : DefaultTextStyle.of(
                                      context,
                                    ).style.apply(fontStyle: FontStyle.italic),
                            );
                          }
                          if (pos == index) {
                            return ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.all(16),
                              ),
                              onPressed: () {
                                setState(() {
                                  pos = index;
                                });
                              },
                              child: textNode,
                            );
                          }
                          return OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.all(16),
                            ),
                            onPressed: () {
                              setState(() {
                                pos = index;
                              });
                            },
                            child: textNode,
                          );
                        })
                        .map(
                          (e) => Padding(padding: EdgeInsets.all(4), child: e),
                        )
                        .toList(),
                  ),
            ),
          ),
        ),
        DartPhoneField(
          thrwSelected: (int s, Multiplicity m) {
            setState(() {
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
            });
          },
        ),
      ],
    );
  }
}
