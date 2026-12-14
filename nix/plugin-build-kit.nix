{
  lib,
  runCommand,
  python3,
  gitMinimal,
  coreutils,
  larksFlutter,
  src,
  sourceRevision,
}:

# Package existing Nix engine/compiler outputs. Enabling a plugin never invokes
# Nix or builds an engine; the manager provisions this kit into user-owned state.
runCommand "larks-plugin-build-kit"
  { nativeBuildInputs = [ python3 gitMinimal coreutils ]; }
  ''
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"
    cp -R ${src} source
    chmod -R u+w source
    # The Nix engine has store-linked dependencies and therefore its own bytes.
    # Record the exact same engine that nix/dart-shell.nix installs, rather than
    # claiming it has the checksum of the separately packaged native build.
    sha256sum ${larksFlutter.engine}/out/host_release/libflutter_engine.so \
      > source/prebuilt/flutter-engine/linux-x64-release/libflutter_engine.so.sha256
    python3 source/tools/prepare-larks-plugin-kit \
      --source-root source \
      --source-revision ${lib.escapeShellArg sourceRevision} \
      --flutter-root ${larksFlutter.sdk} \
      --flutter-revision ${lib.escapeShellArg larksFlutter.frameworkRevision} \
      --engine-root ${larksFlutter.engine} \
      --engine-source-root ${larksFlutter.engineSource} \
      --engine-target host_release --platform linux-x64 --output "$out"
    test -f "$out/flutter/bin/cache/flutter_tools.snapshot"
    test -f "$out/runtime/.larks-ui-source.json"
  ''
