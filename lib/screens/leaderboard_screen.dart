import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_war_game/models/game_state.dart';
import 'package:star_war_game/widgets/animated_star_field.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> _scores = [];

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  Future<void> _loadScores() async {
    final prefs = await SharedPreferences.getInstance();
    final rawScores = prefs.getStringList('scoreHistory') ?? [];
    setState(() {
      _scores = rawScores.map((s) {
        final parts = s.split(':');
        return {'score': int.tryParse(parts[0]) ?? 0, 'level': int.tryParse(parts.length > 1 ? parts[1] : '1') ?? 1};
      }).toList();
      _scores.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
      if (_scores.length > 10) _scores = _scores.sublist(0, 10);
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
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.arrow_back_ios, color: Colors.white70),
                      ),
                      const Spacer(),
                      const Text(
                        'LEADERBOARD',
                        style: TextStyle(
                          color: Colors.yellowAccent,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                          shadows: [Shadow(color: Colors.orange, blurRadius: 10)],
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 24),
                    ],
                  ),
                ),

                // High score banner
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.yellow.withOpacity(0.1),
                        Colors.orange.withOpacity(0.1),
                      ],
                    ),
                    border: Border.all(color: Colors.yellowAccent.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.emoji_events, color: Colors.yellowAccent, size: 28),
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          const Text(
                            'BEST SCORE',
                            style: TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: 2),
                          ),
                          Text(
                            '${gameState.highScore}',
                            style: const TextStyle(
                              color: Colors.yellowAccent,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Column(
                        children: [
                          const Text(
                            'TOTAL COINS',
                            style: TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: 2),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 20),
                              const SizedBox(width: 4),
                              Text(
                                '${gameState.totalCoins}',
                                style: const TextStyle(
                                  color: Color(0xFFFFD700),
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Score list
                Expanded(
                  child: _scores.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.sports_esports, color: Colors.white24, size: 60),
                              const SizedBox(height: 16),
                              const Text(
                                'No scores yet!\nPlay your first game.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white38, fontSize: 16),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _scores.length,
                          itemBuilder: (context, index) {
                            final entry = _scores[index];
                            return _ScoreEntry(
                              rank: index + 1,
                              score: entry['score'] as int,
                              level: entry['level'] as int,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreEntry extends StatelessWidget {
  final int rank;
  final int score;
  final int level;

  const _ScoreEntry({required this.rank, required this.score, required this.level});

  Color get _rankColor {
    switch (rank) {
      case 1: return Colors.yellowAccent;
      case 2: return Colors.grey.shade300;
      case 3: return const Color(0xFFCD7F32);
      default: return Colors.white54;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: _rankColor.withOpacity(rank <= 3 ? 0.5 : 0.15)),
        borderRadius: BorderRadius.circular(10),
        color: _rankColor.withOpacity(rank <= 3 ? 0.08 : 0.03),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              rank <= 3 ? ['🥇', '🥈', '🥉'][rank - 1] : '#$rank',
              style: TextStyle(
                color: _rankColor,
                fontSize: rank <= 3 ? 22 : 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$score pts',
                  style: TextStyle(
                    color: _rankColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Level $level',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(Icons.star, color: _rankColor.withOpacity(0.6), size: 18),
        ],
      ),
    );
  }
}
