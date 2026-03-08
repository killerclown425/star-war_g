import 'package:flutter/material.dart';

enum PowerUpType { shield, rapidFire, multiShot, extraLife }

class PowerUp {
  Offset position;
  double speed;
  PowerUpType type;
  double size;
  double rotation;
  bool isCollected;

  PowerUp({
    required this.position,
    required this.type,
    this.speed = 1.5,
    this.isCollected = false,
  }) : size = 32,
       rotation = 0;

  Rect get rect => Rect.fromCenter(
        center: position,
        width: size,
        height: size,
      );

  void update() {
    position = Offset(position.dx, position.dy + speed);
    rotation += 0.03;
  }

  bool isOffScreen(double screenHeight) {
    return position.dy > screenHeight + size;
  }

  Color get color {
    switch (type) {
      case PowerUpType.shield:
        return Colors.cyan;
      case PowerUpType.rapidFire:
        return Colors.orange;
      case PowerUpType.multiShot:
        return Colors.purple;
      case PowerUpType.extraLife:
        return Colors.red;
    }
  }

  String get label {
    switch (type) {
      case PowerUpType.shield:
        return 'S';
      case PowerUpType.rapidFire:
        return 'R';
      case PowerUpType.multiShot:
        return 'M';
      case PowerUpType.extraLife:
        return '♥';
    }
  }
}
