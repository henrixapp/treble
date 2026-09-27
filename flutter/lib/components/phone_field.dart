import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import '../generated/service.pb.dart';

typedef ThrwSelect(int s, Multiplicity m);

class DartPhoneField extends StatefulWidget {
  final ThrwSelect thrwSelected;
  final double? width;

  const DartPhoneField({Key? key, required this.thrwSelected, this.width})
    : super(key: key);
  @override
  _DartPhoneFieldState createState() {
    return new _DartPhoneFieldState();
  }
}

//TODO(henrik): Maybe invert user control
class _DartPhoneFieldState extends State<DartPhoneField> {
  int section = 10;
  Multiplicity multiplicity = Multiplicity.SINGLE;
  Widget buttons(int smaller, int count) {
    return Padding(
      padding: EdgeInsets.all(3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: Iterable.generate(count, (i) => smaller + i)
            .map(
              (i) => Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      setState(() {
                        this.section = i;
                      });
                      widget.thrwSelected(i, multiplicity);
                      setState(() {
                        this.multiplicity = Multiplicity.SINGLE;
                      });
                    },
                    child: Text("${i}${fromMultiplicityToString(multiplicity)}"),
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
    var isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    var calcWidth = widget.width ??
        (isPortrait
            ? MediaQuery.of(context).size.width * 0.95
            : MediaQuery.of(context).size.width * 0.5);
    return Container(
      width: calcWidth,
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                buttons(1, 4),
                buttons(5, 4),
                buttons(9, 4),
                buttons(13, 4),
                buttons(17, 4),
                Padding(
                  padding: EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(4),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.all(16),
                            ),
                            onPressed: () {
                              widget.thrwSelected(25, Multiplicity.SINGLE);
                            },
                            child: Text("25"),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(4),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.all(16),
                            ),
                            onPressed: () {
                              widget.thrwSelected(25, Multiplicity.DOUBLE);
                            },
                            child: Align(
                              child: Text("50"),
                              alignment: Alignment.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Padding(
                padding: EdgeInsets.all(4),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    backgroundColor: this.multiplicity == Multiplicity.DOUBLE
                        ? Colors.amber.withValues(alpha: 0.3)
                        : null,
                    side: this.multiplicity == Multiplicity.DOUBLE
                        ? BorderSide(color: Colors.amberAccent, width: 2)
                        : null,
                  ),
                  onPressed: () {
                    setState(() {
                      if (this.multiplicity != Multiplicity.DOUBLE)
                        this.multiplicity = Multiplicity.DOUBLE;
                      else
                        this.multiplicity = Multiplicity.SINGLE;
                    });
                  },
                  child: Text(
                    "D",
                    style: TextStyle(
                      fontWeight: this.multiplicity == Multiplicity.DOUBLE
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: this.multiplicity == Multiplicity.DOUBLE
                          ? Colors.amberAccent
                          : null,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(4),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    backgroundColor: this.multiplicity == Multiplicity.TREBLE
                        ? Colors.cyan.withValues(alpha: 0.3)
                        : null,
                    side: this.multiplicity == Multiplicity.TREBLE
                        ? BorderSide(color: Colors.cyanAccent, width: 2)
                        : null,
                  ),
                  onPressed: () {
                    setState(() {
                      if (this.multiplicity != Multiplicity.TREBLE)
                        this.multiplicity = Multiplicity.TREBLE;
                      else
                        this.multiplicity = Multiplicity.SINGLE;
                    });
                  },
                  child: Text(
                    "T",
                    style: TextStyle(
                      fontWeight: this.multiplicity == Multiplicity.TREBLE
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: this.multiplicity == Multiplicity.TREBLE
                          ? Colors.cyanAccent
                          : null,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(4),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.all(16)),
                  onPressed: () {
                    widget.thrwSelected(0, Multiplicity.MISS);
                  },
                  child: Column(
                    children: [
                      Padding(padding: EdgeInsets.all(16)),
                      Padding(padding: EdgeInsets.all(16)),
                      Text("0"),
                      Padding(padding: EdgeInsets.all(16)),
                      Padding(padding: EdgeInsets.all(16)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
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
