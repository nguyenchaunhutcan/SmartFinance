import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/profile/account_profile_controller.dart';

void main() {
  group('AccountIdentity', () {
    test('derives a display name and initials from the verified email', () {
      const identity = AccountIdentity(
        authUserId: 'user-1',
        email: 'minh.nguyen-anh@example.com',
      );

      expect(identity.displayName, 'Minh Nguyen Anh');
      expect(identity.greetingName, 'Anh');
      expect(identity.initials, 'MA');
    });

    test('prefers and trims the saved full name', () {
      const identity = AccountIdentity(
        authUserId: 'user-1',
        fullName: '  Nguyễn Văn An  ',
        email: 'different.name@example.com',
      );

      expect(identity.displayName, 'Nguyễn Văn An');
      expect(identity.initials, 'NA');
    });
  });

  group('AccountProfileController', () {
    test('normalizes whitespace before saving a full name', () async {
      String? savedName;
      final controller = AccountProfileController(
        loadIdentity: () async => const AccountIdentity(
          authUserId: 'user-1',
          email: 'user@example.com',
        ),
        saveFullName: (name) async {
          savedName = name;
          return AccountIdentity(
            authUserId: 'user-1',
            fullName: name,
            email: 'user@example.com',
          );
        },
      );
      addTearDown(controller.dispose);

      await controller.changeFullName('  Nguyễn   Văn   An  ');

      expect(savedName, 'Nguyễn Văn An');
      expect(controller.identity?.fullName, 'Nguyễn Văn An');
      expect(controller.saving, isFalse);
      expect(controller.error, isNull);
    });

    test('loads a name saved by a previous controller instance', () async {
      String? persistedName;

      Future<AccountIdentity> loadIdentity() async => AccountIdentity(
        authUserId: 'user-1',
        fullName: persistedName,
        email: 'user@example.com',
      );

      Future<AccountIdentity> saveFullName(String name) async {
        persistedName = name;
        return loadIdentity();
      }

      final firstController = AccountProfileController(
        loadIdentity: loadIdentity,
        saveFullName: saveFullName,
      );
      await firstController.changeFullName('Nguyễn Văn Bình');
      firstController.dispose();

      final reloadedController = AccountProfileController(
        loadIdentity: loadIdentity,
        saveFullName: saveFullName,
      );
      addTearDown(reloadedController.dispose);
      await reloadedController.load();

      expect(persistedName, 'Nguyễn Văn Bình');
      expect(reloadedController.identity?.fullName, 'Nguyễn Văn Bình');
      expect(reloadedController.identity?.displayName, 'Nguyễn Văn Bình');
    });

    test(
      'accepts 2 to 80 characters and rejects names outside the range',
      () async {
        final savedNames = <String>[];
        final controller = AccountProfileController(
          loadIdentity: () async => const AccountIdentity(
            authUserId: 'user-1',
            email: 'user@example.com',
          ),
          saveFullName: (name) async {
            savedNames.add(name);
            return AccountIdentity(
              authUserId: 'user-1',
              fullName: name,
              email: 'user@example.com',
            );
          },
        );
        addTearDown(controller.dispose);

        await expectLater(
          controller.changeFullName('a'),
          throwsA(isA<FormatException>()),
        );

        await controller.changeFullName('An');
        final eightyCharacters = List.filled(80, 'a').join();
        await controller.changeFullName(eightyCharacters);

        final eightyOneCharacters = List.filled(81, 'a').join();
        await expectLater(
          controller.changeFullName(eightyOneCharacters),
          throwsA(isA<FormatException>()),
        );

        expect(savedNames, ['An', eightyCharacters]);
      },
    );
  });
}
