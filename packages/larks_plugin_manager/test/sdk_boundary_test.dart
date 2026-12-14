import 'package:larks_plugin_manager/src/model.dart';
import 'package:larks_plugin_manager/src/sdk_boundary.dart';
import 'package:test/test.dart';

void main() {
  void validate(String source, {String package = 'example'}) =>
      validateSdkImports(
        package: package,
        path: '/workspace/example/lib/example.dart',
        source: source,
        sdkLibraryRoots: {'larks_flutter_sdk': '/workspace/sdk/lib'},
      );

  test('public high- and low-level SDK APIs are allowed', () {
    validate(
      "import 'package:larks_flutter_sdk/platform.dart';\n"
      "import 'package:larks_flutter_sdk/rendering.dart';\n"
      "export 'package:larks_sdk/composition.dart';",
    );
  });

  test('legacy runtime APIs and SDK private imports are rejected', () {
    for (final uri in [
      'package:larks_dart_shell/larks.dart',
      'package:larks_flutter_sdk/src/platform/larks_bridge.dart',
      'package:larks_sdk/src/composition/annotations.dart',
      '../../sdk/lib/src/platform/larks_bridge.dart',
    ]) {
      expect(
        () => validate("export '$uri';"),
        throwsA(isA<CompositionException>()),
      );
    }
  });

  test('conditional imports cannot bypass the SDK boundary', () {
    expect(
      () => validate(
        "import 'stub.dart' if (dart.library.ui) "
        "'package:larks_flutter_sdk/src/platform/larks_bridge.dart';",
      ),
      throwsA(isA<CompositionException>()),
    );
  });

  test('SDK implementation can reference its own private libraries', () {
    validate(
      "import 'package:larks_flutter_sdk/src/platform/larks_bridge.dart';",
      package: 'larks_flutter_sdk',
    );
  });
}
