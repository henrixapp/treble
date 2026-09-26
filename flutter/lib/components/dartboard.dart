import 'dart:math';

import 'package:flutter/material.dart';

import '../model/db.dart';

double radians(double degr) {
  return degr * pi / 180.0;
}

const List<int> order = [
  6,
  10,
  15,
  2,
  17,
  3,
  19,
  7,
  16,
  8,
  11,
  14,
  9,
  12,
  5,
  20,
  1,
  18,
  4,
  13,
];

class LinePainter extends CustomPainter {
  Map<String, Color> colors;
  List<Thrw> thrws;
  double scale_;
  LinePainter(Map<String, Color> this.colors, this.scale_, this.thrws);
  @override
  void paint(Canvas canvas, Size size) {
    var scale = 170.0 / scale_;
    var center_board = Offset(150, 150);
    var diameter_outer = scale * (2.0 * 170.0);
    var diameter_outer_single = scale * (2.0 * 170.0 - 16.0);
    var diameter_outer_triple = scale * 2.0 * 107.0;
    var diameter_inner_single = scale * (2.0 * 107.0 - 16.0);
    var single_bull = scale * 31.8 * 0.5;
    var double_bull = scale * 12.7 * 0.5;

    var paint1 = Paint()
      ..color = Colors.grey
      ..strokeWidth = 15;
    var paint2 = Paint()
      ..color = Colors.black
      ..strokeWidth = 15;
    var paintDouble1 = Paint()
      ..color = Colors.green
      ..strokeWidth = 15;
    var paintDouble2 = Paint()
      ..color = Colors.red
      ..strokeWidth = 15;
    print(colors);
    bool white = true;
    for (int i = 0; i < 20; i++) {
      if (colors["${order[i]}_2"] == null) {
        colors["${order[i]}_2"] = white
            ? Colors.green
            : Colors.red; // Color.fromARGB(0, 0, 0, 0);
        print("${order[i]}_2 is missing");
      }
      if (colors["${order[i]}_2_b"] == null) {
        colors["${order[i]}_2_b"] = white
            ? Colors.green
            : Colors.red; // Color.fromARGB(0, 0, 0, 0);
        print("${order[i]}_2 is missing");
      }
      if (colors["${order[i]}_1"] == null) {
        colors["${order[i]}_1"] = white
            ? Colors.white
            : Colors.black; // Color.fromARGB(0, 0, 0, 0);
        print("${order[i]}_1 is missing");
      }
      if (colors["${order[i]}_1_b"] == null) {
        colors["${order[i]}_1_b"] = white
            ? Colors.white
            : Colors.black; // Color.fromARGB(0, 0, 0, 0);
        print("${order[i]}_1 is missing");
      }
      if (colors["${order[i]}_3"] == null) {
        colors["${order[i]}_3"] = white
            ? Colors.green
            : Colors.red; // Color.fromARGB(0, 0, 0, 0);
        print("${order[i]}_3 is missing");
      }
      if (colors["${order[i]}_3_b"] == null) {
        colors["${order[i]}_3_b"] = white
            ? Colors.green
            : Colors.red; // Color.fromARGB(0, 0, 0, 0);
        print("${order[i]}_3 is missing");
      }
      white = !white;
    }
    if (colors["${25}_2"] == null) {
      colors["${25}_2"] = Color.fromARGB(0, 0, 0, 0);
      print("${25}_2 is missing");
    }
    if (colors["${25}_1"] == null) {
      colors["${25}_1"] = Color.fromARGB(0, 0, 0, 0);
      print("${25}_1 is missing");
    }
    for (int i = 0; i < 20; i++) {
      var paint_b = Paint()
        ..color = colors["${order[i]}_2_b"] ?? Colors.white
        ..strokeWidth = 15;

      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_outer,
          height: diameter_outer,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_b,
      );
      var paint_c = Paint()
        ..color = colors["${order[i]}_2"]!
        ..strokeWidth = 15;

      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_outer,
          height: diameter_outer,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_c,
      );
    }
    for (int i = 0; i < 20; i++) {
      var paint_b = Paint()
        ..color = colors["${order[i]}_1_b"] ?? Colors.orange
        ..strokeWidth = 15;
      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_outer_single,
          height: diameter_outer_single,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_b,
      );
      var paint_c = Paint()
        ..color = colors["${order[i]}_1"] ?? Colors.blue
        ..strokeWidth = 15;
      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_outer_single,
          height: diameter_outer_single,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_c,
      );
    }
    for (int i = 0; i < 20; i++) {
      var paint_b = Paint()
        ..color = colors["${order[i]}_3_b"] ?? Colors.purple
        ..strokeWidth = 15;
      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_outer_triple,
          height: diameter_outer_triple,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_b,
      );
      var paint_c = Paint()
        ..color = colors["${order[i]}_3"]!
        ..strokeWidth = 15;
      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_outer_triple,
          height: diameter_outer_triple,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_c,
      );
    }

    for (int i = 0; i < 20; i++) {
      var paint_b = Paint()
        ..color = colors["${order[i]}_1_b"] ?? Colors.yellow
        ..strokeWidth = 15;
      print(diameter_inner_single);
      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_inner_single,
          height: diameter_inner_single,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_b,
      );
      var paint_c = Paint()
        ..color = colors["${order[i]}_1"]!
        ..strokeWidth = 15;
      print(diameter_inner_single);
      canvas.drawArc(
        Rect.fromCenter(
          center: center_board,
          width: diameter_inner_single,
          height: diameter_inner_single,
        ),
        radians(i * 18.0 - 9.0),
        radians(18.0),
        true,
        paint_c,
      );
    }
    var paint_b = Paint()
      ..color = colors["25_1_b"] ?? Colors.green
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, single_bull, paint_b);
    var paint_c = Paint()
      ..color = colors["25_1"]!
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, single_bull, paint_c);
    var paint_b2 = Paint()
      ..color = colors["25_2_b"] ?? Colors.red
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, double_bull, paint_b2);
    var paint_c2 = Paint()
      ..color = colors["25_2"]!
      ..strokeWidth = 15;
    canvas.drawCircle(center_board, double_bull, paint_c2);
    var col = Paint()..color = Colors.purple;
    for (final t in thrws) {
      if (t.xCoord.value == null || t.yCoord.value == null) continue;
      final Offset pos = Offset(t.xCoord.value!, -t.yCoord.value!);
      canvas.drawCircle(center_board + pos * (diameter_outer / 2.0), 3, col);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}
