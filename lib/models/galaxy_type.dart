import 'package:flutter/material.dart';

enum GalaxyType {
  galaxy1,
  galaxy2,
  galaxy3,
  galaxy4,
  galaxy5,
}

class GalaxyData {
  final GalaxyType type;
  final String name;
  final String description;
  final int cost; // 0 = free
  final List<Color> backgroundColors;
  final Color starColor;
  final Color nebulaColor;
  final int enemySpeedBonus; // % bonus enemy speed (difficulty)
  final double coinMultiplier; // coin reward multiplier

  const GalaxyData({
    required this.type,
    required this.name,
    required this.description,
    required this.cost,
    required this.backgroundColors,
    required this.starColor,
    required this.nebulaColor,
    required this.enemySpeedBonus,
    required this.coinMultiplier,
  });
}

const List<GalaxyData> kGalaxies = [
  GalaxyData(
    type: GalaxyType.galaxy1,
    name: 'NEBULA-1',
    description: 'La galaxie de départ. Ennemis normaux.',
    cost: 0,
    backgroundColors: [Color(0xFF000010), Color(0xFF000528), Color(0xFF000010)],
    starColor: Colors.white,
    nebulaColor: Color(0xFF0A0A40),
    enemySpeedBonus: 0,
    coinMultiplier: 1.0,
  ),
  GalaxyData(
    type: GalaxyType.galaxy2,
    name: 'RED STORM',
    description: 'Atmosphère rouge, ennemis +10% plus rapides. x1.5 coins.',
    cost: 300,
    backgroundColors: [Color(0xFF100005), Color(0xFF280010), Color(0xFF100005)],
    starColor: Color(0xFFFFCCCC),
    nebulaColor: Color(0xFF3A0010),
    enemySpeedBonus: 10,
    coinMultiplier: 1.5,
  ),
  GalaxyData(
    type: GalaxyType.galaxy3,
    name: 'EMERALD VOID',
    description: 'Vide émeraude, ennemis +20% plus rapides. x2 coins.',
    cost: 700,
    backgroundColors: [Color(0xFF001005), Color(0xFF002818), Color(0xFF001005)],
    starColor: Color(0xFFCCFFCC),
    nebulaColor: Color(0xFF003A10),
    enemySpeedBonus: 20,
    coinMultiplier: 2.0,
  ),
  GalaxyData(
    type: GalaxyType.galaxy4,
    name: 'DARK MATTER',
    description: 'Dimension sombre, ennemis +35% plus rapides. x3 coins.',
    cost: 1500,
    backgroundColors: [Color(0xFF050010), Color(0xFF100028), Color(0xFF050010)],
    starColor: Color(0xFFDDCCFF),
    nebulaColor: Color(0xFF1A003A),
    enemySpeedBonus: 35,
    coinMultiplier: 3.0,
  ),
  GalaxyData(
    type: GalaxyType.galaxy5,
    name: 'INFERNO',
    description: 'Zone de feu extrême, ennemis +50% plus rapides. x5 coins.',
    cost: 3000,
    backgroundColors: [Color(0xFF150500), Color(0xFF300A00), Color(0xFF150500)],
    starColor: Color(0xFFFFEECC),
    nebulaColor: Color(0xFF3A1000),
    enemySpeedBonus: 50,
    coinMultiplier: 5.0,
  ),
];

GalaxyData getGalaxyData(GalaxyType type) {
  return kGalaxies.firstWhere((g) => g.type == type);
}
