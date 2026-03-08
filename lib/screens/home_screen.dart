import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:star_war_game/models/game_state.dart';
import 'package:star_war_game/models/ship_type.dart';
import 'package:star_war_game/models/galaxy_type.dart';
import 'package:star_war_game/screens/game_screen.dart';
import 'package:star_war_game/screens/leaderboard_screen.dart';
import 'package:star_war_game/screens/settings_screen.dart';
import 'package:star_war_game/screens/shop_screen.dart';
import 'package:star_war_game/widgets/animated_star_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _titleController;
  late AnimationController _pulseController;
  late Animation<double> _titleAnim;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _titleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _titleAnim = CurvedAnimation(parent: _titleController, curve: Curves.easeOutBack);
    _pulseAnim = CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut);

    _titleController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pulseController.dispose();
    super.dispose();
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
                const SizedBox(height: 40),
                // Title
                ScaleTransition(
                  scale: _titleAnim,
                  child: Column(
                    children: [
                      Text(
                        'STAR WAR',
                        style: TextStyle(
                          color: Colors.yellowAccent,
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 8,
                          shadows: [
                            Shadow(
                              color: Colors.yellow.withOpacity(0.8),
                              blurRadius: 20,
                            ),
                            Shadow(
                              color: Colors.orange.withOpacity(0.5),
                              blurRadius: 40,
                            ),
                          ],
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (context, child) {
                          return Text(
                            'GALAXY',
                            style: TextStyle(
                              color: Color.lerp(
                                Colors.blueAccent,
                                Colors.cyanAccent,
                                _pulseAnim.value,
                              ),
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 12,
                              shadows: [
                                Shadow(
                                  color: Colors.blue.withOpacity(0.8),
                                  blurRadius: 15,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Spaceship animation
                AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, sin(_pulseAnim.value * pi) * 8),
                      child: CustomPaint(
                        size: const Size(120, 160),
                        painter: _SpaceshipPainter(frame: (_pulseAnim.value * 60).toInt()),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Stats
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.blue.withOpacity(0.05),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatWidget(
                        icon: Icons.star,
                        label: 'HIGH SCORE',
                        value: '${gameState.highScore}',
                        color: Colors.yellowAccent,
                      ),
                      Container(width: 1, height: 40, color: Colors.blueAccent.withOpacity(0.4)),
                      _StatWidget(
                        icon: Icons.monetization_on,
                        label: 'COINS',
                        value: '${gameState.totalCoins}',
                        color: const Color(0xFFFFD700),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Active ship & galaxy info
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.cyan.withOpacity(0.03),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.rocket, color: Colors.cyanAccent, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            getShipData(gameState.selectedShip).name,
                            style: const TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 20, color: Colors.cyanAccent.withOpacity(0.2)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.public, color: Colors.cyanAccent, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            getGalaxyData(gameState.selectedGalaxy).name,
                            style: const TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Buttons
                _MenuButton(
                  label: 'PLAY',
                  icon: Icons.play_arrow_rounded,
                  color: Colors.greenAccent,
                  onTap: () {
                    gameState.startGame();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const GameScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _MenuButton(
                  label: 'LEADERBOARD',
                  icon: Icons.leaderboard,
                  color: Colors.yellowAccent,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _MenuButton(
                  label: 'SHOP',
                  icon: Icons.storefront,
                  color: const Color(0xFFFFD700),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ShopScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _MenuButton(
                  label: 'SETTINGS',
                  icon: Icons.settings,
                  color: Colors.blueAccent,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),

                const Spacer(),
                Text(
                  'v1.0.0  •  © 2024 Star War Galaxy',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatWidget extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatWidget({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _MenuButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 - _controller.value * 0.05,
            child: Container(
              width: 220,
              height: 52,
              decoration: BoxDecoration(
                border: Border.all(color: widget.color.withOpacity(0.8), width: 1.5),
                borderRadius: BorderRadius.circular(8),
                color: widget.color.withOpacity(0.08 + _controller.value * 0.12),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, color: widget.color, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.color,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SpaceshipPainter extends CustomPainter {
  final int frame;
  _SpaceshipPainter({required this.frame});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Engine glow
    final glowPaint = Paint()
      ..color = Colors.blue.withOpacity(0.4 + 0.3 * sin(frame * 0.2))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 35), width: 28, height: 18),
      glowPaint,
    );

    // Exhaust
    final exhaustPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.blue, Colors.transparent],
      ).createShader(Rect.fromCenter(center: Offset(cx, cy + 48), width: 20, height: 32));
    final exhaustPath = Path()
      ..moveTo(cx - 10, cy + 28)
      ..lineTo(cx + 10, cy + 28)
      ..lineTo(cx + 5, cy + 52 + sin(frame * 0.3) * 6)
      ..lineTo(cx - 5, cy + 52 + sin(frame * 0.3) * 6)
      ..close();
    canvas.drawPath(exhaustPath, exhaustPaint);

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFF4488FF)
      ..style = PaintingStyle.fill;
    final bodyPath = Path()
      ..moveTo(cx, cy - 45)
      ..lineTo(cx - 22, cy + 12)
      ..lineTo(cx - 12, cy + 28)
      ..lineTo(cx + 12, cy + 28)
      ..lineTo(cx + 22, cy + 12)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Cockpit
    final cockpitPaint = Paint()..color = const Color(0xFFAADDFF);
    final cockpitPath = Path()
      ..moveTo(cx, cy - 38)
      ..lineTo(cx - 9, cy - 8)
      ..lineTo(cx + 9, cy - 8)
      ..close();
    canvas.drawPath(cockpitPath, cockpitPaint);

    // Wings
    final wingPaint = Paint()..color = const Color(0xFF2255CC);
    final leftWing = Path()
      ..moveTo(cx - 22, cy + 12)
      ..lineTo(cx - 38, cy + 28)
      ..lineTo(cx - 12, cy + 28)
      ..close();
    final rightWing = Path()
      ..moveTo(cx + 22, cy + 12)
      ..lineTo(cx + 38, cy + 28)
      ..lineTo(cx + 12, cy + 28)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);
  }

  @override
  bool shouldRepaint(_SpaceshipPainter oldDelegate) => oldDelegate.frame != frame;
}
