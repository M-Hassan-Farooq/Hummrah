import 'package:flutter/foundation.dart';

/// Mock connectivity & error-simulation state for testing resilience UX.
class ConnectivityService extends ChangeNotifier {
  bool _isOffline = false;
  bool _simulateError = false;

  bool get isOffline => _isOffline;
  bool get simulateError => _simulateError;

  void setOffline(bool value) {
    if (_isOffline == value) return;
    _isOffline = value;
    notifyListeners();
  }

  void setSimulateError(bool value) {
    if (_simulateError == value) return;
    _simulateError = value;
    notifyListeners();
  }

  void clearSimulatedError() {
    if (!_simulateError) return;
    _simulateError = false;
    notifyListeners();
  }
}
