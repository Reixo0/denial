{
  src ? ../.,
  version ? "0.0.0+unknown",
  buildIdentity ? "nix.unknown",
  sourceRevision ? "unknown",
  flutterNixpkgs ? null,
  pluginCollection ? null,
}:

final: _prev:
let
  cleanSrc = final.lib.cleanSourceWith {
    name = "source";
    inherit src;
    filter =
      path: type:
      let
        name = baseNameOf (toString path);
      in
      !(
        type == "directory"
        && builtins.elem name [
          ".dart_tool"
          ".git"
          "build"
          "out"
          "profiling"
          "target"
        ]
      )
      && name != "libflutter_engine.so";
  };
in
{
  larksFlutter = final.callPackage ./flutter-engine.nix (
    final.lib.optionalAttrs (flutterNixpkgs != null) { inherit flutterNixpkgs; }
  );
  larksFlutterSource = final.callPackage ./flutter-engine.nix (
    {
      buildEngineFromSource = true;
    }
    // final.lib.optionalAttrs (flutterNixpkgs != null) { inherit flutterNixpkgs; }
  );
  larks = final.callPackage ./package.nix {
    src = cleanSrc;
    inherit version buildIdentity sourceRevision;
    taskbarSrc =
      if pluginCollection == null then null else pluginCollection + "/plugins/larks_taskbar";
  };
  larksPluginManager = final.larks.pluginManager;
}
