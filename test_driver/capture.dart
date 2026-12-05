import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  timeout: const Duration(minutes: 8),
  responseDataCallback: (data) async {
    final frames = data?['frames'] as Map<String, dynamic>?;
    if (frames == null || frames.length != 192) {
      throw StateError(
        'Expected 192 screenshots, received ${frames?.length ?? 0}.',
      );
    }
    for (final entry in frames.entries) {
      if (!RegExp(r'^[A-Za-z]+/[A-Za-z]+$').hasMatch(entry.key)) {
        throw FormatException('Invalid frame name: ${entry.key}');
      }
      final output = File('docs/screenshots/${entry.key}.png');
      await output.parent.create(recursive: true);
      await output.writeAsBytes(base64Decode(entry.value as String));
    }
    stdout.writeln('Exported ${frames.length} screenshots to docs/screenshots');
  },
);
