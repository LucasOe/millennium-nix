{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.millennium;
  jsonFormat = pkgs.formats.json { };

  mergedPlugins = pkgs.symlinkJoin {
    name = "millennium-plugins";
    paths = lib.map (plugin: "${plugin}/share/millennium/plugins") cfg.plugins;
  };
in
{
  options.programs.millennium = {
    enable = lib.mkEnableOption "Millenniu, an open-source framework for Steam Client themes and plugins";

    disableUpdates = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Disable automatic updates for Millennium, plugins and themes";
      example = false;
    };

    config = lib.mkOption {
      type = lib.types.submodule { freeformType = jsonFormat.type; };
      default = { };
      description = "Configuration for Millennium";
    };

    themes = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "The theme package to apply for Millennium Steam";
    };

    plugins = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Millennium Steam plugins";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      (lib.mkIf cfg.disableUpdates {
        programs.millennium.config = lib.mkDefault {
          general = {
            checkForMillenniumUpdates = false;
            checkForPluginAndThemeUpdates = false;
            onMillenniumUpdate = 0;
            shouldShowThemePluginUpdateNotifications = false;
          };
          misc = {
            hasShownWelcomeModal = true;
          };
          notifications = {
            showUpdateNotifications = false;
          };
        };
      })

      (lib.mkIf (cfg.config != { }) {
        xdg.configFile."millennium/config.json" = {
          source = jsonFormat.generate "config.json" cfg.config;
          force = true;
        };
      })

      (lib.mkIf (cfg.themes != [ ]) {
        xdg.dataFile = lib.listToAttrs (
          lib.map (theme: {
            name = "Steam/millennium/themes/${theme.pname}";
            value.source = theme;
          }) cfg.themes
        );
      })

      (lib.mkIf (cfg.plugins != [ ]) {
        xdg.dataFile = (
          lib.mapAttrs' (name: _: {
            name = "millennium/plugins/${name}";
            value.source = "${mergedPlugins}/${name}";
          }) (lib.readDir mergedPlugins)
        );
      })
    ]
  );
}
