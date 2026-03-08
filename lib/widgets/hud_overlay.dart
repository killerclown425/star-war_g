import 'package:flutter/material.dart';
import 'package:star_war_game/game/game_engine.dart';
import 'package:star_war_game/models/game_state.dart';

class HudOverlay extends StatelessWidget {
  final GameEngine engine;
  final GameState gameState;

  const HudOverlay({super.key, required this.engine, required this.gameState});

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final galaxyMultiplier = engine.galaxyData.coinMultiplier;
    final shipName = engine.shipData.name;

    return Stack(
      children: [
        // Top HUD bar
        Positioned(
          top: topPad + 4,
          left: 0,
          right: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                // Lives
                ...List.generate(
                  5,
                  (i) => Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: Icon(
                      Icons.favorite,
                      color: i < engine.lives ? Colors.redAccent : Colors.white12,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Score
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${engine.score}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: Colors.blueAccent, blurRadius: 6)],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Coin counter (with galaxy multiplier badge)
        Positioned(
          top: topPad + 4,
          right: 56,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 18),
              const SizedBox(width: 4),
              Text(
                '${engine.coinsCollected}',
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.orange, blurRadius: 6)],
                ),
              ),
              if (galaxyMultiplier > 1.0) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    border: Border.all(color: Colors.orange.withOpacity(0.7)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'x${galaxyMultiplier.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Level + ship name
        Positioned(
          top: topPad + 28,
          left: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'LVL ${engine.level}',
                style: TextStyle(
                  color: Colors.greenAccent.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                shipName,
                style: TextStyle(
                  color: engine.shipData.primaryColor.withOpacity(0.85),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),

        // Galaxy name (top center)
        Positioned(
          top: topPad + 4,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              engine.galaxyData.name,
              style: TextStyle(
                color: engine.galaxyData.starColor.withOpacity(0.5),
                fontSize: 10,
                letterSpacing: 2,
              ),
            ),
          ),
        ),

        // Active power-ups
        Positioned(
          bottom: 16,
          left: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (engine.hasShield)
                _PowerUpIndicator(
                  label: 'SHIELD',
                  color: Colors.cyan,
                  progress: engine.shieldTimer / 300.0,
                ),
              if (engine.isRapidFire)
                _PowerUpIndicator(
                  label: 'RAPID FIRE',
                  color: Colors.orange,
                  progress: engine.rapidFireTimer / 300.0,
                ),
              if (engine.isMultiShot)
                _PowerUpIndicator(
                  label: 'MULTI-SHOT',
                  color: Colors.purple,
                  progress: engine.multiShotTimer / 300.0,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PowerUpIndicator extends StatelessWidget {
  final String label;
  final Color color;
  final double progress;

  const _PowerUpIndicator({
    required this.label,
    required this.color,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              border: Border.all(color: color.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 50,
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
