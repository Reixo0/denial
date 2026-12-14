{
  pkgs,
  module,
  nixosSystem,
}:

let
  evaluated = nixosSystem {
    inherit (pkgs.stdenv.hostPlatform) system;
    modules = [
      module
      {
        # A consumer overlay must reach Larks's native runtime rather than
        # being bypassed by self.packages from the flake's own package set.
        nixpkgs.overlays = [
          (_final: prev: {
            libgbm = prev.libgbm.overrideAttrs (_: {
              pname = "larks-module-host-libgbm";
            });
            libglvnd = prev.libglvnd.overrideAttrs (_: {
              pname = "larks-module-host-libglvnd";
            });
            fontconfig = prev.fontconfig.overrideAttrs (_: {
              pname = "larks-module-host-fontconfig";
            });
          })
        ];
        boot.loader.grub.enable = false;
        fileSystems."/" = {
          device = "none";
          fsType = "tmpfs";
        };
        programs.larks.enable = true;
        system.stateVersion = "26.05";
      }
    ];
  };
  cfg = evaluated.config;
  hostPkgs = evaluated.pkgs;
  expectedChooser = "GDK_DEBUG=no-portals ${hostPkgs.zenity}/bin/zenity --list --title='Share your screen' --text='Choose a source to share' --column='Source' --width=520 --height=320";
  disabledIntegrations = nixosSystem {
    inherit (pkgs.stdenv.hostPlatform) system;
    modules = [
      module
      {
        boot.loader.grub.enable = false;
        fileSystems."/" = {
          device = "none";
          fsType = "tmpfs";
        };
        programs.larks = {
          enable = true;
          polkitAgent.enable = false;
          ddc.enable = false;
          engine.buildFromSource = true;
        };
        system.stateVersion = "26.05";
      }
    ];
  };
  disabledCfg = disabledIntegrations.config;
  compatible =
    args:
    import ../engine-compatible.nix (
      {
        inherit (pkgs) lib;
        libcVersion = "2.42-67";
        compilerVersion = "15.2.0";
        isGNU = true;
        minimumGlibc = "2.42";
        minimumCompilerRuntime = "15.2";
      }
      // args
    );
in
pkgs.runCommand "larks-module-evaluation" { } ''
  test '${toString cfg.programs.larks.enable}' = 1
  test '${toString (cfg.programs.larks.package.drvPath == hostPkgs.larks.drvPath)}' = 1
  test '${toString (builtins.elem hostPkgs.libgbm cfg.programs.larks.package.compositor.buildInputs)}' = 1
  test '${
    toString (
      cfg.programs.larks.package.compositor.stdenv.cc.libc.drvPath == hostPkgs.stdenv.cc.libc.drvPath
    )
  }' = 1
  test '${
    toString (
      builtins.elem hostPkgs.fontconfig.drvPath (
        map (dep: dep.drvPath) hostPkgs.larksFlutter.engine.buildInputs
      )
    )
  }' = 1
  test '${
    toString (hostPkgs.larksFlutter.engine.nativeLibc.drvPath == hostPkgs.stdenv.cc.libc.drvPath)
  }' = 1
  test '${toString (hostPkgs.larksFlutter.engine.buildStrategy == "cached-engine")}' = 1
  test '${
    toString (hostPkgs.larksFlutter.dart.drvPath == hostPkgs.larksFlutter.engine.dart.drvPath)
  }' = 1
  test '${toString (builtins.elem "--slimpeller" pkgs.larksFlutter.pinnedRawEngine.sourceEngine.release.configureFlags)}' = 1
  test '${
    toString (
      pkgs.lib.hasInfix "larks-args.gn" (
        pkgs.larksFlutter.pinnedRawEngine.sourceEngine.release.preInstall or ""
      )
    )
  }' = 1
  test '${
    toString (
      hostPkgs.larksFlutter.engine.rawEngine.drvPath == pkgs.larksFlutter.pinnedRawEngine.drvPath
    )
  }' = 1
  test '${
    toString (disabledIntegrations.pkgs.larksFlutter.engine.buildStrategy == "host-source")
  }' = 1
  test '${
    toString (
      disabledIntegrations.pkgs.larksFlutter.dart.drvPath
      == disabledIntegrations.pkgs.larksFlutter.engine.dart.drvPath
    )
  }' = 1
  test '${
    toString (
      disabledIntegrations.pkgs.larksFlutter.engine.nativeLibc.drvPath
      == disabledIntegrations.pkgs.stdenv.cc.libc.drvPath
    )
  }' = 1
  test '${toString (builtins.elem cfg.programs.larks.package cfg.services.displayManager.sessionPackages)}' = 1
  test '${toString cfg.security.polkit.enable}' = 1
  test '${toString cfg.security.rtkit.enable}' = 1
  test '${toString cfg.hardware.i2c.enable}' = 1
  test '${toString cfg.programs.xwayland.enable}' = 1
  test '${toString (builtins.elem hostPkgs.source-han-sans cfg.fonts.packages)}' = 1
  test '${cfg.xdg.portal.wlr.settings.screencast.chooser_type}' = dmenu
  test '${toString (cfg.xdg.portal.wlr.settings.screencast.chooser_cmd == expectedChooser)}' = 1
  test '${
    toString (
      cfg.systemd.user.services.larks-polkit-agent.serviceConfig.ExecStart == [
        ""
        "${cfg.programs.larks.package}/bin/larks-polkit-agent"
      ]
    )
  }' = 1
  test '${toString (builtins.elem "larks-session.target" cfg.systemd.user.services.larks-polkit-agent.wantedBy)}' = 1
  test '${toString (!disabledCfg.hardware.i2c.enable)}' = 1
  test '${toString (!disabledCfg.systemd.user.units."larks-polkit-agent.service".enable)}' = 1
  test '${toString (compatible { })}' = 1
  test '${
    toString (compatible {
      libcVersion = "2.44";
      compilerVersion = "16.2.0";
    })
  }' = 1
  test '${toString (!(compatible { libcVersion = "2.41"; }))}' = 1
  test '${toString (!(compatible { compilerVersion = "14.2.0"; }))}' = 1
  test '${
    toString (
      !(compatible {
        compilerVersion = "21.1.8";
        isGNU = false;
      })
    )
  }' = 1
  touch $out
''
