import 'package:flutter/material.dart';
import 'dart:math';

class Star {
  Offset position;
  double speed;
  double size;
  double brightness;

  Star({
    required this.position,
    required this.speed,
    required this.size,
    required this.brightness,
  });

  factory Star.random(double width, double height) {
    final random = Random();
    return Star(
      position: Offset(
        random.nextDouble() * width,
        random.nextDouble() * height,
      ),
      speed: random.nextDouble() * 3 + 0.5,
      size: random.nextDouble() * 2.5 + 0.5,
      brightness: random.nextDouble() * 0.8 + 0.2,
    );
  }

  void update(double screenHeight, double screenWidth) {
    position = Offset(position.dx, position.dy + speed);
    if (position.dy > screenHeight + 10) {
      position = Offset(position.dx, -10);
    }
  }
}
