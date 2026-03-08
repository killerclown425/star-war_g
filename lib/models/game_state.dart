import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  int get score => _score;
  int get coins => _coins;
  int get totalCoins => _totalCoins;
  int get lives => _lives;
  int get level => _level;
  int get highScore => _highScore;
  GameStatus get status => _status;
  bool get soundEnabled => _soundEnabled;

  GameState() {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('highScore') ?? 0;
    _totalCoins = prefs.getInt('totalCoins') ?? 0;
    _soundEnabled = prefs.getBool('soundEnabled') ?? true;
    notifyListeners();
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highScore', _highScore);
    await prefs.setInt('totalCoins', _totalCoins);
    await prefs.setBool('soundEnabled', _soundEnabled);
  }

  void startGame() {
    _score = 0;
    _coins = 0;
    _lives = 3;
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

  void addCoin() {
    _coins++;
    _totalCoins++;
    _savePrefs();
    notifyListeners();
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
    _totalCoins += _coins;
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
}
