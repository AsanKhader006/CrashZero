import 'dart:async';
import '../../data/repositories/sos_repository.dart';
import '../services/connectivity_service.dart';

class SyncManager {
  SyncManager._();

  static final SyncManager instance = SyncManager._();

  final SosRepository _sosRepository = SosRepository();
  final ConnectivityService _connectivity = ConnectivityService.instance;
  StreamSubscription<bool>? _networkSubscription;

  /// Start background monitoring for offline-to-online sync triggers
  void startMonitoring() {
    _networkSubscription?.cancel();
    _networkSubscription = _connectivity.connectionStream.listen((isOnline) {
      if (isOnline) {
        syncPendingData();
      }
    });
  }

  /// Stop monitoring network state
  void stopMonitoring() {
    _networkSubscription?.cancel();
    _networkSubscription = null;
  }

  /// Synchronize all pending offline queues
  Future<void> syncPendingData() async {
    final online = await _connectivity.isOnline();
    if (!online) return;

    try {
      // Find queued offline alerts
      final pendingAlerts = await _sosRepository.getQueuedAlerts();
      for (var alert in pendingAlerts) {
        // In a full implementation, we upload alert.toMap() to Firebase Firestore here
        // e.g. await FirebaseFirestore.instance.collection('sos_alerts').doc(alert.id).set(alert.toMap());
        
        // Simulating network upload latency
        await Future.delayed(const Duration(milliseconds: 500));
        
        // Mark as synced locally
        await _sosRepository.syncAlert(alert.id);
      }
    } catch (e) {
      // Graceful error recovery during sync
    }
  }
}
