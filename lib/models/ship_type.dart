import 'package:flutter/material.dart';

enum ShipType {
  basic,
  fighter,
  interceptor,
  destroyer,
  titan,
}

class ShipData {
  final ShipType type;
  final String name;
  final String description;
  final int cost; // 0 = free
  final int bulletDamage;
  final int shootInterval; // frames between shots (lower = faster)
  final int lives;
  final double speed; // movement speed multiplier
  final Color primaryColor;
  final Color secondaryColor;
  final Color cockpitColor;
  final Color exhaustColor;

  const ShipData({
    required this.type,
    required this.name,
    required this.description,
    required this.cost,
    required this.bulletDamage,
    required this.shootInterval,
    required this.lives,
    required this.speed,
    required this.primaryColor,
    required this.secondaryColor,
    required this.cockpitColor,
    required this.exhaustColor,
  });
}

const List<ShipData> kShips = [
  ShipData(
    type: ShipType.basic,
    name: 'BASIC',
    description: 'Le vaisseau de départ. Simple mais fiable.',
    cost: 0,
    bulletDamage: 1,
    shootInterval: 18,
    lives: 3,
    speed: 1.0,
    primaryColor: Color(0xFF4488FF),
    secondaryColor: Color(0xFF2255CC),
    cockpitColor: Color(0xFFAADDFF),
    exhaustColor: Colors.blue,
  ),
  ShipData(
    type: ShipType.fighter,
    name: 'FIGHTER X',
    description: 'Tir rapide, idéal pour les essaims ennemis.',
    cost: 200,
    bulletDamage: 1,
    shootInterval: 11,
    lives: 3,
    speed: 1.1,
    primaryColor: Color(0xFF22CC44),
    secondaryColor: Color(0xFF116622),
    cockpitColor: Color(0xFFAAFFBB),
    exhaustColor: Colors.greenAccent,
  ),
  ShipData(
    type: ShipType.interceptor,
    name: 'INTERCEPTOR',
    description: 'Ultra-rapide avec des balles plus puissantes.',
    cost: 500,
    bulletDamage: 2,
    shootInterval: 14,
    lives: 3,
    speed: 1.3,
    primaryColor: Color(0xFFFF8800),
    secondaryColor: Color(0xFFAA4400),
    cockpitColor: Color(0xFFFFDDAA),
    exhaustColor: Colors.orange,
  ),
  ShipData(
    type: ShipType.destroyer,
    name: 'DESTROYER',
    description: 'Blindé avec 5 vies et tir multi par défaut.',
    cost: 1000,
    bulletDamage: 2,
    shootInterval: 16,
    lives: 5,
    speed: 0.9,
    primaryColor: Color(0xFFCC2288),
    secondaryColor: Color(0xFF881144),
    cockpitColor: Color(0xFFFFAADD),
    exhaustColor: Colors.pinkAccent,
  ),
  ShipData(
    type: ShipType.titan,
    name: 'TITAN',
    description: 'Le vaisseau ultime. Puissance maximale.',
    cost: 2500,
    bulletDamage: 3,
    shootInterval: 10,
    lives: 5,
    speed: 1.2,
    primaryColor: Color(0xFFFFD700),
    secondaryColor: Color(0xFFAA8800),
    cockpitColor: Color(0xFFFFFFAA),
    exhaustColor: Colors.yellowAccent,
  ),
];

ShipData getShipData(ShipType type) {
  return kShips.firstWhere((s) => s.type == type);
}
