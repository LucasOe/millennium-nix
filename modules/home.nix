{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.millennium;
  jsonFormat = pkgs.formats.json { };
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

    xdg.dataFile."millennium/plugins" = lib.mkIf (cfg.plugins != [ ]) {
      source = pkgs.symlinkJoin {
        name = "millennium-plugins";
        paths = map (plugin: "${plugin}/share/millennium/plugins") cfg.plugins;
      };
    };
  };
}
