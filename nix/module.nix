{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.larks;
in
{
  options.programs.larks = {
    enable = lib.mkEnableOption "Larks, a Flutter-native Wayland compositor";
    package = lib.mkPackageOption pkgs "larks" { };

    engine.buildFromSource = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Build the locked release engine with the host's package set instead of
        reusing the pinned cache producer. Older libc or compiler runtimes
        automatically use this path. A cache miss otherwise builds the pinned
        producer from source without requiring this option.
      '';
    };

    plugins = {
      enable = lib.mkEnableOption "Larks's plugin development and composition tools";
      package = lib.mkPackageOption pkgs "larksPluginManager" { };
    };

    polkitAgent = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to run a PolicyKit authentication agent in Larks sessions.
          Disable this when another desktop component already provides one.
        '';
      };
      command = lib.mkOption {
        type = lib.types.str;
        default = "${cfg.package}/bin/larks-polkit-agent";
        defaultText = lib.literalExpression ''
          "''${config.programs.larks.package}/bin/larks-polkit-agent"
        '';
        description = "Absolute command used for the PolicyKit authentication agent.";
      };
    };

    ddc.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to enable I2C device access for Larks's DDC monitor controls.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = lib.mkAfter (
      lib.optional cfg.engine.buildFromSource (
        final: _prev: { larksFlutter = final.larksFlutterSource; }
      )
    );
    environment.systemPackages = [
      cfg.package
      pkgs.zenity
    ]
    ++ lib.optional cfg.plugins.enable cfg.plugins.package;
    fonts.packages = [ pkgs.source-han-sans ];

    services.displayManager.sessionPackages = [ cfg.package ];
    services.graphical-desktop.enable = true;

    security.polkit.enable = true;
    security.rtkit.enable = true;
    hardware.i2c.enable = lib.mkDefault cfg.ddc.enable;
    programs.dconf.enable = lib.mkDefault true;
    programs.xwayland.enable = lib.mkDefault true;

    systemd.user.services.larks-polkit-agent = {
      enable = cfg.polkitAgent.enable;
      description = "PolicyKit authentication agent for Larks";
      documentation = [ "https://github.com/Reixo0/larks" ];
      wantedBy = [ "larks-session.target" ];
      partOf = [ "larks-session.target" ];
      after = [ "graphical-session-pre.target" ];
      serviceConfig = {
        # This becomes a drop-in for the packaged unit. Clear its command
        # before applying the configurable one; simple services allow only one.
        ExecStart = [
          ""
          cfg.polkitAgent.command
        ];
        Restart = "on-failure";
        RestartSec = "250ms";
      };
    };

    services.dbus.packages = [ cfg.package ];
    systemd.packages = [ cfg.package ];
    environment.etc."systemd/system-sleep/larks-suspend-mode".source =
      "${cfg.package}/lib/systemd/system-sleep/larks-suspend-mode";

    xdg.portal = {
      enable = lib.mkDefault true;
      wlr = {
        enable = true;
        settings.screencast = {
          # Larks does not expose layer-shell yet, so slurp cannot be used as
          # the chooser. Keep this absolute: the wlr portal does not inherit
          # the interactive session's PATH on NixOS.
          # xdpw waits for the chooser, so GTK must not call back into portals.
          chooser_type = "dmenu";
          chooser_cmd = "GDK_DEBUG=no-portals ${pkgs.zenity}/bin/zenity --list --title='Share your screen' --text='Choose a source to share' --column='Source' --width=520 --height=320";
        };
      };
      extraPortals = [
        cfg.package
        pkgs.xdg-desktop-portal-gtk
      ];
      config.larks = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.Settings" = [
          "larks"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Access" = [
          "larks"
          "gtk"
        ];
        "org.freedesktop.impl.portal.ScreenCast" = "wlr";
        "org.freedesktop.impl.portal.Screenshot" = "wlr";
      };
    };
  };
}
