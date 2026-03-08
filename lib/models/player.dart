import 'package:flutter/material.dart';

class Player {
  Offset position;
  double width;
  double height;
  int health;
  bool isInvincible;
  int invincibleTimer;

  Player({
    required this.position,
    this.width = 50,
    this.height = 70,
    this.health = 3,
    this.isInvincible = false,
    this.invincibleTimer = 0,
  });

  Rect get rect => Rect.fromCenter(
        center: position,
        width: width,
        height: height,
      );

  void takeDamage() {
    if (!isInvincible) {
      health--;
      isInvincible = true;
      invincibleTimer = 120; // 2 seconds at 60fps
    }
  }

  void update() {
    if (isInvincible && invincibleTimer > 0) {
      invincibleTimer--;
      if (invincibleTimer <= 0) {
        isInvincible = false;
      }
    }
  }

  bool get isAlive => health > 0;
}
