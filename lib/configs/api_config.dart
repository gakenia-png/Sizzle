import 'package:flutter/foundation.dart';

/// One place to control where the app finds your PHP backend.
class ApiConfig {
  /// Testing on a REAL phone? Put your PC's Wi-Fi IP here, e.g. "192.168.1.5"
  /// (run `ipconfig` on Windows). Phone and PC must be on the same Wi-Fi.
  /// Leave null for the Android emulator, Chrome or desktop.
  static const String? lanIp = null;

  static String get host {
    if (lanIp != null) return lanIp!;
    // The Android emulator reaches your PC at 10.0.2.2 ("localhost" there is
    // the emulator itself, which is why nothing connected before).
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return '10.0.2.2';
    }
    return 'localhost';
  }

  static String get baseUrl => 'http://$host/SIZZLE_api';

  static String url(String file) => '$baseUrl/$file';

  /// Accepts every format that may be stored in the database and returns a
  /// URL the current device can actually load:
  ///   "burger.jpg"                              -> .../uploads/burger.jpg
  ///   "uploads/burger.jpg" or "/uploads/..."    -> .../uploads/burger.jpg
  ///   "http://localhost/SIZZLE_api/uploads/x"   -> host swapped for this device
  ///   "https://example.com/pic.jpg"             -> unchanged
  static String imageUrl(String? raw) {
    var s = (raw ?? '').trim();
    if (s.isEmpty) return '';
    if (s.startsWith('http://') || s.startsWith('https://')) {
      final uri = Uri.tryParse(s);
      if (uri != null &&
          (uri.host == 'localhost' ||
              uri.host == '127.0.0.1' ||
              uri.host == '10.0.2.2')) {
        return uri.replace(host: host, port: uri.hasPort ? uri.port : null).toString();
      }
      return s;
    }
    s = s.replaceAll('\\', '/').replaceFirst(RegExp(r'^/+'), '');
    if (!s.toLowerCase().startsWith('uploads/')) s = 'uploads/$s';
    return Uri.encodeFull('$baseUrl/$s');
  }
}
