import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

class SmsService {
  SmsService._privateConstructor();
  static final SmsService instance = SmsService._privateConstructor();

  static const platform = MethodChannel('com.roadsos.road_sos/sms');

  /// Requests the necessary SMS permission
  Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.status;
    if (status.isGranted) {
      return true;
    }
    
    final result = await Permission.sms.request();
    return result.isGranted;
  }

  /// Sends an emergency SMS silently in the background
  Future<bool> sendEmergencySms({
    required List<String> recipients,
    required String message,
  }) async {
    if (recipients.isEmpty) {
      debugPrint('No recipients provided for SMS.');
      return false;
    }

    final hasPermission = await requestSmsPermission();
    if (!hasPermission) {
      debugPrint('SMS permission denied. Cannot send background SMS.');
      return false;
    }

    // Clean phone numbers
    final cleanedRecipients = recipients
        .map((phoneNumber) => phoneNumber.replaceAll(RegExp(r'[^\d+]'), ''))
        .where((phone) => phone.isNotEmpty)
        .toList();
        
    if (cleanedRecipients.isEmpty) return false;

    bool allSent = true;
    for (String phone in cleanedRecipients) {
      try {
        final bool success = await platform.invokeMethod('sendBackgroundSms', {
          'phone': phone,
          'message': message,
        });
        
        if (success) {
          debugPrint('Sent SOS SMS to $phone');
        } else {
          debugPrint('Failed to send SOS SMS to $phone');
          allSent = false;
        }
      } catch (e) {
        debugPrint('Error sending SMS to $phone: $e');
        allSent = false;
      }
    }
    return allSent;
  }
}
