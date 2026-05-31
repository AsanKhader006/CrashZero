import '../../features/sos/models/sos_alert.dart';
import '../datasources/local_datasource.dart';
import '../../core/services/sms_service.dart';
import '../../features/profile/models/medical_info.dart';
import 'user_repository.dart';

class SosRepository {
  final LocalDatasource _localDatasource = LocalDatasource();
  final SmsService _smsService = SmsService.instance;
  final UserRepository _userRepository = UserRepository();

  /// Trigger emergency SOS, queuing offline and sending emergency SMS broadcasts.
  Future<SosAlert> triggerSos({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    final profile = _userRepository.getUserProfile();
    final contacts = _userRepository.getEmergencyContacts();
    final medical = _userRepository.getMedicalInfo();

    final contactNames = contacts.map((c) => c.name).toList();
    final contactPhones = contacts.map((c) => c.phone).toList();

    final String message = _buildSosMessage(
      senderName: profile?.name ?? 'RoadSoS User',
      latitude: latitude,
      longitude: longitude,
      address: address,
      medicalInfo: medical,
    );

    // Write to offline sqlite queue
    final alert = SosAlert(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: profile?.id ?? 'anonymous',
      latitude: latitude,
      longitude: longitude,
      address: address,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      contactsNotified: contactNames,
      status: 'pending',
      synced: 0,
    );

    await _localDatasource.queueSosAlert(alert);

    // Fire native SMS fallback broadcast
    if (contactPhones.isNotEmpty) {
      await _smsService.sendEmergencySms(
        recipients: contactPhones,
        message: message,
      );
    }

    return alert;
  }

  /// Get queued alerts waiting for online sync
  Future<List<SosAlert>> getQueuedAlerts() async {
    return await _localDatasource.getUnsyncedSosAlerts();
  }

  /// Mark alert synced
  Future<void> syncAlert(String alertId) async {
    await _localDatasource.markSosAlertSynced(alertId);
  }

  String _buildSosMessage({
    required String senderName,
    required double latitude,
    required double longitude,
    required String address,
    required MedicalInfo medicalInfo,
  }) {
    final String mapsLink = 'https://maps.google.com/?q=$latitude,$longitude';
    
    StringBuffer sb = StringBuffer();
    sb.writeln('⚠️ EMERGENCY SOS - RoadSoS ⚠️');
    sb.writeln('$senderName needs urgent help on the road.');
    sb.writeln('Location: $address');
    sb.writeln('GPS Map Link: $mapsLink');
    
    if (medicalInfo.bloodType != 'Unknown') {
      sb.writeln('Medical Profile:');
      sb.writeln('- Blood: ${medicalInfo.bloodType}');
      if (medicalInfo.allergies.isNotEmpty) sb.writeln('- Allergies: ${medicalInfo.allergies}');
      if (medicalInfo.conditions.isNotEmpty) sb.writeln('- Conditions: ${medicalInfo.conditions}');
    }
    
    return sb.toString();
  }
}
