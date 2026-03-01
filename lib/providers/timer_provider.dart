import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../models/leetcode_model.dart';

class TimerProvider with ChangeNotifier {
  Timer? _timer;
  int _secondsRemaining = 25 * 60;
  int _initialSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isPaused = false;
  bool _isCountUp = false;
  Task? _activeTask;
  LeetCodeQuestion? _activeLeetCodeQuestion;

  int get secondsRemaining => _secondsRemaining;
  int get initialSeconds => _initialSeconds;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  bool get isCountUp => _isCountUp;
  Task? get activeTask => _activeTask;
  LeetCodeQuestion? get activeLeetCodeQuestion => _activeLeetCodeQuestion;
  
  double get progress => _isCountUp ? 1.0 : (_initialSeconds == 0 ? 0 : _secondsRemaining / _initialSeconds);

  String get timerString {
    final minutes = (_secondsRemaining / 60).floor().toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void startTimer(Task task, {int minutes = 25, bool countUp = false}) {
    stopTimer();
    _activeTask = task;
    _activeLeetCodeQuestion = null;
    _isCountUp = countUp;
    _initialSeconds = minutes * 60;
    _secondsRemaining = _isCountUp ? 0 : _initialSeconds;
    _isRunning = true;
    _isPaused = false;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) return;

      if (_isCountUp) {
        _secondsRemaining++;
        notifyListeners();
      } else {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
          notifyListeners();
        } else {
          stopTimer();
        }
      }
    });
  }

  void startLeetCodeTimer(LeetCodeQuestion question, {int minutes = 25, bool countUp = false}) {
    stopTimer();
    _activeLeetCodeQuestion = question;
    _activeTask = null;
    _isCountUp = countUp;
    _initialSeconds = minutes * 60;
    _secondsRemaining = _isCountUp ? 0 : _initialSeconds;
    _isRunning = true;
    _isPaused = false;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) return;

      if (_isCountUp) {
        _secondsRemaining++;
        notifyListeners();
      } else {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
          notifyListeners();
        } else {
          stopTimer();
        }
      }
    });
  }

  void pauseTimer() {
    _isPaused = true;
    notifyListeners();
  }

  void resumeTimer() {
    _isPaused = false;
    notifyListeners();
  }

  void stopTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = false;
    notifyListeners();
  }

  void setDuration(int minutes) {
    if (_isRunning) return;
    _initialSeconds = minutes * 60;
    _secondsRemaining = _initialSeconds;
    notifyListeners();
  }

  void toggleMode() {
    if (_isRunning) return;
    _isCountUp = !_isCountUp;
    _secondsRemaining = _isCountUp ? 0 : _initialSeconds;
    notifyListeners();
  }

  void resetTimer() {
    stopTimer();
    _secondsRemaining = _initialSeconds;
    _activeTask = null;
    _activeLeetCodeQuestion = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
