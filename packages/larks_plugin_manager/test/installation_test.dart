import 'dart:convert';
import 'dart:io';

import 'package:larks_plugin_manager/larks_plugin_manager.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('installation discovery survives relocation and ignores the working directory', () {
    final root = Directory.systemTemp.createTempSync('larks-installation-');
    try {
      final bin = Directory(p.join(root.path, 'bin'))..createSync();
      final metadata = File(
        p.join(bin.path, 'larks-plugins.installation.json'),
      );
      expect(
        () => PluginInstallation.discover(
          executable: p.join(bin.path, 'larks-plugins'),
        ),
        throwsA(isA<CompositionException>()),
      );
      metadata.writeAsStringSync(
        jsonEncode({
          'schema': 1,
          'buildKit': '../lib/larks/plugin-build-kit',
          'larksctl': 'larksctl',
        }),
      );
      final installation = PluginInstallation.discover(
        executable: p.join(bin.path, 'larks-plugins'),
      );
      expect(
        installation.buildKit,
        p.join(root.path, 'lib/larks/plugin-build-kit'),
      );
      expect(installation.larksctl, p.join(bin.path, 'larksctl'));
      metadata.writeAsStringSync('{"schema":2}');
      expect(
        () => PluginInstallation.discover(
          executable: p.join(bin.path, 'larks-plugins'),
        ),
        throwsA(isA<CompositionException>()),
      );
    } finally {
      root.deleteSync(recursive: true);
    }
  });
}
