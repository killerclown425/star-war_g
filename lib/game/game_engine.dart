import 'dart:math';
import 'package:flutter/material.dart';
import 'package:star_war_game/models/bullet.dart';
import 'package:star_war_game/models/coin.dart';
import 'package:star_war_game/models/enemy.dart';
import 'package:star_war_game/models/explosion.dart';
import 'package:star_war_game/models/player.dart';
import 'package:star_war_game/models/powerup.dart';
import 'package:star_war_game/models/star.dart';
import 'package:star_war_game/models/ship_type.dart';
import 'package:star_war_game/models/galaxy_type.dart';

class GameEngine extends ChangeNotifier {
  final double screenWidth;
  final double screenHeight;
  final ShipData shipData;
  final GalaxyData galaxyData;
  final Random _random = Random();

  late Player player;
  List<Enemy> enemies = [];
  List<Bullet> playerBullets = [];
  List<Bullet> enemyBullets = [];
  List<Coin> coins = [];
  List<Star> stars = [];
  List<Explosion> explosions = [];
  List<PowerUp> powerUps = [];

  int _frameCount = 0;
  int _enemySpawnTimer = 0;
  int _enemySpawnInterval = 80;
  int _coinSpawnTimer = 0;
  int _coinSpawnInterval = 120;
  int _powerUpSpawnTimer = 0;
  int _powerUpSpawnInterval = 500;
  int _playerShootTimer = 0;
  late int _playerShootInterval;
  late int _playerBulletDamage;
  bool _isRapidFire = false;
  int _rapidFireTimer = 0;
  bool _isMultiShot = false;
  int _multiShotTimer = 0;
  bool _hasShield = false;
  int _shieldTimer = 0;
  int _bossSpawnScore = 500;

  // Callbacks
  VoidCallback? onScoreAdd;
  Function(int)? onCoinCollect; // passes coin value
  VoidCallback? onLifeLost;
  VoidCallback? onGameOver;
  Function(int)? onScorePoints;

  int score = 0;
  int lives = 3;
  int coinsCollected = 0;
  int level = 1;

  GameEngine({
    required this.screenWidth,
    required this.screenHeight,
    required this.shipData,
    required this.galaxyData,
  }) {
    _playerShootInterval = shipData.shootInterval;
    _playerBulletDamage = shipData.bulletDamage;
    lives = shipData.lives;
    _init();
  }

  void _init() {
    player = Player(
      position: Offset(screenWidth / 2, screenHeight - 100),
    );
    _spawnStars();
  }

  void _spawnStars() {
    for (int i = 0; i < 80; i++) {
      stars.add(Star.random(screenWidth, screenHeight));
    }
  }

  void update() {
    _frameCount++;
    _updateStars();
    _updatePlayer();
    _spawnEnemies();
    _updateEnemies();
    _updatePlayerBullets();
    _updateEnemyBullets();
    _spawnCoins();
    _updateCoins();
    _spawnPowerUps();
    _updatePowerUps();
    _updateExplosions();
    _checkCollisions();
    _updateTimers();
    notifyListeners();
  }

  void _updateTimers() {
    if (_isRapidFire) {
      _rapidFireTimer--;
      if (_rapidFireTimer <= 0) {
        _isRapidFire = false;
        _playerShootInterval = shipData.shootInterval;
      }
    }
    if (_isMultiShot) {
      _multiShotTimer--;
      if (_multiShotTimer <= 0) {
        _isMultiShot = false;
      }
    }
    if (_hasShield) {
      _shieldTimer--;
      if (_shieldTimer <= 0) {
        _hasShield = false;
      }
    }
  }

  void _updateStars() {
    for (final star in stars) {
      star.update(screenHeight, screenWidth);
    }
  }

  void _updatePlayer() {
    player.update();
  }

  void movePlayer(Offset delta) {
    final spd = shipData.speed;
    double newX = (player.position.dx + delta.dx * spd)
        .clamp(player.width / 2, screenWidth - player.width / 2);
    double newY = (player.position.dy + delta.dy * spd)
        .clamp(player.height / 2, screenHeight - player.height / 2);
    player.position = Offset(newX, newY);
  }

  void setPlayerPosition(Offset position) {
    double newX = position.dx.clamp(player.width / 2, screenWidth - player.width / 2);
    double newY = position.dy.clamp(player.height / 2, screenHeight - player.height / 2);
    player.position = Offset(newX, newY);
  }

  void autoShoot() {
    _playerShootTimer++;
    if (_playerShootTimer >= _playerShootInterval) {
      _playerShootTimer = 0;
      _firePlayerBullets();
    }
  }

  void _firePlayerBullets() {
    // Destroyer always fires multi-shot by default
    bool multiShot = _isMultiShot || shipData.type == ShipType.destroyer;

    if (multiShot) {
      playerBullets.add(Bullet(
        position: Offset(player.position.dx, player.position.dy - player.height / 2),
        type: BulletType.player,
        speed: 12,
        damage: _playerBulletDamage,
      ));
      playerBullets.add(Bullet(
        position: Offset(player.position.dx - 15, player.position.dy - player.height / 3),
        type: BulletType.player,
        speed: 12,
        damage: _playerBulletDamage,
      ));
      playerBullets.add(Bullet(
        position: Offset(player.position.dx + 15, player.position.dy - player.height / 3),
        type: BulletType.player,
        speed: 12,
        damage: _playerBulletDamage,
      ));
    } else {
      playerBullets.add(Bullet(
        position: Offset(player.position.dx, player.position.dy - player.height / 2),
        type: BulletType.player,
        speed: 12,
        damage: _playerBulletDamage,
      ));
    }
  }

  void _spawnEnemies() {
    _enemySpawnTimer++;
    if (_enemySpawnTimer >= _enemySpawnInterval) {
      _enemySpawnTimer = 0;
      _spawnEnemy();
      // Speed up over time
      _enemySpawnInterval = max(25, 80 - (level * 5));
    }

    // Boss spawn
    if (score >= _bossSpawnScore && !enemies.any((e) => e.type == EnemyType.boss)) {
      _spawnBoss();
      _bossSpawnScore += 1000;
    }
  }

  /// Enemy speed is boosted by the galaxy's enemySpeedBonus percentage.
  double _applyGalaxySpeed(double baseSpeed) {
    return baseSpeed * (1.0 + galaxyData.enemySpeedBonus / 100.0);
  }

  void _spawnEnemy() {
    EnemyType type;
    double rand = _random.nextDouble();
    if (level >= 5) {
      if (rand < 0.35) {
        type = EnemyType.basic;
      } else if (rand < 0.6) {
        type = EnemyType.fast;
      } else {
        type = EnemyType.tank;
      }
    } else if (level >= 3) {
      if (rand < 0.5) {
        type = EnemyType.basic;
      } else if (rand < 0.8) {
        type = EnemyType.fast;
      } else {
        type = EnemyType.tank;
      }
    } else {
      type = rand < 0.7 ? EnemyType.basic : EnemyType.fast;
    }

    final x = _random.nextDouble() * (screenWidth - 60) + 30;
    final enemy = Enemy(
      position: Offset(x, -60),
      type: type,
    );
    // Apply galaxy speed bonus
    enemy.speed = _applyGalaxySpeed(enemy.speed);
    enemies.add(enemy);
  }

  void _spawnBoss() {
    final enemy = Enemy(
      position: Offset(screenWidth / 2, -100),
      type: EnemyType.boss,
    );
    enemy.speed = _applyGalaxySpeed(enemy.speed);
    enemies.add(enemy);
  }

  void _updateEnemies() {
    for (int i = enemies.length - 1; i >= 0; i--) {
      final enemy = enemies[i];

      if (enemy.isExploding) {
        enemy.explosionTimer--;
        if (enemy.explosionTimer <= 0) {
          enemies.removeAt(i);
        }
        continue;
      }

      // Move enemy
      enemy.updateOscillation();
      double oscillateX = sin(enemy.oscillation) * 40;

      if (enemy.type == EnemyType.boss) {
        // Boss moves sideways
        double targetX = screenWidth / 2 + oscillateX * 2;
        double dx = (targetX - enemy.position.dx) * 0.02;
        enemy.position = Offset(
          enemy.position.dx + dx,
          enemy.position.dy + (enemy.speed * 0.5),
        );
        if (enemy.position.dy > screenHeight * 0.15) {
          enemy.position = Offset(enemy.position.dx, screenHeight * 0.15);
        }
      } else {
        enemy.position = Offset(
          enemy.position.dx + oscillateX * 0.05,
          enemy.position.dy + enemy.speed,
        );
      }

      // Enemy shooting
      enemy.shootTimer++;
      if (enemy.shootTimer >= enemy.shootInterval) {
        enemy.shootTimer = 0;
        _enemyShoot(enemy);
      }

      // Remove if off screen
      if (enemy.position.dy > screenHeight + enemy.height) {
        enemies.removeAt(i);
      }
    }
  }

  void _enemyShoot(Enemy enemy) {
    if (enemy.type == EnemyType.boss) {
      // Boss fires 3 bullets
      for (int i = -1; i <= 1; i++) {
        enemyBullets.add(Bullet(
          position: Offset(enemy.position.dx + i * 20, enemy.position.dy + enemy.height / 2),
          type: BulletType.enemy,
          speed: 5,
          angle: i.toDouble(),
          damage: 1,
        ));
      }
    } else {
      enemyBullets.add(Bullet(
        position: Offset(enemy.position.dx, enemy.position.dy + enemy.height / 2),
        type: BulletType.enemy,
        speed: 4 + level * 0.5,
        angle: _random.nextDouble() * 2 - 1,
        damage: 1,
      ));
    }
  }

  void _updatePlayerBullets() {
    for (int i = playerBullets.length - 1; i >= 0; i--) {
      playerBullets[i].update();
      if (playerBullets[i].isOffScreen(screenHeight, screenWidth)) {
        playerBullets.removeAt(i);
      }
    }
  }

  void _updateEnemyBullets() {
    for (int i = enemyBullets.length - 1; i >= 0; i--) {
      enemyBullets[i].update();
      if (enemyBullets[i].isOffScreen(screenHeight, screenWidth)) {
        enemyBullets.removeAt(i);
      }
    }
  }

  void _spawnCoins() {
    _coinSpawnTimer++;
    if (_coinSpawnTimer >= _coinSpawnInterval) {
      _coinSpawnTimer = 0;
      _spawnCoin();
    }
  }

  void _spawnCoin() {
    final x = _random.nextDouble() * (screenWidth - 40) + 20;
    CoinType type;
    double rand = _random.nextDouble();
    if (rand < 0.6) {
      type = CoinType.small;
    } else if (rand < 0.85) {
      type = CoinType.medium;
    } else {
      type = CoinType.large;
    }
    coins.add(Coin(
      position: Offset(x, -20),
      type: type,
      speed: 1.5 + _random.nextDouble(),
    ));
  }

  void _updateCoins() {
    for (int i = coins.length - 1; i >= 0; i--) {
      coins[i].update();
      if (coins[i].isOffScreen(screenHeight)) {
        coins.removeAt(i);
      }
    }
  }

  void _spawnPowerUps() {
    _powerUpSpawnTimer++;
    if (_powerUpSpawnTimer >= _powerUpSpawnInterval) {
      _powerUpSpawnTimer = 0;
      _spawnPowerUp();
    }
  }

  void _spawnPowerUp() {
    final x = _random.nextDouble() * (screenWidth - 60) + 30;
    final types = PowerUpType.values;
    final type = types[_random.nextInt(types.length)];
    powerUps.add(PowerUp(
      position: Offset(x, -20),
      type: type,
    ));
  }

  void _updatePowerUps() {
    for (int i = powerUps.length - 1; i >= 0; i--) {
      powerUps[i].update();
      if (powerUps[i].isOffScreen(screenHeight)) {
        powerUps.removeAt(i);
      }
    }
  }

  void _updateExplosions() {
    for (int i = explosions.length - 1; i >= 0; i--) {
      explosions[i].update();
      if (explosions[i].isFinished) {
        explosions.removeAt(i);
      }
    }
  }

  void _checkCollisions() {
    // Player bullets vs enemies
    for (int bi = playerBullets.length - 1; bi >= 0; bi--) {
      final bullet = playerBullets[bi];
      for (int ei = enemies.length - 1; ei >= 0; ei--) {
        final enemy = enemies[ei];
        if (enemy.isExploding) continue;
        if (bullet.rect.overlaps(enemy.rect)) {
          enemy.takeDamage(bullet.damage);
          playerBullets.removeAt(bi);
          if (enemy.isDead) {
            explosions.add(Explosion(
              position: enemy.position,
              isBig: enemy.type == EnemyType.boss || enemy.type == EnemyType.tank,
            ));
            // Drop coins on enemy death
            _dropCoinsOnDeath(enemy);
            int pts = enemy.points;
            score += pts;
            level = (score ~/ 500) + 1;
            onScorePoints?.call(pts);
          }
          break;
        }
      }
    }

    // Enemy bullets vs player
    for (int bi = enemyBullets.length - 1; bi >= 0; bi--) {
      final bullet = enemyBullets[bi];
      if (bullet.rect.overlaps(player.rect) && !player.isInvincible) {
        if (_hasShield) {
          _hasShield = false;
          _shieldTimer = 0;
          enemyBullets.removeAt(bi);
          explosions.add(Explosion(position: player.position));
        } else {
          lives--;
          player.takeDamage();
          enemyBullets.removeAt(bi);
          explosions.add(Explosion(position: player.position));
          if (lives <= 0) {
            onGameOver?.call();
          } else {
            onLifeLost?.call();
          }
        }
      }
    }

    // Enemies vs player collision
    for (int ei = enemies.length - 1; ei >= 0; ei--) {
      final enemy = enemies[ei];
      if (enemy.isExploding) continue;
      if (enemy.rect.overlaps(player.rect) && !player.isInvincible) {
        if (_hasShield) {
          _hasShield = false;
          enemy.takeDamage(enemy.health);
          explosions.add(Explosion(position: enemy.position, isBig: true));
        } else {
          lives--;
          player.takeDamage();
          enemy.takeDamage(enemy.health);
          explosions.add(Explosion(position: player.position));
          if (lives <= 0) {
            onGameOver?.call();
          } else {
            onLifeLost?.call();
          }
        }
      }
    }

    // Player vs coins
    for (int ci = coins.length - 1; ci >= 0; ci--) {
      final coin = coins[ci];
      if (coin.rect.overlaps(player.rect) && !coin.isCollected) {
        coin.isCollected = true;
        coins.removeAt(ci);
        // Apply galaxy coin multiplier
        int earned = (coin.value * galaxyData.coinMultiplier).round();
        if (earned < 1) earned = 1;
        coinsCollected += earned;
        onCoinCollect?.call(earned);
      }
    }

    // Player vs power-ups
    for (int pi = powerUps.length - 1; pi >= 0; pi--) {
      final powerUp = powerUps[pi];
      if (powerUp.rect.overlaps(player.rect) && !powerUp.isCollected) {
        powerUp.isCollected = true;
        powerUps.removeAt(pi);
        _applyPowerUp(powerUp.type);
      }
    }
  }

  void _dropCoinsOnDeath(Enemy enemy) {
    int numCoins = 0;
    switch (enemy.type) {
      case EnemyType.basic:
        numCoins = _random.nextInt(2); // 0 or 1
        break;
      case EnemyType.fast:
        numCoins = _random.nextBool() ? 1 : 0;
        break;
      case EnemyType.tank:
        numCoins = _random.nextInt(3) + 1; // 1 to 3
        break;
      case EnemyType.boss:
        numCoins = _random.nextInt(5) + 5; // 5 to 9
        break;
    }
    for (int i = 0; i < numCoins; i++) {
      double offsetX = (_random.nextDouble() - 0.5) * 40;
      CoinType type = enemy.type == EnemyType.boss
          ? (_random.nextBool() ? CoinType.large : CoinType.medium)
          : CoinType.small;
      coins.add(Coin(
        position: Offset(enemy.position.dx + offsetX, enemy.position.dy),
        type: type,
        speed: 2.5 + _random.nextDouble() * 1.5,
      ));
    }
  }

  void _applyPowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.shield:
        _hasShield = true;
        _shieldTimer = 300;
        break;
      case PowerUpType.rapidFire:
        _isRapidFire = true;
        _rapidFireTimer = 300;
        _playerShootInterval = max(4, shipData.shootInterval ~/ 3);
        break;
      case PowerUpType.multiShot:
        _isMultiShot = true;
        _multiShotTimer = 300;
        break;
      case PowerUpType.extraLife:
        if (lives < 5) lives++;
        onLifeLost?.call(); // Reuse to refresh UI
        break;
    }
  }

  bool get hasShield => _hasShield;
  bool get isRapidFire => _isRapidFire;
  bool get isMultiShot => _isMultiShot;
  int get shieldTimer => _shieldTimer;
  int get rapidFireTimer => _rapidFireTimer;
  int get multiShotTimer => _multiShotTimer;
}
