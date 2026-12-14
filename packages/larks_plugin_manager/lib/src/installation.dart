import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'model.dart';

/// Build/packaging-owned metadata, located beside the actual executable.
/// Users never configure these paths, and PATH is not an installation authority.
final class PluginInstallation {
  const PluginInstallation({required this.buildKit, required this.larksctl});

  factory PluginInstallation.discover({String? executable}) {
    final file = File(
      p.join(
        p.dirname(executable ?? Platform.resolvedExecutable),
        'larks-plugins.installation.json',
      ),
    );
    if (!file.existsSync()) {
      throw const CompositionException(
        'Larks plugin tools are incomplete. Update or repair the Larks installation.',
      );
    }
    final value = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    if (value['schema'] != 1) {
      throw const CompositionException(
        'Unsupported Larks plugin installation metadata',
      );
    }
    String resolve(String key) {
      final path = value[key];
      if (path is! String || path.isEmpty) {
        throw CompositionException(
          'Incomplete Larks plugin installation: $key',
        );
      }
      return p.normalize(p.join(file.parent.path, path));
    }

    return PluginInstallation(
      buildKit: resolve('buildKit'),
      larksctl: resolve('larksctl'),
    );
  }

  final String buildKit;
  final String larksctl;
}
