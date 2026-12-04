import 'package:flutter/foundation.dart';

import '../network/api_client.dart';

class AccountIdentity {
  const AccountIdentity({
    required this.authUserId,
    this.fullName,
    this.email,
    this.imageUrl,
  });

  final String authUserId;
  final String? fullName;
  final String? email;
  final String? imageUrl;

  String get displayName {
    final savedName = fullName?.trim();
    if (savedName != null && savedName.isNotEmpty) return savedName;

    final localPart = (email ?? '').split('@').first.trim();
    if (localPart.isEmpty) return 'Người dùng Smart Finance';
    final words = localPart
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map(
          (part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        );
    return words.join(' ');
  }

  String get greetingName {
    final words = displayName.split(RegExp(r'\s+'));
    return words.isEmpty ? displayName : words.last;
  }

  String get initials {
    final words = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'SF';
    if (words.length == 1) return words.first[0].toUpperCase();
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }
}

typedef LoadAccountIdentity = Future<AccountIdentity> Function();
typedef SaveAccountFullName = Future<AccountIdentity> Function(String name);

class AccountProfileController extends ChangeNotifier {
  AccountProfileController({
    LoadAccountIdentity? loadIdentity,
    SaveAccountFullName? saveFullName,
  }) : _loadIdentity = loadIdentity ?? _loadFromServer,
       _saveFullName = saveFullName ?? _saveNameToServer;

  final LoadAccountIdentity _loadIdentity;
  final SaveAccountFullName _saveFullName;

  AccountIdentity? identity;
  Object? error;
  bool loading = false;
  bool saving = false;

  Future<void> load() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      identity = await _loadIdentity();
    } catch (exception) {
      error = exception;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> changeFullName(String value) async {
    final normalized = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    final characterCount = normalized.runes.length;
    if (characterCount < 2 || characterCount > 80) {
      throw const FormatException('Họ tên phải có từ 2 đến 80 ký tự.');
    }
    saving = true;
    error = null;
    notifyListeners();
    try {
      identity = await _saveFullName(normalized);
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  static Future<AccountIdentity> _loadFromServer() async {
    final profile = await ApiClient
        .instance
        .modules
        .serverpod_auth_core
        .userProfileInfo
        .get();
    return AccountIdentity(
      authUserId: profile.authUserId.toString(),
      fullName: profile.fullName,
      email: profile.email,
      imageUrl: profile.imageUrl?.toString(),
    );
  }

  static Future<AccountIdentity> _saveNameToServer(String name) async {
    final profile = await ApiClient.instance.accountProfile.changeFullName(
      name,
    );
    return AccountIdentity(
      authUserId: profile.authUserId.toString(),
      fullName: profile.fullName,
      email: profile.email,
      imageUrl: profile.imageUrl?.toString(),
    );
  }
}
