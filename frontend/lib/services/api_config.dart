import 'package:flutter/foundation.dart';

/// Cấu hình URL gốc của Backend theo từng nền tảng chạy Flutter.
class ApiConfig {
  /// Trả về URL API phù hợp:
  /// - Web / Windows / iOS Simulator: dùng localhost
  /// - Android Emulator: dùng 10.0.2.2 (trỏ về localhost của máy tính host)
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5281/api';
    }
    return 'http://localhost:5281/api';
  }
}
