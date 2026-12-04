import 'package:test/test.dart';

import '../tool/run_with_env.dart';

void main() {
  test('test passwords map to Serverpod built-in environment names', () {
    final environment = buildChildEnvironment(
      platformEnvironment: const {'PATH': 'existing'},
      fileEnvironment: const {
        'SERVERPOD_TEST_PASSWORD_database': 'database-secret',
        'SERVERPOD_TEST_PASSWORD_redis': 'redis-secret',
        'SERVERPOD_TEST_PASSWORD_serviceSecret': 'service-secret',
      },
      testMode: true,
    );

    expect(environment['SERVERPOD_DATABASE_PASSWORD'], 'database-secret');
    expect(environment['SERVERPOD_REDIS_PASSWORD'], 'redis-secret');
    expect(environment['SERVERPOD_SERVICE_SECRET'], 'service-secret');
    expect(environment['PATH'], 'existing');
  });
}
