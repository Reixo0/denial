{
  lib,
  stdenvNoCC,
  callPackage,
  makeWrapper,
  patchelf,
  coreutils,
  ddcutil,
  libglvnd,
  libpulseaudio,
  pam,
  systemd,
  xwayland,
  gnused,
  util-linux,
  larksFlutter,
  src,
  runCommand,
  yq-go,
  taskbarSrc ? null,
  version ? "0.0.0+unknown",
  buildIdentity ? "nix.unknown",
  sourceRevision ? "unknown",
}:

let
  sourceFor =
    roots:
    lib.fileset.toSource {
      root = src.origSrc;
      fileset = lib.fileset.intersection (lib.fileset.fromSource src) (
        lib.fileset.unions (map (root: src.origSrc + "/${root}") roots)
      );
    };
  compositor = callPackage ./compositor.nix {
    src = sourceFor [
      "compositor"
      "packaging/arch/larks-portals.conf"
      "packaging/arch/larks.portal"
      "protocol"
    ];
    inherit version buildIdentity;
  };
  # Vendor the development dependency from the locked multi-package collection.
  uiSourceFor =
    roots:
    assert lib.assertMsg (taskbarSrc != null) ''
      The development workspace requires plugins/larks_taskbar from the locked
      larks-plugins collection. Supply taskbarSrc when using this expression directly.
    '';
    runCommand "source" { nativeBuildInputs = [ yq-go ]; } ''
      mkdir -p $out/plugins
      cp -R ${sourceFor roots}/. $out/
      cp -R ${
        lib.cleanSourceWith {
          src = taskbarSrc;
          filter =
            path: type:
            !(
              type == "directory"
              && builtins.elem (baseNameOf (toString path)) [
                ".git"
                ".dart_tool"
                "build"
              ]
            );
        }
      } $out/plugins/larks_taskbar
      chmod -R u+w $out
      if [ -f "$out/dart_shell/pubspec.yaml" ]; then
        yq -i '.dev_dependencies.larks_taskbar = {"path": "../plugins/larks_taskbar"}' \
          "$out/dart_shell/pubspec.yaml"
        yq -i '.packages.larks_taskbar.source = "path" |
          .packages.larks_taskbar.description = {"path": "../plugins/larks_taskbar", "relative": true}' \
          "$out/dart_shell/pubspec.lock"
      fi
    '';
  dartShell = callPackage ./dart-shell.nix {
    src = uiSourceFor [
      "dart_shell"
      "packages/larks_sdk"
      "packages/larks_flutter_sdk"
      "plugins/larks_top_bar"
      "plugins/larks_desktop"
      "plugins/larks_launcher"
      "plugins/larks_clock"
      "plugins/larks_pets"
      "protocol"
    ];
    sourceLockHash = builtins.hashFile "sha256" (src.origSrc + "/dart_shell/pubspec.lock");
    # The shell's manifest version is source metadata. Keep it independent of
    # the final package identity so packaging-only changes do not rebuild AOT.
    version = "0.0.0";
  };
  nativeApp = callPackage ./native-app.nix {
    src = sourceFor [ "native_app" "compositor" ];
  };
  polkitApp = callPackage ./polkit-app.nix {
    inherit nativeApp;
    src = sourceFor [
      "polkit_app"
      "packages/larks_sdk"
      "packages/larks_flutter_sdk"
      "protocol/generated/dart"
    ];
    sourceLockHash = builtins.hashFile "sha256" (src.origSrc + "/polkit_app/pubspec.lock");
    version = "0.0.0";
  };
  settingsApp = callPackage ./settings-app.nix {
    inherit nativeApp;
    src = uiSourceFor [
      "dart_shell"
      "packages/larks_sdk"
      "packages/larks_flutter_sdk"
      "plugins/larks_top_bar"
      "plugins/larks_desktop"
      "plugins/larks_launcher"
      "plugins/larks_clock"
      "plugins/larks_pets"
      "protocol"
      "settings_app"
    ];
    sourceLockHash = builtins.hashFile "sha256" (src.origSrc + "/settings_app/pubspec.lock");
    version = "0.0.0";
  };
  pluginManagerApp = callPackage ./plugin-manager-app.nix {
    inherit pluginManagerBackend nativeApp;
    src = sourceFor [
      "plugin_manager_app"
      "packages/larks_sdk"
      "packages/larks_flutter_sdk"
      "protocol/generated/dart"
    ];
    sourceLockHash = builtins.hashFile "sha256" (src.origSrc + "/plugin_manager_app/pubspec.lock");
    version = "0.0.0";
  };
  pluginManagerBackend = callPackage ./plugin-manager-backend.nix {
    inherit pluginBuildKit compositor;
    src = sourceFor [
      "packages/larks_plugin_manager"
      "packages/larks_sdk"
    ];
    sourceLockHash = builtins.hashFile "sha256" (
      src.origSrc + "/packages/larks_plugin_manager/pubspec.lock"
    );
  };
  pluginBuildKit = callPackage ./plugin-build-kit.nix {
    src = sourceFor [
      "dart_shell"
      "packages/larks_sdk"
      "packages/larks_flutter_sdk"
      "plugins/larks_top_bar"
      "plugins/larks_desktop"
      "plugins/larks_launcher"
      "plugins/larks_clock"
      "plugins/larks_pets"
      "plugins/builtins.yaml"
      "protocol/generated/dart"
      "compositor/src/lib.rs"
      "prebuilt/flutter-engine"
      "LICENSE"
      "tools/prepare-larks-plugin-kit"
    ];
    inherit sourceRevision;
  };
  packageSrc = sourceFor [
    "README.md"
    "LICENSE"
    "LICENSES/CC-BY-SA-4.0.txt"
    "LICENSES/GPL-3.0-only.txt"
    "packages/larks_flutter_sdk/assets/cursors/BIBATA_MODERN_ICE.md"
    "packages/larks_flutter_sdk/assets/fonts/OFL.txt"
    "packages/larks_flutter_sdk/assets/fonts/README.md"
    "packages/larks_flutter_sdk/assets/fonts/roboto_flex/OFL.txt"
    "packages/larks_flutter_sdk/assets/wallpapers/ATTRIBUTION.md"
    "docs/man"
    "docs/PLUGIN_DEVELOPMENT.md"
    "packaging/arch/larks-portal.service"
    "packaging/arch/larks-portals.conf"
    "packaging/arch/larks-session"
    "packaging/arch/larks.desktop"
    "packaging/arch/larks.portal"
    "packaging/arch/dev.larks.Settings.desktop"
    "packaging/dev.larks.PluginManager.desktop"
    "packaging/dev.larks.Welcome.desktop"
    "packaging/arch/org.freedesktop.impl.portal.desktop.larks.service"
    "packaging/arch/outputs.conf"
    "packaging/arch/session.conf"
    "packaging/arch/xdg-desktop-portal-wlr-Larks"
    "packaging/larks-session.target"
    "packaging/larks-polkit-agent.service"
    "packaging/larks-suspend-mode"
  ];
  runtimeLibraryPath = lib.makeLibraryPath [
    libglvnd
    pam
    libpulseaudio
    ddcutil
  ];
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "larks";
  inherit version;
  src = packageSrc;

  dontUnpack = true;
  nativeBuildInputs = [
    makeWrapper
    patchelf
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 ${compositor}/bin/larksd $out/bin/larksd
    install -Dm755 ${compositor}/bin/larksctl $out/bin/larksctl
    makeWrapper ${compositor}/bin/larks-portal $out/bin/larks-portal \
      --add-flags "--dialog-bundle $out/lib/larks/polkit"
    install -Dm755 ${packageSrc}/packaging/arch/larks-session $out/bin/larks-session
    patchShebangs $out/bin/larks-session

    install -d $out/lib/larks/flutter
    cp --recursive ${dartShell}/. $out/lib/larks/flutter/

    install -d $out/lib/larks/settings
    cp --recursive ${settingsApp}/app/larks-settings/. $out/lib/larks/settings/
    ln --symbolic ../lib/larks/settings/larks-settings $out/bin/larks-settings

    install -d $out/lib/larks/polkit
    cp -R ${polkitApp}/app/larks-polkit-dialog/. $out/lib/larks/polkit/
    mv $out/lib/larks/polkit/larks-polkit-dialog $out/lib/larks/polkit/larks-app
    makeWrapper ${compositor}/bin/larks-polkit-agent $out/bin/larks-polkit-agent \
      --add-flags "--runner $out/lib/larks/polkit/larks-app --bundle $out/lib/larks/polkit --engine $out/lib/larks/polkit/lib/libflutter_engine.so"
    install -Dm644 ${packageSrc}/packaging/larks-polkit-agent.service \
      $out/lib/systemd/user/larks-polkit-agent.service
    substituteInPlace $out/lib/systemd/user/larks-polkit-agent.service \
      --replace-fail '/usr/bin/larks-polkit-agent' "$out/bin/larks-polkit-agent"

    install -m644 ${pluginBuildKit}/runtime/.larks-ui-source.json \
      $out/lib/larks/flutter/.larks-ui-source.json

    install -Dm644 ${packageSrc}/packaging/larks-session.target \
      $out/lib/systemd/user/larks-session.target
    install -Dm644 ${packageSrc}/packaging/arch/larks-portal.service \
      $out/lib/systemd/user/larks-portal.service
    substituteInPlace $out/lib/systemd/user/larks-portal.service \
      --replace-fail 'ExecStart=/usr/bin/larks-portal' "ExecStart=$out/bin/larks-portal"

    install -Dm755 ${packageSrc}/packaging/larks-suspend-mode \
      $out/lib/systemd/system-sleep/larks-suspend-mode
    substituteInPlace $out/lib/systemd/system-sleep/larks-suspend-mode \
      --replace-fail '#!/bin/sh' '#!${stdenvNoCC.shell}' \
      --replace-fail "sed 's/\\[//g; s/\\]//g'" "${gnused}/bin/sed 's/\\[//g; s/\\]//g'" \
      --replace-fail 'command -v loginctl' 'test -x ${systemd}/bin/loginctl' \
      --replace-fail 'loginctl list-sessions' '${systemd}/bin/loginctl list-sessions' \
      --replace-fail 'loginctl show-session' '${systemd}/bin/loginctl show-session' \
      --replace-fail 'loginctl show-user' '${systemd}/bin/loginctl show-user' \
      --replace-fail 'logger -t larks-suspend-mode' '${util-linux}/bin/logger -t larks-suspend-mode'

    install -Dm644 ${packageSrc}/packaging/arch/larks.desktop \
      $out/share/wayland-sessions/larks.desktop
    substituteInPlace $out/share/wayland-sessions/larks.desktop \
      --replace-fail '/usr/bin/larks-session' "$out/bin/larks-session"

    install -Dm644 ${packageSrc}/packaging/arch/dev.larks.Settings.desktop \
      $out/share/applications/dev.larks.Settings.desktop
    substituteInPlace $out/share/applications/dev.larks.Settings.desktop \
      --replace-fail '/usr/bin/larks-settings' "$out/bin/larks-settings"
    install -Dm644 ${packageSrc}/packaging/dev.larks.Welcome.desktop \
      $out/share/applications/dev.larks.Welcome.desktop
    substituteInPlace $out/share/applications/dev.larks.Welcome.desktop \
      --replace-fail '/usr/bin/larks-settings' "$out/bin/larks-settings"

    install -Dm644 ${packageSrc}/packaging/arch/larks-portals.conf \
      $out/share/xdg-desktop-portal/larks-portals.conf
    install -Dm644 ${packageSrc}/packaging/arch/larks.portal \
      $out/share/xdg-desktop-portal/portals/larks.portal
    install -Dm644 \
      ${packageSrc}/packaging/arch/org.freedesktop.impl.portal.desktop.larks.service \
      $out/share/dbus-1/services/org.freedesktop.impl.portal.desktop.larks.service
    substituteInPlace \
      $out/share/dbus-1/services/org.freedesktop.impl.portal.desktop.larks.service \
      --replace-fail '/usr/bin/larks-portal' "$out/bin/larks-portal"

    install -Dm644 ${packageSrc}/packaging/arch/xdg-desktop-portal-wlr-Larks \
      $out/etc/xdg/xdg-desktop-portal-wlr/Larks
    install -Dm644 ${packageSrc}/packaging/arch/session.conf \
      $out/etc/larks/session.conf
    install -Dm644 ${packageSrc}/packaging/arch/outputs.conf \
      $out/etc/larks/outputs.conf

    install -Dm644 ${packageSrc}/README.md $out/share/doc/larks/README.md
    install -d $out/share/larks
    printf '%s\n' '${buildIdentity}' >$out/share/larks/build-identity
    printf '%s\n' '${sourceRevision}' >$out/share/larks/source-revision
    for manual in larksctl larksd larks-session larks-portal; do
      install -Dm644 ${packageSrc}/docs/man/$manual.1 $out/share/man/man1/$manual.1
    done
    install -Dm644 ${packageSrc}/packages/larks_flutter_sdk/assets/wallpapers/ATTRIBUTION.md \
      $out/share/doc/larks/WALLPAPERS.md
    install -Dm644 ${packageSrc}/packages/larks_flutter_sdk/assets/cursors/BIBATA_MODERN_ICE.md \
      $out/share/doc/larks/CURSORS.md
    install -Dm644 ${packageSrc}/packages/larks_flutter_sdk/assets/fonts/README.md \
      $out/share/doc/larks/FONTS.md
    install -Dm644 ${packageSrc}/LICENSE $out/share/licenses/larks/LICENSE
    install -Dm644 ${packageSrc}/LICENSES/CC-BY-SA-4.0.txt \
      $out/share/licenses/larks/CC-BY-SA-4.0.txt
    install -Dm644 ${packageSrc}/LICENSES/GPL-3.0-only.txt \
      $out/share/licenses/larks/GPL-3.0-only.txt
    install -Dm644 ${packageSrc}/packages/larks_flutter_sdk/assets/fonts/OFL.txt \
      $out/share/licenses/larks/OFL-1.1.txt
    install -Dm644 ${packageSrc}/packages/larks_flutter_sdk/assets/fonts/roboto_flex/OFL.txt \
      $out/share/licenses/larks/OFL-1.1-RobotoFlex.txt

    wrapProgram $out/bin/larks-session \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          systemd
          xwayland
        ]
      }

    runHook postInstall
  '';

  # The compositor loads these libraries with dlopen, so the normal ELF
  # dependency scanner cannot retain them while fixing up this composed output.
  postFixup = ''
    patchelf --add-rpath ${runtimeLibraryPath} $out/bin/larksd
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test -x $out/bin/larksd
    test -x $out/bin/larksctl
    test -x $out/bin/larks-portal
    test -x $out/bin/larks-settings
    test -x $out/bin/larks-polkit-agent
    test -x $out/lib/larks/polkit/larks-app
    test "$(readlink $out/bin/larks-settings)" = ../lib/larks/settings/larks-settings
    ! grep --binary-files=text --recursive --fixed-strings \
      'flutter-engine-toolchain-' $out/lib/larks/settings
    test -x $out/bin/larks-session
    test -f $out/lib/larks/flutter/data/icudtl.dat
    test -f $out/lib/larks/flutter/lib/libapp.so
    test -f $out/lib/larks/flutter/lib/libflutter_engine.so
    test -f $out/share/wayland-sessions/larks.desktop
    test -f $out/lib/systemd/user/larks-session.target
    grep --fixed-strings '${buildIdentity}' $out/share/larks/build-identity
    grep --fixed-strings '${sourceRevision}' $out/share/larks/source-revision
    ! grep --recursive --fixed-strings '/usr/bin/larks' \
      $out/share/wayland-sessions \
      $out/share/applications \
      $out/share/dbus-1/services \
      $out/lib/systemd/user
    grep --fixed-strings "Exec=$out/bin/larks-session" \
      $out/share/wayland-sessions/larks.desktop
    grep --fixed-strings "ExecStart=$out/bin/larks-portal" \
      $out/lib/systemd/user/larks-portal.service
    case "$(patchelf --print-rpath $out/bin/larksd)" in
      *${lib.getLib libglvnd}/lib*) ;;
      *)
        echo "larksd is missing its libglvnd runtime search path" >&2
        exit 1
        ;;
    esac
    runHook postInstallCheck
  '';

  passthru = {
    inherit
      compositor
      dartShell
      settingsApp
      nativeApp
      polkitApp
      pluginManagerApp
      pluginManagerBackend
      pluginBuildKit
      ;
    inherit buildIdentity sourceRevision;
    pluginManager = callPackage ./plugin-manager-package.nix {
      larks = finalAttrs.finalPackage;
      inherit
        larksFlutter
        pluginManagerApp
        pluginManagerBackend
        pluginBuildKit
        packageSrc
        version
        ;
    };
    providedSessions = [ "larks" ];
    tests.path-contract = callPackage ./tests/path-contract.nix {
      package = finalAttrs.finalPackage;
      pluginManager = finalAttrs.finalPackage.pluginManager;
    };
  };

  meta = {
    description = "Flutter-native Wayland compositor and desktop shell";
    homepage = "https://github.com/Reixo0/larks";
    license = with lib.licenses; [
      gpl3Plus
      gpl3Only
      cc-by-sa-40
      ofl
    ];
    mainProgram = "larks-session";
    platforms = [ "x86_64-linux" ];
  };
})
