import 'package:flutter/material.dart';
import 'dart:math';

enum EnemyType { basic, fast, tank, boss }

class Enemy {
  Offset position;
  double width;
  double height;
  int health;
  int maxHealth;
  double speed;
  EnemyType type;
  double angle;
  bool isExploding;
  int explosionTimer;
  int shootTimer;
  int shootInterval;
  double oscillation;
  double oscillationSpeed;
  int points;

  Enemy({
    required this.position,
    required this.type,
    this.isExploding = false,
    this.explosionTimer = 0,
    this.oscillation = 0,
    this.oscillationSpeed = 0.05,
  }) : width = _widthForType(type),
       height = _heightForType(type),
       health = _healthForType(type),
       maxHealth = _healthForType(type),
       speed = _speedForType(type),
       angle = Random().nextDouble() * 2 * pi,
       shootTimer = 0,
       shootInterval = _shootIntervalForType(type),
       points = _pointsForType(type);

  static double _widthForType(EnemyType type) {
    switch (type) {
      case EnemyType.basic: return 40;
      case EnemyType.fast: return 30;
      case EnemyType.tank: return 55;
      case EnemyType.boss: return 100;
    }
  }

  static double _heightForType(EnemyType type) {
    switch (type) {
      case EnemyType.basic: return 50;
      case EnemyType.fast: return 40;
      case EnemyType.tank: return 65;
      case EnemyType.boss: return 120;
    }
  }

  static int _healthForType(EnemyType type) {
    switch (type) {
      case EnemyType.basic: return 1;
      case EnemyType.fast: return 1;
      case EnemyType.tank: return 3;
      case EnemyType.boss: return 15;
    }
  }

  static double _speedForType(EnemyType type) {
    switch (type) {
      case EnemyType.basic: return 2.0;
      case EnemyType.fast: return 4.5;
      case EnemyType.tank: return 1.5;
      case EnemyType.boss: return 1.0;
    }
  }

  static int _shootIntervalForType(EnemyType type) {
    switch (type) {
      case EnemyType.basic: return 120;
      case EnemyType.fast: return 180;
      case EnemyType.tank: return 80;
      case EnemyType.boss: return 50;
    }
  }

  static int _pointsForType(EnemyType type) {
    switch (type) {
      case EnemyType.basic: return 10;
      case EnemyType.fast: return 20;
      case EnemyType.tank: return 30;
      case EnemyType.boss: return 200;
    }
  }

  Rect get rect => Rect.fromCenter(
        center: position,
        width: width,
        height: height,
      );

  bool get isDead => health <= 0;

  void takeDamage(int dmg) {
    health -= dmg;
    if (health <= 0 && !isExploding) {
      isExploding = true;
      explosionTimer = 30;
    }
  }

  void updateOscillation() {
    oscillation += oscillationSpeed;
  }
}
