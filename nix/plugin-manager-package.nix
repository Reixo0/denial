{
  lib,
  stdenvNoCC,
  makeWrapper,
  larksFlutter,
  larks,
  pluginManagerApp,
  pluginManagerBackend,
  pluginBuildKit,
  packageSrc,
  version,
}:

stdenvNoCC.mkDerivation {
  pname = "larks-plugin-manager";
  inherit version;
  dontUnpack = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    install -d $out/bin $out/lib/larks
    makeWrapper ${pluginManagerApp}/bin/larks-plugin-manager \
      $out/bin/larks-plugin-manager \
      --prefix PATH : ${lib.makeBinPath [ larksFlutter.dart larks ]}
    ln -s ${pluginManagerBackend}/bin/larks-plugins $out/bin/larks-plugins
    ln -s ${pluginManagerBackend}/bin/larks-plugins.installation.json \
      $out/bin/larks-plugins.installation.json
    ln -s ${pluginBuildKit} $out/lib/larks/plugin-build-kit

    install -Dm644 ${packageSrc}/packaging/dev.larks.PluginManager.desktop \
      $out/share/applications/dev.larks.PluginManager.desktop
    substituteInPlace $out/share/applications/dev.larks.PluginManager.desktop \
      --replace-fail '/usr/bin/larks-plugin-manager' \
      "$out/bin/larks-plugin-manager"
    install -Dm644 ${packageSrc}/docs/PLUGIN_DEVELOPMENT.md \
      $out/share/doc/larks-plugin-manager/PLUGIN_DEVELOPMENT.md
    install -Dm644 ${packageSrc}/LICENSE \
      $out/share/licenses/larks-plugin-manager/LICENSE
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    test -x $out/bin/larks-plugin-manager
    test -x $out/bin/larks-plugins
    test -f $out/lib/larks/plugin-build-kit/kit.json
    test ! -e $out/lib/larks/plugin-build-kit/flutter/bin/cache/dart-sdk
    grep --fixed-strings '"dartVersion"' \
      $out/lib/larks/plugin-build-kit/kit.json
    grep --fixed-strings '"dartConstraint"' \
      $out/lib/larks/plugin-build-kit/kit.json
  '';

  meta = {
    description = "Plugin development and composition tools for Larks";
    homepage = "https://github.com/Reixo0/larks";
    license = lib.licenses.gpl3Plus;
    mainProgram = "larks-plugin-manager";
    platforms = [ "x86_64-linux" ];
  };
}
