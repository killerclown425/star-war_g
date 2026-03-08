import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:star_war_game/models/game_state.dart';
import 'package:star_war_game/models/ship_type.dart';
import 'package:star_war_game/models/galaxy_type.dart';
import 'package:star_war_game/widgets/animated_star_field.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showFeedback(String msg) {
    setState(() => _feedback = msg);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _feedback = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const AnimatedStarField(),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white24),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black38,
                          ),
                          child: const Icon(Icons.arrow_back,
                              color: Colors.white70, size: 22),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'SHOP',
                        style: TextStyle(
                          color: Colors.yellowAccent,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6,
                          shadows: [
                            Shadow(color: Colors.orange, blurRadius: 12),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Coin balance
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.1),
                          border: Border.all(
                              color: const Color(0xFFFFD700).withOpacity(0.6)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on,
                                color: Color(0xFFFFD700), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              '${gameState.totalCoins}',
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Tabs
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white12),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white.withOpacity(0.04),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: Colors.blueAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    labelColor: Colors.cyanAccent,
                    unselectedLabelColor: Colors.white38,
                    labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 2),
                    tabs: const [
                      Tab(
                        icon: Icon(Icons.rocket, size: 18),
                        text: 'VAISSEAUX',
                      ),
                      Tab(
                        icon: Icon(Icons.public, size: 18),
                        text: 'GALAXIES',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _ShipsTab(
                        gameState: gameState,
                        onFeedback: _showFeedback,
                      ),
                      _GalaxiesTab(
                        gameState: gameState,
                        onFeedback: _showFeedback,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Feedback toast
          if (_feedback != null)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    border: Border.all(color: Colors.cyanAccent.withOpacity(0.6)),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    _feedback!,
                    style: const TextStyle(
                        color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────── Ships Tab ─────────────────────────

class _ShipsTab extends StatelessWidget {
  final GameState gameState;
  final void Function(String) onFeedback;

  const _ShipsTab({required this.gameState, required this.onFeedback});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: kShips.length,
      itemBuilder: (context, index) {
        final ship = kShips[index];
        final owned = gameState.ownsShip(ship.type);
        final selected = gameState.selectedShip == ship.type;
        final canAfford = gameState.totalCoins >= ship.cost;

        return _ShipCard(
          ship: ship,
          owned: owned,
          selected: selected,
          canAfford: canAfford,
          onTap: () {
            if (owned) {
              gameState.selectShip(ship.type);
              onFeedback('${ship.name} sélectionné!');
            } else if (canAfford) {
              gameState.buyShip(ship.type);
              onFeedback('${ship.name} acheté!');
            } else {
              onFeedback(
                  'Pas assez de coins! (${ship.cost - gameState.totalCoins} manquants)');
            }
          },
        );
      },
    );
  }
}

class _ShipCard extends StatelessWidget {
  final ShipData ship;
  final bool owned;
  final bool selected;
  final bool canAfford;
  final VoidCallback onTap;

  const _ShipCard({
    required this.ship,
    required this.owned,
    required this.selected,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    if (selected) {
      borderColor = Colors.cyanAccent;
    } else if (owned) {
      borderColor = Colors.greenAccent.withOpacity(0.6);
    } else if (canAfford) {
      borderColor = Colors.yellowAccent.withOpacity(0.6);
    } else {
      borderColor = Colors.white12;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: selected ? 2.0 : 1.0),
          borderRadius: BorderRadius.circular(12),
          color: selected
              ? Colors.cyan.withOpacity(0.08)
              : Colors.white.withOpacity(0.03),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.2),
                    blurRadius: 12,
                  )
                ]
              : [],
        ),
        child: Row(
          children: [
            // Ship preview
            SizedBox(
              width: 70,
              height: 80,
              child: CustomPaint(
                painter: _ShipPreviewPainter(ship: ship),
              ),
            ),
            const SizedBox(width: 16),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        ship.name,
                        style: TextStyle(
                          color: ship.primaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.cyan.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.cyanAccent),
                          ),
                          child: const Text('ACTIF',
                              style: TextStyle(
                                  color: Colors.cyanAccent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ship.description,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.6), fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  // Stats row
                  Row(
                    children: [
                      _StatChip(
                          icon: Icons.flash_on,
                          label: 'DMG ${ship.bulletDamage}',
                          color: Colors.orangeAccent),
                      const SizedBox(width: 6),
                      _StatChip(
                          icon: Icons.favorite,
                          label: 'VIE ${ship.lives}',
                          color: Colors.redAccent),
                      const SizedBox(width: 6),
                      _StatChip(
                          icon: Icons.speed,
                          label:
                              'SPD ${ship.speed.toStringAsFixed(1)}x',
                          color: Colors.greenAccent),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Action button
            _ShopButton(
              owned: owned,
              selected: selected,
              cost: ship.cost,
              canAfford: canAfford,
              onTap: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Galaxies Tab ──────────────────────

class _GalaxiesTab extends StatelessWidget {
  final GameState gameState;
  final void Function(String) onFeedback;

  const _GalaxiesTab({required this.gameState, required this.onFeedback});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: kGalaxies.length,
      itemBuilder: (context, index) {
        final galaxy = kGalaxies[index];
        final unlocked = gameState.hasGalaxy(galaxy.type);
        final selected = gameState.selectedGalaxy == galaxy.type;
        final canAfford = gameState.totalCoins >= galaxy.cost;

        return _GalaxyCard(
          galaxy: galaxy,
          unlocked: unlocked,
          selected: selected,
          canAfford: canAfford,
          onTap: () {
            if (unlocked) {
              gameState.selectGalaxy(galaxy.type);
              onFeedback('${galaxy.name} sélectionnée!');
            } else if (canAfford) {
              gameState.buyGalaxy(galaxy.type);
              onFeedback('${galaxy.name} débloquée!');
            } else {
              onFeedback(
                  'Pas assez de coins! (${galaxy.cost - gameState.totalCoins} manquants)');
            }
          },
        );
      },
    );
  }
}

class _GalaxyCard extends StatelessWidget {
  final GalaxyData galaxy;
  final bool unlocked;
  final bool selected;
  final bool canAfford;
  final VoidCallback onTap;

  const _GalaxyCard({
    required this.galaxy,
    required this.unlocked,
    required this.selected,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = galaxy.backgroundColors.length > 1
        ? galaxy.backgroundColors[1]
        : Colors.blueAccent;
    Color borderColor;
    if (selected) {
      borderColor = Colors.cyanAccent;
    } else if (unlocked) {
      borderColor = Colors.greenAccent.withOpacity(0.6);
    } else if (canAfford) {
      borderColor = Colors.yellowAccent.withOpacity(0.6);
    } else {
      borderColor = Colors.white12;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: selected ? 2.0 : 1.0),
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              galaxy.backgroundColors.first.withOpacity(0.6),
              galaxy.backgroundColors.last.withOpacity(0.2),
            ],
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.2),
                    blurRadius: 12,
                  )
                ]
              : [],
        ),
        child: Row(
          children: [
            // Galaxy preview sphere
            SizedBox(
              width: 70,
              height: 70,
              child: CustomPaint(
                painter: _GalaxyPreviewPainter(galaxy: galaxy),
              ),
            ),
            const SizedBox(width: 16),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        galaxy.name,
                        style: TextStyle(
                          color: galaxy.starColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.cyan.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.cyanAccent),
                          ),
                          child: const Text('ACTIVE',
                              style: TextStyle(
                                  color: Colors.cyanAccent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    galaxy.description,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.6), fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _StatChip(
                          icon: Icons.speed,
                          label:
                              '+${galaxy.enemySpeedBonus}% difficulté',
                          color: Colors.redAccent),
                      const SizedBox(width: 6),
                      _StatChip(
                          icon: Icons.monetization_on,
                          label:
                              'x${galaxy.coinMultiplier.toStringAsFixed(0)} coins',
                          color: const Color(0xFFFFD700)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _ShopButton(
              owned: unlocked,
              selected: selected,
              cost: galaxy.cost,
              canAfford: canAfford,
              onTap: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Shared Widgets ────────────────────

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 10),
          const SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 9, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ShopButton extends StatelessWidget {
  final bool owned;
  final bool selected;
  final int cost;
  final bool canAfford;
  final VoidCallback onTap;

  const _ShopButton({
    required this.owned,
    required this.selected,
    required this.cost,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (owned) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? Colors.cyan.withOpacity(0.2)
                : Colors.greenAccent.withOpacity(0.1),
            border: Border.all(
              color: selected ? Colors.cyanAccent : Colors.greenAccent,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            selected ? 'ACTIF' : 'ÉQUIPER',
            style: TextStyle(
              color: selected ? Colors.cyanAccent : Colors.greenAccent,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: canAfford
              ? Colors.yellowAccent.withOpacity(0.1)
              : Colors.white.withOpacity(0.03),
          border: Border.all(
            color: canAfford
                ? Colors.yellowAccent.withOpacity(0.8)
                : Colors.white24,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.monetization_on,
              color: canAfford
                  ? const Color(0xFFFFD700)
                  : Colors.white38,
              size: 14,
            ),
            const SizedBox(height: 2),
            Text(
              '$cost',
              style: TextStyle(
                color: canAfford
                    ? Colors.yellowAccent
                    : Colors.white38,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Painters ──────────────────────────

class _ShipPreviewPainter extends CustomPainter {
  final ShipData ship;
  _ShipPreviewPainter({required this.ship});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Engine glow
    final glowPaint = Paint()
      ..color = ship.exhaustColor.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 18), width: 18, height: 10),
      glowPaint,
    );

    // Exhaust
    final exhaustPaint = Paint()
      ..color = ship.exhaustColor.withOpacity(0.7);
    final exhaustPath = Path()
      ..moveTo(cx - 6, cy + 12)
      ..lineTo(cx + 6, cy + 12)
      ..lineTo(cx + 3, cy + 26)
      ..lineTo(cx - 3, cy + 26)
      ..close();
    canvas.drawPath(exhaustPath, exhaustPaint);

    // Body
    final bodyPaint = Paint()
      ..color = ship.primaryColor
      ..style = PaintingStyle.fill;
    final bodyPath = Path()
      ..moveTo(cx, cy - 22)
      ..lineTo(cx - 12, cy + 6)
      ..lineTo(cx - 7, cy + 14)
      ..lineTo(cx + 7, cy + 14)
      ..lineTo(cx + 12, cy + 6)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Cockpit
    final cockpitPaint = Paint()..color = ship.cockpitColor;
    final cockpitPath = Path()
      ..moveTo(cx, cy - 18)
      ..lineTo(cx - 5, cy - 3)
      ..lineTo(cx + 5, cy - 3)
      ..close();
    canvas.drawPath(cockpitPath, cockpitPaint);

    // Wings
    final wingPaint = Paint()..color = ship.secondaryColor;
    final leftWing = Path()
      ..moveTo(cx - 12, cy + 6)
      ..lineTo(cx - 22, cy + 14)
      ..lineTo(cx - 7, cy + 14)
      ..close();
    final rightWing = Path()
      ..moveTo(cx + 12, cy + 6)
      ..lineTo(cx + 22, cy + 14)
      ..lineTo(cx + 7, cy + 14)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);

    // Outline
    final outlinePaint = Paint()
      ..color = ship.primaryColor.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(bodyPath, outlinePaint);
  }

  @override
  bool shouldRepaint(_ShipPreviewPainter old) => old.ship.type != ship.type;
}

class _GalaxyPreviewPainter extends CustomPainter {
  final GalaxyData galaxy;
  static final Random _rng = Random(42);

  _GalaxyPreviewPainter({required this.galaxy});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(cx, cy) - 4;

    // Background circle
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: galaxy.backgroundColors.length >= 2
            ? [galaxy.backgroundColors[1], galaxy.backgroundColors[0]]
            : [galaxy.backgroundColors[0], Colors.black],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawCircle(Offset(cx, cy), r, bgPaint);

    // Nebula overlay
    final nebulaPaint = Paint()
      ..color = galaxy.nebulaColor.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset(cx - r * 0.2, cy + r * 0.1), r * 0.5, nebulaPaint);

    // Stars
    final starPaint = Paint()..color = galaxy.starColor.withOpacity(0.9);
    for (int i = 0; i < 20; i++) {
      double px = cx + (_rng.nextDouble() * 2 - 1) * r * 0.9;
      double py = cy + (_rng.nextDouble() * 2 - 1) * r * 0.9;
      double dist = sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
      if (dist < r) {
        canvas.drawCircle(
            Offset(px, py), _rng.nextDouble() * 1.5 + 0.5, starPaint);
      }
    }

    // Border
    final borderPaint = Paint()
      ..color = galaxy.starColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(cx, cy), r, borderPaint);
  }

  @override
  bool shouldRepaint(_GalaxyPreviewPainter old) =>
      old.galaxy.type != galaxy.type;
}
