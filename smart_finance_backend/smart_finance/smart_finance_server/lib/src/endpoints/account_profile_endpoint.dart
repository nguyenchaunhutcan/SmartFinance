import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// Provides authenticated access to the current user's profile.
///
/// The inherited methods always obtain the user id from the authenticated
/// session, so callers cannot read or update another user's profile.
class AccountProfileEndpoint extends UserProfileEditBaseEndpoint {
  @override
  Future<UserProfileModel> changeFullName(
    Session session,
    String? fullName,
  ) {
    return super.changeFullName(
      session,
      normalizeAccountFullName(fullName),
    );
  }
}

/// Trims a profile name, collapses repeated whitespace and validates its size.
String normalizeAccountFullName(String? fullName) {
  final normalized = fullName?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
  final characterCount = normalized.runes.length;

  if (characterCount < 2 || characterCount > 80) {
    throw ArgumentError.value(
      fullName,
      'fullName',
      'Full name must contain between 2 and 80 characters.',
    );
  }

  return normalized;
}
