import 'package:flutter/material.dart';

enum CoinType { small, medium, large }

class Coin {
  Offset position;
  double speed;
  CoinType type;
  double size;
  int value;
  double rotation;
  double rotationSpeed;
  bool isCollected;
  double pulseAnim;

  Coin({
    required this.position,
    this.type = CoinType.small,
    this.speed = 2.0,
    this.isCollected = false,
    this.pulseAnim = 0,
  }) : size = _sizeForType(type),
       value = _valueForType(type),
       rotation = 0,
       rotationSpeed = 0.05;

  static double _sizeForType(CoinType type) {
    switch (type) {
      case CoinType.small: return 20;
      case CoinType.medium: return 28;
      case CoinType.large: return 36;
    }
  }

  static int _valueForType(CoinType type) {
    switch (type) {
      case CoinType.small: return 1;
      case CoinType.medium: return 3;
      case CoinType.large: return 5;
    }
  }

  Rect get rect => Rect.fromCenter(
        center: position,
        width: size,
        height: size,
      );

  void update() {
    position = Offset(position.dx, position.dy + speed);
    rotation += rotationSpeed;
    pulseAnim += 0.1;
  }

  bool isOffScreen(double screenHeight) {
    return position.dy > screenHeight + size;
  }
}
