import 'package:permission_handler/permission_handler.dart';

class AppPermissions {
  static Future<bool> requestContacts() async {
    final status = await Permission.contacts.request();
    return status.isGranted;
  }
  static Future<bool> requestAll() async {
    final result = await [
      Permission.contacts,
      Permission.phone,
      Permission.microphone,
      Permission.sms;
    ].request();
    return result.values.every((s) => s.isGranted);
  }
}