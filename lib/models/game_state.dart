import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_war_game/models/ship_type.dart';
import 'package:star_war_game/models/galaxy_type.dart';

enum GameStatus { menu, playing, paused, gameOver }

class GameState extends ChangeNotifier {
  int _score = 0;
  int _coins = 0;
  int _totalCoins = 0;
  int _lives = 3;
  int _level = 1;
  int _highScore = 0;
  GameStatus _status = GameStatus.menu;
  bool _soundEnabled = true;

  // Shop: owned ships & galaxies
  List<ShipType> _ownedShips = [ShipType.basic];
  ShipType _selectedShip = ShipType.basic;
  List<GalaxyType> _unlockedGalaxies = [GalaxyType.galaxy1];
  GalaxyType _selectedGalaxy = GalaxyType.galaxy1;

  int get score => _score;
  int get coins => _coins;
  int get totalCoins => _totalCoins;
  int get lives => _lives;
  int get level => _level;
  int get highScore => _highScore;
  GameStatus get status => _status;
  bool get soundEnabled => _soundEnabled;
  List<ShipType> get ownedShips => List.unmodifiable(_ownedShips);
  ShipType get selectedShip => _selectedShip;
  List<GalaxyType> get unlockedGalaxies => List.unmodifiable(_unlockedGalaxies);
  GalaxyType get selectedGalaxy => _selectedGalaxy;

  GameState() {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('highScore') ?? 0;
    _totalCoins = prefs.getInt('totalCoins') ?? 0;
    _soundEnabled = prefs.getBool('soundEnabled') ?? true;

    // Load owned ships
    final ownedShipNames = prefs.getStringList('ownedShips') ?? ['basic'];
    _ownedShips = ownedShipNames
        .map((name) => ShipType.values.firstWhere(
              (s) => s.name == name,
              orElse: () => ShipType.basic,
            ))
        .toList();
    if (!_ownedShips.contains(ShipType.basic)) {
      _ownedShips.insert(0, ShipType.basic);
    }

    // Load selected ship
    final selectedShipName = prefs.getString('selectedShip') ?? 'basic';
    _selectedShip = ShipType.values.firstWhere(
      (s) => s.name == selectedShipName,
      orElse: () => ShipType.basic,
    );
    if (!_ownedShips.contains(_selectedShip)) {
      _selectedShip = ShipType.basic;
    }

    // Load unlocked galaxies
    final unlockedGalaxyNames =
        prefs.getStringList('unlockedGalaxies') ?? ['galaxy1'];
    _unlockedGalaxies = unlockedGalaxyNames
        .map((name) => GalaxyType.values.firstWhere(
              (g) => g.name == name,
              orElse: () => GalaxyType.galaxy1,
            ))
        .toList();
    if (!_unlockedGalaxies.contains(GalaxyType.galaxy1)) {
      _unlockedGalaxies.insert(0, GalaxyType.galaxy1);
    }

    // Load selected galaxy
    final selectedGalaxyName = prefs.getString('selectedGalaxy') ?? 'galaxy1';
    _selectedGalaxy = GalaxyType.values.firstWhere(
      (g) => g.name == selectedGalaxyName,
      orElse: () => GalaxyType.galaxy1,
    );
    if (!_unlockedGalaxies.contains(_selectedGalaxy)) {
      _selectedGalaxy = GalaxyType.galaxy1;
    }

    notifyListeners();
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highScore', _highScore);
    await prefs.setInt('totalCoins', _totalCoins);
    await prefs.setBool('soundEnabled', _soundEnabled);
    await prefs.setStringList(
        'ownedShips', _ownedShips.map((s) => s.name).toList());
    await prefs.setString('selectedShip', _selectedShip.name);
    await prefs.setStringList(
        'unlockedGalaxies', _unlockedGalaxies.map((g) => g.name).toList());
    await prefs.setString('selectedGalaxy', _selectedGalaxy.name);
  }

  void startGame() {
    final shipData = getShipData(_selectedShip);
    _score = 0;
    _coins = 0;
    _lives = shipData.lives;
    _level = 1;
    _status = GameStatus.playing;
    notifyListeners();
  }

  void addScore(int points) {
    _score += points;
    if (_score > _highScore) {
      _highScore = _score;
      _savePrefs();
    }
    // Level up every 500 points
    _level = (_score ~/ 500) + 1;
    notifyListeners();
  }

  void addCoins(int value) {
    _coins += value;
    _totalCoins += value;
    _savePrefs();
    notifyListeners();
  }

  // Legacy single-coin add (kept for compatibility)
  void addCoin() {
    addCoins(1);
  }

  void loseLife() {
    _lives--;
    if (_lives <= 0) {
      _status = GameStatus.gameOver;
    }
    notifyListeners();
  }

  void pauseGame() {
    if (_status == GameStatus.playing) {
      _status = GameStatus.paused;
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_status == GameStatus.paused) {
      _status = GameStatus.playing;
      notifyListeners();
    }
  }

  void setGameOver() {
    _status = GameStatus.gameOver;
    if (_score > _highScore) {
      _highScore = _score;
    }
    _savePrefs();
    notifyListeners();
  }

  void returnToMenu() {
    _status = GameStatus.menu;
    notifyListeners();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    _savePrefs();
    notifyListeners();
  }

  // ─── Shop: Ships ───────────────────────────────────────────────────────────

  bool ownsShip(ShipType type) => _ownedShips.contains(type);

  /// Returns true if purchase was successful.
  bool buyShip(ShipType type) {
    if (ownsShip(type)) return false;
    final data = getShipData(type);
    if (_totalCoins < data.cost) return false;
    _totalCoins -= data.cost;
    _ownedShips.add(type);
    _selectedShip = type;
    _savePrefs();
    notifyListeners();
    return true;
  }

  void selectShip(ShipType type) {
    if (!ownsShip(type)) return;
    _selectedShip = type;
    _savePrefs();
    notifyListeners();
  }

  // ─── Shop: Galaxies ────────────────────────────────────────────────────────

  bool hasGalaxy(GalaxyType type) => _unlockedGalaxies.contains(type);

  /// Returns true if purchase was successful.
  bool buyGalaxy(GalaxyType type) {
    if (hasGalaxy(type)) return false;
    final data = getGalaxyData(type);
    if (_totalCoins < data.cost) return false;
    _totalCoins -= data.cost;
    _unlockedGalaxies.add(type);
    _selectedGalaxy = type;
    _savePrefs();
    notifyListeners();
    return true;
  }

  void selectGalaxy(GalaxyType type) {
    if (!hasGalaxy(type)) return;
    _selectedGalaxy = type;
    _savePrefs();
    notifyListeners();
  }
}
