import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  PermissionService._();

  static final PermissionService instance = PermissionService._();

  /// Check if location permission is granted
  Future<bool> hasLocationPermission() async {
    return await Permission.location.isGranted;
  }

  /// Request location permissions (Foreground and Background)
  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      // Background location permission is requested separately in modern OS
      final bgStatus = await Permission.locationAlways.request();
      return bgStatus.isGranted || status.isGranted;
    }
    return false;
  }

  /// Request phone permission for direct calling
  Future<bool> requestPhonePermission() async {
    final status = await Permission.phone.request();
    return status.isGranted;
  }

  /// Request SMS permission for SOS broadcasting
  Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  /// Request Camera permission for documenting accident scenes
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Request contacts permission for selecting emergency contacts
  Future<bool> requestContactsPermission() async {
    final status = await Permission.contacts.request();
    return status.isGranted;
  }

  /// Request all initial permissions for optimal onboarding
  Future<Map<Permission, PermissionStatus>> requestInitialPermissions() async {
    return await [
      Permission.location,
      Permission.phone,
      Permission.sms,
      Permission.contacts,
    ].request();
  }
}
