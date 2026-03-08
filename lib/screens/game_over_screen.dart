import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:star_war_game/models/game_state.dart';
import 'package:star_war_game/screens/game_screen.dart';
import 'package:star_war_game/widgets/animated_star_field.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _pulseController;
  late Animation<double> _entryAnim;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _entryAnim = CurvedAnimation(parent: _entryController, curve: Curves.easeOutBack);
    _pulseAnim = CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut);

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final isNewHighScore = gameState.score >= gameState.highScore && gameState.score > 0;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const AnimatedStarField(),
          SafeArea(
            child: Center(
              child: ScaleTransition(
                scale: _entryAnim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Game Over text
                    AnimatedBuilder(
                      animation: _pulseAnim,
                      builder: (context, child) {
                        return Text(
                          'GAME OVER',
                          style: TextStyle(
                            color: Color.lerp(Colors.red, Colors.redAccent, _pulseAnim.value),
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 6,
                            shadows: [
                              Shadow(
                                color: Colors.red.withOpacity(0.8),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    if (isNewHighScore) ...[
                      const SizedBox(height: 8),
                      Text(
                        '★ NEW HIGH SCORE! ★',
                        style: TextStyle(
                          color: Colors.yellowAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          shadows: [
                            Shadow(color: Colors.orange, blurRadius: 12),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 40),

                    // Score card
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.blueAccent.withOpacity(0.4)),
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.blue.withOpacity(0.05),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _ScoreRow(
                            label: 'SCORE',
                            value: '${gameState.score}',
                            color: Colors.white,
                            isLarge: true,
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: Colors.white12),
                          const SizedBox(height: 12),
                          _ScoreRow(
                            label: 'COINS COLLECTED',
                            value: '${gameState.coins}',
                            color: const Color(0xFFFFD700),
                            icon: Icons.monetization_on,
                          ),
                          const SizedBox(height: 8),
                          _ScoreRow(
                            label: 'TOTAL COINS',
                            value: '${gameState.totalCoins}',
                            color: const Color(0xFFFFAA00),
                            icon: Icons.account_balance_wallet,
                          ),
                          const SizedBox(height: 8),
                          _ScoreRow(
                            label: 'HIGH SCORE',
                            value: '${gameState.highScore}',
                            color: Colors.yellowAccent,
                            icon: Icons.emoji_events,
                          ),
                          const SizedBox(height: 8),
                          _ScoreRow(
                            label: 'LEVEL REACHED',
                            value: '${gameState.level}',
                            color: Colors.greenAccent,
                            icon: Icons.trending_up,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Buttons
                    _ActionButton(
                      label: 'PLAY AGAIN',
                      icon: Icons.replay,
                      color: Colors.greenAccent,
                      onTap: () {
                        gameState.startGame();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const GameScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _ActionButton(
                      label: 'MAIN MENU',
                      icon: Icons.home,
                      color: Colors.blueAccent,
                      onTap: () {
                        gameState.returnToMenu();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isLarge;
  final IconData? icon;

  const _ScoreRow({
    required this.label,
    required this.value,
    required this.color,
    this.isLarge = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: color, size: isLarge ? 24 : 18),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: Colors.white60,
                fontSize: isLarge ? 16 : 13,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: isLarge ? 32 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        height: 52,
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.8), width: 1.5),
          borderRadius: BorderRadius.circular(8),
          color: color.withOpacity(0.08),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
