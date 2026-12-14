{
  lib,
  buildDartApplication,
  larksFlutter,
  gitMinimal,
  coreutils,
  src,
  sourceLockHash,
  pluginBuildKit,
  compositor,
}:
let
  pubspecLock = lib.importJSON ./plugin_manager_backend-pubspec-lock.json;
  installationMetadata = builtins.toJSON {
    schema = 1;
    buildKit = "${pluginBuildKit}";
    larksctl = "${compositor}/bin/larksctl";
  };
in
assert lib.assertMsg (pubspecLock.source_sha256 == sourceLockHash) ''
  packages/larks_plugin_manager/pubspec.lock changed without regenerating its Nix lock;
  run `tools/larks-nix refresh-pub-locks`
'';
(buildDartApplication.override { dart = larksFlutter.dart; }) {
  pname = "larks-plugins";
  version = "0.0.0";
  inherit src pubspecLock;
  sourceRoot = "source/packages/larks_plugin_manager";
  dartEntryPoints."bin/larks-plugins" = "bin/larks_plugins.dart";
  extraWrapProgramArgs = "--prefix PATH : ${
    lib.makeBinPath [
      larksFlutter.dart
      gitMinimal
      coreutils
    ]
  }";
  preFixup = ''
    installLarksPluginMetadata() {
      printf '%s\n' ${lib.escapeShellArg installationMetadata} \
        > $out/bin/larks-plugins.installation.json
    }
    # The Dart fixup hook wraps every existing bin/* entry. Add metadata after
    # that hook so it stays beside the executable without being treated as one.
    postFixupHooks+=(installLarksPluginMetadata)
  '';
  doInstallCheck = true;
  installCheckPhase = ''
    $out/bin/larks-plugins --help > help.txt
    grep --fixed-strings 'submit COMMAND' help.txt
    test -f $out/bin/larks-plugins.installation.json
  '';
  meta = {
    description = "Build-time plugin composition manager for Larks";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
  };
}
