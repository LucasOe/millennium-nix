{
  config,
  lib,
  millenniumPlugins,
  pkgs,
  ...
}:

let
  cfg = config.programs.millennium;
  jsonFormat = pkgs.formats.json { };
in
{
  options.programs.millennium = {
    enable = lib.mkEnableOption "Millennium, an open-source framework for Steam Client themes and plugins";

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

    extensions = lib.mkOption {
      type = lib.types.listOf (lib.types.strMatching "[a-zA-Z]{32}");
      default = [ ];
      description = ''
        List of Chromium extensions for Extendium to install.
        To find the extension ID, check its URL on the
        [Chrome Web Store](https://chrome.google.com/webstore/category/extensions).
      '';
      example = lib.literalExpression ''[ "kdbmhfkmnlmbkgbabkdealhhbfhlmmon" ]'';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      (lib.mkIf cfg.disableUpdates {
        programs.millennium.config = {
          general = {
            checkForMillenniumUpdates = lib.mkDefault false;
            checkForPluginAndThemeUpdates = lib.mkDefault false;
            onMillenniumUpdate = lib.mkDefault 0;
            shouldShowThemePluginUpdateNotifications = lib.mkDefault false;
          };
          misc = {
            hasShownWelcomeModal = lib.mkDefault true;
          };
          notifications = {
            showUpdateNotifications = lib.mkDefault false;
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
        # Copy files instead of symlinking because Extendium expects a writable directory
        home.activation.millenniumPlugins = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          pluginsDir="${config.xdg.dataHome}/millennium/plugins"
          mkdir -p "$pluginsDir"

          ${lib.concatMapStringsSep "\n" (plugin: ''
            for entry in ${plugin}/share/millennium/plugins/*; do
              [ -e "$entry" ] || continue

              name="$(basename "$entry")"
              rm -rf "$pluginsDir/$name"
              cp -r "$entry" "$pluginsDir/$name"
              chmod -R u+w "$pluginsDir/$name"
            done
          '') cfg.plugins}
        '';
      })

      (lib.mkIf (cfg.extensions != [ ]) {
        programs.millennium.plugins = [ millenniumPlugins.extendium ];

        xdg.dataFile = lib.listToAttrs (
          lib.map (extension: {
            name = "Steam/config/htmlcache/External Extensions/${extension}.json";
            value.text = lib.toJSON {
              external_update_url = "https://clients2.google.com/service/update2/crx";
            };
          }) cfg.extensions
        );
      })
    ]
  );
}
