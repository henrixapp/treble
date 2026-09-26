import 'dart:math';

import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import '../generated/service.pb.dart';

typedef ThrwSelect(int s, Multiplicity m);

class DartDial extends StatefulWidget {
  final ThrwSelect thrwSelected;

  const DartDial({Key? key, required this.thrwSelected}) : super(key: key);
  @override
  _DartDialState createState() {
    return new _DartDialState();
  }
}

//TODO(henrik): Maybe invert user control
class _DartDialState extends State<DartDial> {
  int section = 10;
  Multiplicity multiplicity = Multiplicity.SINGLE;
  List<Widget> buttons() {
    return [
          1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
          12,
          13,
          14,
          15,
          16,
          17,
          18,
          19,
          20,
        ]
        .map(
          (i) => Positioned.fromRelativeRect(
            rect: RelativeRect.fromRect(
              Rect.fromLTWH(
                180 + 150 * sin(i / 10.0 * pi),
                180 + 150 * cos(i / 10.0 * pi),
                48,
                48,
              ),
              Rect.fromLTRB(0, 0, 400, 400),
            ),
            child: RawMaterialButton(
              onPressed: () {
                setState(() {
                  this.section = i;
                });
                widget.thrwSelected(i, multiplicity);
                setState(() {
                  this.multiplicity = Multiplicity.SINGLE;
                });
              },
              elevation: 2.0,
              fillColor: section == i ? Colors.orange : Colors.blue,
              child: Text(
                "$i${fromMultiplicityToString(multiplicity)}",
                style: TextStyle(color: Colors.white),
              ),
              padding: EdgeInsets.all(10.0),
              shape: CircleBorder(),
            ),
          ),
        )
        .toList()
      ..add(
        Positioned.fromRelativeRect(
          rect: RelativeRect.fromRect(
            Rect.fromLTWH(140, 170, 60, 60),
            Rect.fromLTRB(0, 0, 400, 400),
          ),
          child: RawMaterialButton(
            onPressed: () {
              widget.thrwSelected(25, Multiplicity.SINGLE);
            },
            elevation: 2.0,
            fillColor: section == 25 ? Colors.orange : Colors.blue,
            child: Text("25", style: TextStyle(color: Colors.white)),
            padding: EdgeInsets.all(10.0),
            shape: CircleBorder(),
          ),
        ),
      )
      ..add(
        Positioned.fromRelativeRect(
          rect: RelativeRect.fromRect(
            Rect.fromLTWH(210, 170, 60, 60),
            Rect.fromLTRB(0, 0, 400, 400),
          ),
          child: RawMaterialButton(
            onPressed: () {
              widget.thrwSelected(25, Multiplicity.DOUBLE);
            },
            elevation: 2.0,
            fillColor: section == 50 ? Colors.orange : Colors.blue,
            child: Text("50", style: TextStyle(color: Colors.white)),
            padding: EdgeInsets.all(10.0),
            shape: CircleBorder(),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      width: 400,
      height: 400,
      color: Colors.black,
      child: Stack(
        children: buttons()
          ..add(
            Positioned.fromRelativeRect(
              rect: RelativeRect.fromRect(
                Rect.fromLTWH(10, 10, 60, 60),
                Rect.fromLTRB(0, 0, 400, 400),
              ),
              child: RawMaterialButton(
                onPressed: () {
                  widget.thrwSelected(0, Multiplicity.MISS);
                },
                elevation: 2.0,
                fillColor: Colors.red,
                child: Text("0", style: TextStyle(color: Colors.white)),
                padding: EdgeInsets.all(10.0),
                shape: CircleBorder(),
              ),
            ),
          )
          ..add(
            Positioned.fromRelativeRect(
              rect: RelativeRect.fromRect(
                Rect.fromLTWH(400.0 - 60, 10, 60, 60),
                Rect.fromLTRB(0, 0, 400, 400),
              ),
              child: RawMaterialButton(
                onPressed: () {
                  setState(() {
                    this.multiplicity = Multiplicity.SINGLE;
                  });
                },
                elevation: 2.0,
                fillColor: Colors.green,
                child: Text("S", style: TextStyle(color: Colors.white)),
                padding: EdgeInsets.all(10.0),
                shape: CircleBorder(),
              ),
            ),
          )
          ..add(
            Positioned.fromRelativeRect(
              rect: RelativeRect.fromRect(
                Rect.fromLTWH(10, 400.0 - 60, 60, 60),
                Rect.fromLTRB(0, 0, 400, 400),
              ),
              child: RawMaterialButton(
                onPressed: () {
                  setState(() {
                    this.multiplicity = Multiplicity.TREBLE;
                  });
                },
                elevation: 2.0,
                fillColor: Colors.green,
                child: Text("T", style: TextStyle(color: Colors.white)),
                padding: EdgeInsets.all(10.0),
                shape: CircleBorder(),
              ),
            ),
          )
          ..add(
            Positioned.fromRelativeRect(
              rect: RelativeRect.fromRect(
                Rect.fromLTWH(400.0 - 60, 400.0 - 60, 60, 60),
                Rect.fromLTRB(0, 0, 400, 400),
              ),
              child: RawMaterialButton(
                onPressed: () {
                  setState(() {
                    this.multiplicity = Multiplicity.DOUBLE;
                  });
                },
                elevation: 2.0,
                fillColor: Colors.green,
                child: Text("D", style: TextStyle(color: Colors.white)),
                padding: EdgeInsets.all(10.0),
                shape: CircleBorder(),
              ),
            ),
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
