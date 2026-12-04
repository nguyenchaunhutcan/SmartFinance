import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:smart_finance_client/smart_finance_client.dart';
import 'dart:io';

/// Khởi tạo Singleton Client để kết nối với Serverpod
class ApiClient {
  static Client? _client;

  /// Có thể truyền từ command line:
  /// flutter run --dart-define=SERVER_URL=http://192.168.1.15:8085/
  static String get serverUrl {
    const configured = String.fromEnvironment('SERVER_URL');
    if (configured.trim().isNotEmpty) {
      return configured.endsWith('/') ? configured : '$configured/';
    }

    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8085/';
    } catch (_) {
      // Web không hỗ trợ dart:io Platform.
    }
    return 'http://localhost:8085/';
  }

  static Client get instance {
    if (_client == null) {
      _client = Client(ApiClient.serverUrl)
        ..connectivityMonitor = FlutterConnectivityMonitor()
        ..authSessionManager = FlutterAuthSessionManager();
      _client!.auth.initialize();
    }
    return _client!;
  }
}
