import 'package:url_launcher/url_launcher.dart';

class CallService {
  CallService._();

  static final CallService instance = CallService._();

  /// Launch phone dialer with specified number
  Future<bool> makePhoneCall(String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanedNumber,
    );
    try {
      if (await canLaunchUrl(launchUri)) {
        return await launchUrl(launchUri);
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
