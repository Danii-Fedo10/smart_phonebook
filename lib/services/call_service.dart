import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';

class CallService {
  Future<bool> call(String number) async {
    final status = await Permission.phone.request();
    if (!status.isGranted) return false;
    final cleaned = number.replaceAll(RegExp(r'[^\d+]'), '');
    final ok = await FlutterPhoneDirectCaller.callNumber(cleaned);
    return ok ?? false;
  }
}