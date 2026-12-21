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

    config = lib.mkOption {
      type = lib.types.submodule { freeformType = jsonFormat.type; };
      default = { };
      description = "Configuration for Millennium";
    };

    plugins = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Millennium Steam plugins";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."millennium/config.json" = lib.mkIf (cfg.config != { }) {
      source = jsonFormat.generate "config.json" cfg.config;
      force = true;
    };

    xdg.dataFile = lib.mkIf (cfg.plugins != [ ]) (
      lib.mapAttrs' (name: _: {
        name = "millennium/plugins/${name}";
        value.source = "${mergedPlugins}/${name}";
      }) (lib.readDir mergedPlugins)
    );
  };
}
