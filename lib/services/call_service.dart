import 'package:flutter/foundation.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';

class CallService {
  Future<bool> call(String number) async {
    final status = await Permission.phone.request();
    debugPrint('CALL: permission = $status');
    if (!status.isGranted) return false;

    final normalized = _normalize(number);
    debugPrint('CALL: dialing $normalized (original: $number)');
    final ok = await FlutterPhoneDirectCaller.callNumber(normalized);
    debugPrint('CALL: result = $ok');
    return ok ?? false;
  }

  String _normalize(String n) {
    final s = n.replaceAll(RegExp(r'[^\d+]'), '');
    if (s.startsWith('+')) return s;
    if (s.startsWith('00')) return '+${s.substring(2)}';
    if (s.startsWith('251')) return '+$s';
    if (s.startsWith('0')) return '+251${s.substring(1)}';
    return s;
  }
}