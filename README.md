# Star War Galaxy - Flutter Game

A complete Star Wars-themed space shooter game built with Flutter, featuring coins to collect, power-ups, multiple enemy types, boss battles, and more!

## Features

### Core Gameplay
- **Smooth touch controls** — Drag anywhere on screen to move your spaceship
- **Auto-shooting** — Your ship fires automatically at enemies
- **Progressive difficulty** — Game speeds up as your level increases
- **60 FPS** custom canvas rendering with `CustomPainter`

### Coin System
- **3 coin types**: Small (1), Medium (3), Large (5)
- Coins drop from destroyed enemies (bosses drop the most!)
- Random coins also spawn across the level
- Total coins saved persistently across sessions

### Enemy Types
| Enemy   | Speed  | Health | Points | Special |
|---------|--------|--------|--------|---------|
| Basic   | Medium | 1      | 10     | Standard shooter |
| Fast    | High   | 1      | 20     | Quick, hard to hit |
| Tank    | Slow   | 3      | 30     | Heavily armored |
| Boss    | Low    | 15     | 200    | Triple cannon, huge reward |

### Power-Ups
- **Shield** (Cyan) — Absorbs one hit
- **Rapid Fire** (Orange) — Triples fire rate for 5 seconds
- **Multi-Shot** (Purple) — Fires triple bullets for 5 seconds
- **Extra Life** (Red) — Gain an additional life

### Score & Persistence
- High score saved locally
- Total coins accumulate across games
- Score history leaderboard (top 10)
- Level system — new level every 500 points

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   ├── game_state.dart          # Global game state (Provider)
│   ├── player.dart              # Player model
│   ├── enemy.dart               # Enemy types & logic
│   ├── bullet.dart              # Bullet types
│   ├── coin.dart                # Coin types & animations
│   ├── star.dart                # Background star particles
│   ├── explosion.dart           # Explosion effects
│   └── powerup.dart             # Power-up types
├── game/
│   ├── game_engine.dart         # Core game logic, physics, collisions
│   └── game_painter.dart        # All rendering (CustomPainter)
├── screens/
│   ├── home_screen.dart         # Main menu
│   ├── game_screen.dart         # Active gameplay
│   ├── game_over_screen.dart    # Results & replay
│   ├── leaderboard_screen.dart  # Score history
│   └── settings_screen.dart    # Settings & how to play
└── widgets/
    ├── hud_overlay.dart         # In-game HUD (lives, score, coins, power-ups)
    └── animated_star_field.dart # Animated background stars
```

## Getting Started

### Prerequisites
- Flutter SDK >= 3.0.0
- Android Studio / VS Code
- Android device or emulator

### Installation

```bash
git clone https://github.com/hichamDao/star-war-game.git
cd star-war-game
flutter pub get
flutter run
```

### Build APK

```bash
flutter build apk --release
```

## Dependencies

- `flame: ^1.17.0` — Game engine utilities
- `provider: ^6.1.1` — State management
- `shared_preferences: ^2.2.2` — Persistent storage
- `google_fonts: ^6.1.0` — Typography
- `audioplayers: ^5.2.1` — Sound effects

## Technical Highlights

- **Pure Flutter rendering** using `CustomPainter` — no external game assets required
- All spaceships, enemies, explosions, coins, and effects are drawn programmatically
- Glow effects using `MaskFilter.blur`
- Parallax star field with twinkling animation
- Smooth 60fps game loop with `Timer.periodic`
- State management with `Provider` + `ChangeNotifier`

---

Built with Flutter
