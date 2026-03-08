import 'package:flutter/material.dart';

enum BulletType { player, enemy, playerMissile }

class Bullet {
  Offset position;
  double speed;
  BulletType type;
  double angle;
  int damage;
  double width;
  double height;

  Bullet({
    required this.position,
    required this.type,
    this.speed = 10,
    this.angle = 0,
    this.damage = 1,
  }) : width = _widthForType(type),
       height = _heightForType(type);

  static double _widthForType(BulletType type) {
    switch (type) {
      case BulletType.player: return 6;
      case BulletType.playerMissile: return 10;
      case BulletType.enemy: return 5;
    }
  }

  static double _heightForType(BulletType type) {
    switch (type) {
      case BulletType.player: return 18;
      case BulletType.playerMissile: return 22;
      case BulletType.enemy: return 14;
    }
  }

  Rect get rect => Rect.fromCenter(
        center: position,
        width: width,
        height: height,
      );

  void update() {
    if (type == BulletType.player || type == BulletType.playerMissile) {
      position = Offset(position.dx, position.dy - speed);
    } else {
      // Enemy bullets move down at an angle
      position = Offset(
        position.dx + speed * 0.3 * (angle > 0 ? 1 : -1),
        position.dy + speed,
      );
    }
  }

  bool isOffScreen(double screenHeight, double screenWidth) {
    return position.dy < -height ||
        position.dy > screenHeight + height ||
        position.dx < -width ||
        position.dx > screenWidth + width;
  }
}
