import 'dart:math';
import 'package:flutter/material.dart';
import 'package:star_war_game/game/game_engine.dart';
import 'package:star_war_game/models/bullet.dart';
import 'package:star_war_game/models/coin.dart';
import 'package:star_war_game/models/enemy.dart';
import 'package:star_war_game/models/explosion.dart';
import 'package:star_war_game/models/powerup.dart';

class GamePainter extends CustomPainter {
  final GameEngine engine;
  final int frame;

  GamePainter({required this.engine, required this.frame});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw space background
    _drawBackground(canvas, size);
    // Draw stars
    _drawStars(canvas);
    // Draw coins
    _drawCoins(canvas);
    // Draw power-ups
    _drawPowerUps(canvas);
    // Draw enemy bullets
    _drawEnemyBullets(canvas);
    // Draw player bullets
    _drawPlayerBullets(canvas);
    // Draw enemies
    _drawEnemies(canvas);
    // Draw player
    _drawPlayer(canvas);
    // Draw explosions
    _drawExplosions(canvas);
  }

  void _drawBackground(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF000010),
          Color(0xFF000528),
          Color(0xFF000010),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _drawStars(Canvas canvas) {
    for (final star in engine.stars) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(star.brightness)
        ..style = PaintingStyle.fill;
      // Twinkle effect
      double twinkle = 0.5 + 0.5 * sin(frame * 0.05 + star.position.dx);
      paint.color = Colors.white.withOpacity(star.brightness * twinkle);
      canvas.drawCircle(star.position, star.size, paint);
    }
  }

  void _drawPlayer(Canvas canvas) {
    final player = engine.player;

    // Shield effect
    if (engine.hasShield) {
      final shieldPaint = Paint()
        ..color = Colors.cyan.withOpacity(0.3 + 0.2 * sin(frame * 0.15))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(player.position, player.width * 0.85, shieldPaint);
      final shieldBorderPaint = Paint()
        ..color = Colors.cyan.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(player.position, player.width * 0.85, shieldBorderPaint);
    }

    // Invincible flicker
    if (player.isInvincible && frame % 6 < 3) return;

    final pos = player.position;

    // Engine glow
    final glowPaint = Paint()
      ..color = Colors.blue.withOpacity(0.4 + 0.3 * sin(frame * 0.2))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(pos.dx, pos.dy + 28), width: 22, height: 14),
      glowPaint,
    );

    // Engine exhaust
    final exhaustPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.blue, Colors.transparent],
      ).createShader(Rect.fromCenter(center: Offset(pos.dx, pos.dy + 35), width: 16, height: 26));
    final exhaustPath = Path()
      ..moveTo(pos.dx - 8, pos.dy + 22)
      ..lineTo(pos.dx + 8, pos.dy + 22)
      ..lineTo(pos.dx + 4, pos.dy + 38 + (sin(frame * 0.3) * 5))
      ..lineTo(pos.dx - 4, pos.dy + 38 + (sin(frame * 0.3) * 5))
      ..close();
    canvas.drawPath(exhaustPath, exhaustPaint);

    // Main body
    final bodyPaint = Paint()
      ..color = const Color(0xFF4488FF)
      ..style = PaintingStyle.fill;
    final bodyPath = Path()
      ..moveTo(pos.dx, pos.dy - 35) // nose
      ..lineTo(pos.dx - 18, pos.dy + 10)
      ..lineTo(pos.dx - 10, pos.dy + 22)
      ..lineTo(pos.dx + 10, pos.dy + 22)
      ..lineTo(pos.dx + 18, pos.dy + 10)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Cockpit
    final cockpitPaint = Paint()
      ..color = const Color(0xFFAADDFF)
      ..style = PaintingStyle.fill;
    final cockpitPath = Path()
      ..moveTo(pos.dx, pos.dy - 28)
      ..lineTo(pos.dx - 7, pos.dy - 5)
      ..lineTo(pos.dx + 7, pos.dy - 5)
      ..close();
    canvas.drawPath(cockpitPath, cockpitPaint);

    // Wings
    final wingPaint = Paint()
      ..color = const Color(0xFF2255CC)
      ..style = PaintingStyle.fill;
    // Left wing
    final leftWingPath = Path()
      ..moveTo(pos.dx - 18, pos.dy + 10)
      ..lineTo(pos.dx - 30, pos.dy + 22)
      ..lineTo(pos.dx - 10, pos.dy + 22)
      ..close();
    canvas.drawPath(leftWingPath, wingPaint);
    // Right wing
    final rightWingPath = Path()
      ..moveTo(pos.dx + 18, pos.dy + 10)
      ..lineTo(pos.dx + 30, pos.dy + 22)
      ..lineTo(pos.dx + 10, pos.dy + 22)
      ..close();
    canvas.drawPath(rightWingPath, wingPaint);

    // Outline
    final outlinePaint = Paint()
      ..color = Colors.lightBlueAccent.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(bodyPath, outlinePaint);
  }

  void _drawEnemies(Canvas canvas) {
    for (final enemy in engine.enemies) {
      if (enemy.isExploding) {
        _drawEnemyExplosion(canvas, enemy);
        continue;
      }
      switch (enemy.type) {
        case EnemyType.basic:
          _drawBasicEnemy(canvas, enemy);
          break;
        case EnemyType.fast:
          _drawFastEnemy(canvas, enemy);
          break;
        case EnemyType.tank:
          _drawTankEnemy(canvas, enemy);
          break;
        case EnemyType.boss:
          _drawBossEnemy(canvas, enemy);
          break;
      }

      // Health bar for boss and tank
      if (enemy.type == EnemyType.boss || enemy.type == EnemyType.tank) {
        _drawHealthBar(canvas, enemy);
      }
    }
  }

  void _drawBasicEnemy(Canvas canvas, enemy) {
    final pos = enemy.position;

    // Glow
    final glowPaint = Paint()
      ..color = Colors.red.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(pos, 24, glowPaint);

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFFCC2222)
      ..style = PaintingStyle.fill;
    final bodyPath = Path()
      ..moveTo(pos.dx, pos.dy + 24) // nose down
      ..lineTo(pos.dx - 16, pos.dy - 8)
      ..lineTo(pos.dx - 8, pos.dy - 18)
      ..lineTo(pos.dx + 8, pos.dy - 18)
      ..lineTo(pos.dx + 16, pos.dy - 8)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Wings
    final wingPaint = Paint()
      ..color = const Color(0xFF881111)
      ..style = PaintingStyle.fill;
    final leftWingPath = Path()
      ..moveTo(pos.dx - 16, pos.dy - 8)
      ..lineTo(pos.dx - 28, pos.dy + 8)
      ..lineTo(pos.dx - 8, pos.dy + 16)
      ..close();
    final rightWingPath = Path()
      ..moveTo(pos.dx + 16, pos.dy - 8)
      ..lineTo(pos.dx + 28, pos.dy + 8)
      ..lineTo(pos.dx + 8, pos.dy + 16)
      ..close();
    canvas.drawPath(leftWingPath, wingPaint);
    canvas.drawPath(rightWingPath, wingPaint);

    // Eye glow
    final eyePaint = Paint()
      ..color = Colors.redAccent
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(pos.dx, pos.dy - 5), 4, eyePaint);
    final eyeCorePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(pos.dx, pos.dy - 5), 2, eyeCorePaint);
  }

  void _drawFastEnemy(Canvas canvas, enemy) {
    final pos = enemy.position;

    final glowPaint = Paint()
      ..color = Colors.orange.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(pos, 20, glowPaint);

    final bodyPaint = Paint()
      ..color = const Color(0xFFFF6600)
      ..style = PaintingStyle.fill;
    final bodyPath = Path()
      ..moveTo(pos.dx, pos.dy + 20)
      ..lineTo(pos.dx - 12, pos.dy - 6)
      ..lineTo(pos.dx, pos.dy - 18)
      ..lineTo(pos.dx + 12, pos.dy - 6)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    final detailPaint = Paint()
      ..color = Colors.yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(bodyPath, detailPaint);
  }

  void _drawTankEnemy(Canvas canvas, enemy) {
    final pos = enemy.position;

    final glowPaint = Paint()
      ..color = Colors.purple.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(pos, 34, glowPaint);

    final bodyPaint = Paint()
      ..color = const Color(0xFF662288)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: pos, width: 55, height: 50),
      bodyPaint,
    );

    // Armor plates
    final armorPaint = Paint()
      ..color = const Color(0xFF884499)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(pos.dx, pos.dy - 5), width: 40, height: 30),
      armorPaint,
    );

    // Cannon
    final cannonPaint = Paint()
      ..color = const Color(0xFF440066)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(pos.dx, pos.dy + 22), width: 10, height: 18),
      cannonPaint,
    );

    // Health indicator color
    double healthPct = enemy.health / enemy.maxHealth;
    final healthGlowPaint = Paint()
      ..color = Color.lerp(Colors.red, Colors.green, healthPct)!.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(pos, 15, healthGlowPaint);
  }

  void _drawBossEnemy(Canvas canvas, enemy) {
    final pos = enemy.position;
    double pulse = 0.8 + 0.2 * sin(frame * 0.1);

    // Big glow
    final glowPaint = Paint()
      ..color = Colors.deepPurple.withOpacity(0.3 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(pos, 70, glowPaint);

    // Main hull
    final hullPaint = Paint()
      ..color = const Color(0xFF1A0033)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: pos, width: 100, height: 80),
      hullPaint,
    );

    // Hull armor
    final armorPaint = Paint()
      ..color = const Color(0xFF330066)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(pos.dx, pos.dy - 10), width: 80, height: 55),
      armorPaint,
    );

    // Side wings
    final wingPaint = Paint()
      ..color = const Color(0xFF220044)
      ..style = PaintingStyle.fill;
    final leftWing = Path()
      ..moveTo(pos.dx - 50, pos.dy)
      ..lineTo(pos.dx - 80, pos.dy - 20)
      ..lineTo(pos.dx - 80, pos.dy + 20)
      ..lineTo(pos.dx - 50, pos.dy + 30)
      ..close();
    final rightWing = Path()
      ..moveTo(pos.dx + 50, pos.dy)
      ..lineTo(pos.dx + 80, pos.dy - 20)
      ..lineTo(pos.dx + 80, pos.dy + 20)
      ..lineTo(pos.dx + 50, pos.dy + 30)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);

    // Cannons
    final cannonPaint = Paint()
      ..color = const Color(0xFF550088)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromCenter(center: Offset(pos.dx - 20, pos.dy + 42), width: 8, height: 20), cannonPaint);
    canvas.drawRect(Rect.fromCenter(center: Offset(pos.dx, pos.dy + 45), width: 10, height: 24), cannonPaint);
    canvas.drawRect(Rect.fromCenter(center: Offset(pos.dx + 20, pos.dy + 42), width: 8, height: 20), cannonPaint);

    // Glowing eyes
    final eyeGlowPaint = Paint()
      ..color = Colors.red.withOpacity(0.8 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(pos.dx - 20, pos.dy - 10), 8, eyeGlowPaint);
    canvas.drawCircle(Offset(pos.dx + 20, pos.dy - 10), 8, eyeGlowPaint);

    final eyeCorePaint = Paint()..color = Colors.redAccent;
    canvas.drawCircle(Offset(pos.dx - 20, pos.dy - 10), 4, eyeCorePaint);
    canvas.drawCircle(Offset(pos.dx + 20, pos.dy - 10), 4, eyeCorePaint);

    // Boss label
    final tp = TextPainter(
      text: const TextSpan(
        text: 'BOSS',
        style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - 48));
  }

  void _drawHealthBar(Canvas canvas, enemy) {
    final pos = enemy.position;
    double barWidth = enemy.width * 1.1;
    double barHeight = 6;
    double barY = pos.dy - enemy.height / 2 - 12;
    double healthPct = enemy.health / enemy.maxHealth;

    // Background
    final bgPaint = Paint()..color = Colors.grey.shade800;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pos.dx, barY), width: barWidth, height: barHeight),
        const Radius.circular(3),
      ),
      bgPaint,
    );

    // Fill
    final fillPaint = Paint()
      ..color = Color.lerp(Colors.red, Colors.green, healthPct)!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          pos.dx - barWidth / 2,
          barY - barHeight / 2,
          barWidth * healthPct,
          barHeight,
        ),
        const Radius.circular(3),
      ),
      fillPaint,
    );
  }

  void _drawEnemyExplosion(Canvas canvas, enemy) {
    double progress = 1.0 - (enemy.explosionTimer / 30.0);
    final paint = Paint()
      ..color = Colors.orange.withOpacity(1.0 - progress)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 + progress * 20);
    canvas.drawCircle(enemy.position, enemy.width * (0.5 + progress), paint);
  }

  void _drawPlayerBullets(Canvas canvas) {
    for (final bullet in engine.playerBullets) {
      final glowPaint = Paint()
        ..color = Colors.greenAccent.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawOval(bullet.rect.inflate(4), glowPaint);

      final bulletPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.greenAccent],
        ).createShader(bullet.rect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bullet.rect, const Radius.circular(3)),
        bulletPaint,
      );
    }
  }

  void _drawEnemyBullets(Canvas canvas) {
    for (final bullet in engine.enemyBullets) {
      final glowPaint = Paint()
        ..color = Colors.redAccent.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawOval(bullet.rect.inflate(3), glowPaint);

      final bulletPaint = Paint()
        ..color = const Color(0xFFFF4444)
        ..style = PaintingStyle.fill;
      canvas.drawOval(bullet.rect, bulletPaint);
    }
  }

  void _drawCoins(Canvas canvas) {
    for (final coin in engine.coins) {
      double scale = 1.0 + 0.15 * sin(coin.pulseAnim);

      // Glow
      final glowPaint = Paint()
        ..color = _coinColor(coin.type).withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(coin.position, coin.size / 2 * scale + 4, glowPaint);

      // Coin body
      final coinPaint = Paint()
        ..color = _coinColor(coin.type)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(coin.position, coin.size / 2 * scale, coinPaint);

      // Coin inner highlight
      final innerPaint = Paint()
        ..color = Colors.white.withOpacity(0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(coin.position.dx - coin.size / 8, coin.position.dy - coin.size / 8),
        coin.size / 6 * scale,
        innerPaint,
      );

      // Coin symbol
      final tp = TextPainter(
        text: TextSpan(
          text: _coinSymbol(coin.type),
          style: TextStyle(
            color: Colors.white,
            fontSize: coin.size * 0.45 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          coin.position.dx - tp.width / 2,
          coin.position.dy - tp.height / 2,
        ),
      );
    }
  }

  Color _coinColor(CoinType type) {
    switch (type) {
      case CoinType.small:
        return const Color(0xFFFFD700);
      case CoinType.medium:
        return const Color(0xFFFFAA00);
      case CoinType.large:
        return const Color(0xFFFF8800);
    }
  }

  String _coinSymbol(CoinType type) {
    switch (type) {
      case CoinType.small: return '1';
      case CoinType.medium: return '3';
      case CoinType.large: return '5';
    }
  }

  void _drawPowerUps(Canvas canvas) {
    for (final powerUp in engine.powerUps) {
      canvas.save();
      canvas.translate(powerUp.position.dx, powerUp.position.dy);
      canvas.rotate(powerUp.rotation);

      // Glow
      final glowPaint = Paint()
        ..color = powerUp.color.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(Offset.zero, powerUp.size / 2 + 4, glowPaint);

      // Body (hexagon)
      final bodyPaint = Paint()
        ..color = powerUp.color.withOpacity(0.9)
        ..style = PaintingStyle.fill;
      final hexPath = _createHexagonPath(powerUp.size / 2);
      canvas.drawPath(hexPath, bodyPaint);

      final outlinePaint = Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawPath(hexPath, outlinePaint);

      // Label
      canvas.rotate(-powerUp.rotation); // Un-rotate text
      final tp = TextPainter(
        text: TextSpan(
          text: powerUp.label,
          style: TextStyle(
            color: Colors.white,
            fontSize: powerUp.size * 0.45,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));

      canvas.restore();
    }
  }

  Path _createHexagonPath(double radius) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      double angle = (pi / 3) * i - pi / 6;
      double x = radius * cos(angle);
      double y = radius * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  void _drawExplosions(Canvas canvas) {
    for (final explosion in engine.explosions) {
      double progress = explosion.progress;
      double radius = explosion.size / 2 * (0.3 + progress * 1.4);

      // Outer explosion
      final outerPaint = Paint()
        ..color = Colors.orange.withOpacity((1.0 - progress) * 0.8)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 + progress * 15);
      canvas.drawCircle(explosion.position, radius * 1.3, outerPaint);

      // Inner core
      final innerPaint = Paint()
        ..color = Colors.white.withOpacity((1.0 - progress) * 0.9)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(explosion.position, radius * 0.5, innerPaint);

      // Shockwave ring
      if (progress > 0.2) {
        final ringPaint = Paint()
          ..color = Colors.yellow.withOpacity((1.0 - progress) * 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - progress);
        canvas.drawCircle(explosion.position, radius * 1.6, ringPaint);
      }
    }
  }

  @override
  bool shouldRepaint(GamePainter oldDelegate) => true;
}
