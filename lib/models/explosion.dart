import 'package:flutter/material.dart';

class Explosion {
  Offset position;
  int timer;
  double size;
  bool isBig;

  Explosion({
    required this.position,
    this.isBig = false,
  }) : timer = isBig ? 45 : 30,
       size = isBig ? 80 : 40;

  bool get isFinished => timer <= 0;

  double get progress => 1.0 - (timer / (isBig ? 45 : 30));

  void update() {
    timer--;
  }
}
