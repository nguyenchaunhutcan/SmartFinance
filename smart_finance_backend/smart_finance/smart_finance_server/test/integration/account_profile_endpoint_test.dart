import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given AccountProfile endpoint', (sessionBuilder, endpoints) {
    test('rejects an unauthenticated request', () async {
      await expectLater(
        endpoints.accountProfile.get(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('reads and updates only the authenticated user profile', () async {
      final authUsers = AuthUsers();
      final firstUser = await authUsers.create(sessionBuilder.build());
      final secondUser = await authUsers.create(sessionBuilder.build());
      final authenticatedSession = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          firstUser.id.uuid,
          {},
        ),
      );
      final profiles = UserProfiles();

      await profiles.createUserProfile(
        authenticatedSession.build(),
        firstUser.id,
        UserProfileData(
          fullName: 'First User',
          email: 'first@example.com',
        ),
      );
      await profiles.createUserProfile(
        authenticatedSession.build(),
        secondUser.id,
        UserProfileData(
          fullName: 'Second User',
          email: 'second@example.com',
        ),
      );

      final initialProfile = await endpoints.accountProfile.get(
        authenticatedSession,
      );
      expect(initialProfile.authUserId, firstUser.id);
      expect(initialProfile.fullName, 'First User');

      final updatedProfile = await endpoints.accountProfile.changeFullName(
        authenticatedSession,
        '  Nguyễn   Văn An  ',
      );
      expect(updatedProfile.authUserId, firstUser.id);
      expect(updatedProfile.fullName, 'Nguyễn Văn An');

      final unchangedSecondProfile = await profiles.findUserProfileByUserId(
        authenticatedSession.build(),
        secondUser.id,
      );
      expect(unchangedSecondProfile.fullName, 'Second User');
    });
  });
}
