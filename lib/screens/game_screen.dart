import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:star_war_game/game/game_engine.dart';
import 'package:star_war_game/game/game_painter.dart';
import 'package:star_war_game/models/game_state.dart';
import 'package:star_war_game/models/ship_type.dart';
import 'package:star_war_game/models/galaxy_type.dart';
import 'package:star_war_game/screens/game_over_screen.dart';
import 'package:star_war_game/widgets/hud_overlay.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  GameEngine? _engine;
  Timer? _gameLoop;
  int _frame = 0;
  bool _initialized = false;
  Offset? _dragStart;
  Offset? _playerStart;

  // Score popup
  List<_ScorePopup> _scorePopups = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initGame());
  }

  void _initGame() {
    final size = MediaQuery.of(context).size;
    final gameState = context.read<GameState>();

    final shipData = getShipData(gameState.selectedShip);
    final galaxyData = getGalaxyData(gameState.selectedGalaxy);

    _engine = GameEngine(
      screenWidth: size.width,
      screenHeight: size.height,
      shipData: shipData,
      galaxyData: galaxyData,
    );

    _engine!.lives = gameState.lives;

    _engine!.onScorePoints = (pts) {
      setState(() {
        _scorePopups.add(_ScorePopup(
          value: pts,
          position: _engine!.player.position + const Offset(0, -30),
        ));
      });
      gameState.addScore(pts);
    };

    // onCoinCollect now passes the earned amount (with multiplier applied)
    _engine!.onCoinCollect = (int earned) {
      gameState.addCoins(earned);
    };

    _engine!.onLifeLost = () {
      gameState.loseLife();
    };

    _engine!.onGameOver = () {
      _gameLoop?.cancel();
      gameState.setGameOver();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const GameOverScreen()),
        );
      }
    };

    setState(() => _initialized = true);

    _gameLoop = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (mounted && context.read<GameState>().status == GameStatus.playing) {
        _engine!.autoShoot();
        _engine!.update();
        _frame++;
        // Clean up old score popups
        setState(() {
          _scorePopups.removeWhere((p) => p.age > 60);
          for (final p in _scorePopups) {
            p.age++;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();

    if (!_initialized || _engine == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.blueAccent),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onPanStart: (details) {
          _dragStart = details.localPosition;
          _playerStart = _engine!.player.position;
        },
        onPanUpdate: (details) {
          if (_dragStart != null && _playerStart != null) {
            final delta = details.localPosition - _dragStart!;
            _engine!.setPlayerPosition(_playerStart! + delta);
          }
        },
        onPanEnd: (_) {
          _dragStart = null;
          _playerStart = null;
        },
        child: Stack(
          children: [
            // Game canvas
            CustomPaint(
              painter: GamePainter(engine: _engine!, frame: _frame),
              child: const SizedBox.expand(),
            ),

            // HUD
            HudOverlay(engine: _engine!, gameState: gameState),

            // Score popups
            ..._scorePopups.map((popup) {
              double opacity = (1.0 - popup.age / 60.0).clamp(0.0, 1.0);
              double yOffset = -popup.age * 0.8;
              return Positioned(
                left: popup.position.dx - 20,
                top: popup.position.dy + yOffset,
                child: Opacity(
                  opacity: opacity,
                  child: Text(
                    '+${popup.value}',
                    style: const TextStyle(
                      color: Colors.yellowAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: Colors.orange, blurRadius: 8),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // Pause button
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              right: 12,
              child: GestureDetector(
                onTap: () {
                  if (gameState.status == GameStatus.playing) {
                    gameState.pauseGame();
                  } else if (gameState.status == GameStatus.paused) {
                    gameState.resumeGame();
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.black38,
                  ),
                  child: Icon(
                    gameState.status == GameStatus.paused
                        ? Icons.play_arrow
                        : Icons.pause,
                    color: Colors.white70,
                    size: 22,
                  ),
                ),
              ),
            ),

            // Pause overlay
            if (gameState.status == GameStatus.paused)
              _PauseOverlay(
                onResume: () => gameState.resumeGame(),
                onMenu: () {
                  gameState.returnToMenu();
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ScorePopup {
  final int value;
  final Offset position;
  int age;

  _ScorePopup({required this.value, required this.position}) : age = 0;
}

class _PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onMenu;

  const _PauseOverlay({required this.onResume, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'PAUSED',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
                shadows: [Shadow(color: Colors.blue, blurRadius: 20)],
              ),
            ),
            const SizedBox(height: 40),
            _OverlayButton(
              label: 'RESUME',
              color: Colors.greenAccent,
              onTap: onResume,
            ),
            const SizedBox(height: 16),
            _OverlayButton(
              label: 'MAIN MENU',
              color: Colors.redAccent,
              onTap: onMenu,
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OverlayButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.8)),
          borderRadius: BorderRadius.circular(8),
          color: color.withOpacity(0.1),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
        ),
      ),
    );
  }
}
