import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:star_war_game/models/game_state.dart';
import 'package:star_war_game/widgets/animated_star_field.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.arrow_back_ios, color: Colors.white70),
                      ),
                      const Spacer(),
                      const Text(
                        'SETTINGS',
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                          shadows: [Shadow(color: Colors.blue, blurRadius: 10)],
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 24),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Settings options
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.blue.withOpacity(0.04),
                  ),
                  child: Column(
                    children: [
                      _SettingsTile(
                        icon: gameState.soundEnabled ? Icons.volume_up : Icons.volume_off,
                        label: 'Sound',
                        subtitle: gameState.soundEnabled ? 'On' : 'Off',
                        trailing: Switch(
                          value: gameState.soundEnabled,
                          onChanged: (_) => gameState.toggleSound(),
                          activeColor: Colors.blueAccent,
                        ),
                      ),
                      const Divider(color: Colors.white10),
                      _SettingsTile(
                        icon: Icons.info_outline,
                        label: 'Version',
                        subtitle: '1.0.0',
                        trailing: null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // How to play
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.cyan.withOpacity(0.04),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'HOW TO PLAY',
                        style: TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                      SizedBox(height: 16),
                      _HelpRow(icon: Icons.swipe, text: 'Drag to move your spaceship'),
                      SizedBox(height: 10),
                      _HelpRow(icon: Icons.auto_fix_high, text: 'Shoots automatically'),
                      SizedBox(height: 10),
                      _HelpRow(icon: Icons.monetization_on, text: 'Collect coins for rewards'),
                      SizedBox(height: 10),
                      _HelpRow(icon: Icons.power, text: 'Grab power-ups (Shield, Rapid Fire, Multi-Shot, Extra Life)'),
                      SizedBox(height: 10),
                      _HelpRow(icon: Icons.warning_amber, text: 'Avoid or destroy enemy ships'),
                      SizedBox(height: 10),
                      _HelpRow(icon: Icons.sports_esports, text: 'Bosses appear every 500+ score points'),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Power-ups legend
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.purple.withOpacity(0.04),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'POWER-UPS',
                        style: TextStyle(
                          color: Colors.purpleAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _PowerUpLegend(color: Colors.cyan, symbol: 'S', label: 'Shield — protects from one hit'),
                      const SizedBox(height: 8),
                      _PowerUpLegend(color: Colors.orange, symbol: 'R', label: 'Rapid Fire — triples fire rate'),
                      const SizedBox(height: 8),
                      _PowerUpLegend(color: Colors.purple, symbol: 'M', label: 'Multi-Shot — fires triple bullets'),
                      const SizedBox(height: 8),
                      _PowerUpLegend(color: Colors.red, symbol: '♥', label: 'Extra Life — gains one life'),
                    ],
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
                Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _HelpRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HelpRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.cyanAccent.withOpacity(0.8), size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _PowerUpLegend extends StatelessWidget {
  final Color color;
  final String symbol;
  final String label;

  const _PowerUpLegend({required this.color, required this.symbol, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            border: Border.all(color: color.withOpacity(0.8)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              symbol,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
