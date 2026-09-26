import 'dart:math';

import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:flutter/material.dart';

import 'dartboard.dart';

class HeatMap extends StatefulWidget {
  List<ThrwStats> thrwsStatistics;
  List<Thrw> darts;
  HeatMap(this.thrwsStatistics, this.darts);

  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    return HeatMapState();
  }
}

class HeatMapState extends State<HeatMap> {
  @override
  void initState() {
    // TODO: implement initState
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    if (this.widget.thrwsStatistics.length == 0) {
      return Container(
        child: Padding(
          padding: EdgeInsets.all(10.0),
          child: Center(child: Text("No Data")),
        ),
      );
    }
    var maxScore = this.widget.thrwsStatistics
        .reduce((curr, next) => curr.count > next.count ? curr : next)
        .count;
    print(this.widget.thrwsStatistics);
    Map<String, Color> mess = Map();

    for (int i = 0; i < 20; i++) {
      var j = order[i];
      mess["${j}_1"] = Colors.blue.withAlpha(100);
      mess["${j}_2"] = Colors.blue.withAlpha(100);
      mess["${j}_3"] = Colors.blue.withAlpha(100);

      if (i % 2 == 1) {
        mess["${j}_1_b"] = Colors.black;
        mess["${j}_2_b"] = Colors.red;
        mess["${j}_3_b"] = Colors.red;
      } else {
        mess["${j}_1_b"] = Colors.grey;
        mess["${j}_2_b"] = Colors.green;
        mess["${j}_3_b"] = Colors.green;
      }
    }
    // for (int i = 0; i < 21; i++) {
    //   mess["${i}_1"] = Colors.blue;
    //   mess["${i}_2"] = Colors.blue;
    //   mess["${i}_3"] = Colors.blue;
    // }
    mess["25_1_b"] = Colors.green;
    // mess["1_1"] = Colors.yellow;
    mess["25_2_b"] = Colors.red;
    mess["0_0"] = Colors.amber;

    this.widget.thrwsStatistics.forEach((element) {
      print("${element.thrw.section.value}_${element.thrw.multiplicity.value}");
      mess["${element.thrw.section.value}_${element.thrw.multiplicity.value}"] =
          Color.lerp(
            Colors.blue,
            Colors.orange,
            (element.count) / ((maxScore) + 0.1),
          )!.withAlpha(100);
    });

    return Container(
      child: Padding(
        padding: EdgeInsets.all(10.0),
        child: Center(
          child: CustomPaint(
            size: Size(300, 300),
            foregroundPainter: LinePainter(mess, 200, this.widget.darts),
          ),
        ),
      ),
    );
  }
}
