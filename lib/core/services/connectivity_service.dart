import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService._() {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      // If any of the connection types are not 'none', then we have some form of connectivity
      final hasConnection = results.isNotEmpty && !results.contains(ConnectivityResult.none);
      _connectionController.add(hasConnection);
    });
  }

  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  final _connectionController = StreamController<bool>.broadcast();

  /// Stream of connection status (true = connected, false = disconnected)
  Stream<bool> get connectionStream => _connectionController.stream;

  /// Check if the device is currently online
  Future<bool> isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.isNotEmpty && !results.contains(ConnectivityResult.none);
  }
}
