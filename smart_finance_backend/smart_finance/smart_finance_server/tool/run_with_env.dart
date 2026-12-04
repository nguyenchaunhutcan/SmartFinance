import 'dart:io';

const _testPrefix = 'SERVERPOD_TEST_PASSWORD_';
const _serverpodPrefix = 'SERVERPOD_PASSWORD_';
const _serverpodBuiltInNames = {
  'database': 'SERVERPOD_DATABASE_PASSWORD',
  'redis': 'SERVERPOD_REDIS_PASSWORD',
  'serviceSecret': 'SERVERPOD_SERVICE_SECRET',
};

Future<void> main(List<String> arguments) async {
  var mode = 'development';
  var command = arguments;

  if (command.isNotEmpty && command.first.startsWith('--mode=')) {
    mode = command.first.substring('--mode='.length);
    command = command.sublist(1);
  }
  if (command.isNotEmpty && command.first == '--') {
    command = command.sublist(1);
  }
  if (command.isEmpty) {
    stderr.writeln(
      'Usage: dart run tool/run_with_env.dart [--mode=test] -- <command>',
    );
    exitCode = 64;
    return;
  }

  final envFile = File('.env');
  if (!envFile.existsSync()) {
    stderr.writeln('Missing .env. Copy .env.example to .env first.');
    exitCode = 78;
    return;
  }

  final fileEnvironment = _readEnvFile(envFile);
  final childEnvironment = buildChildEnvironment(
    platformEnvironment: Platform.environment,
    fileEnvironment: fileEnvironment,
    testMode: mode == 'test',
  );

  final process = await Process.start(
    command.first,
    command.sublist(1),
    environment: childEnvironment,
    runInShell: Platform.isWindows,
    mode: ProcessStartMode.inheritStdio,
  );
  exitCode = await process.exitCode;
}

Map<String, String> buildChildEnvironment({
  required Map<String, String> platformEnvironment,
  required Map<String, String> fileEnvironment,
  required bool testMode,
}) {
  final childEnvironment = <String, String>{
    ...platformEnvironment,
    ...fileEnvironment,
  };
  if (!testMode) return childEnvironment;

  for (final entry in fileEnvironment.entries) {
    if (!entry.key.startsWith(_testPrefix)) continue;
    final secretName = entry.key.substring(_testPrefix.length);
    childEnvironment['$_serverpodPrefix$secretName'] = entry.value;
    final builtInName = _serverpodBuiltInNames[secretName];
    if (builtInName != null) childEnvironment[builtInName] = entry.value;
  }
  return childEnvironment;
}

Map<String, String> _readEnvFile(File file) {
  final values = <String, String>{};

  for (final rawLine in file.readAsLinesSync()) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) continue;

    final separator = line.indexOf('=');
    if (separator <= 0) continue;

    final name = line.substring(0, separator).trim();
    var value = line.substring(separator + 1).trim();
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1);
    }
    values[name] = value;
  }

  return values;
}
