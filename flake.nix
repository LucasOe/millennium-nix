{
  description = "Millennium Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = nixpkgs.lib;

      plugins = lib.importJSON ./latest-plugins.json;
      themes = lib.importJSON ./latest-themes.json;

      builders = {
        zip = ./nix/zipPlugin.nix;
        star = ./nix/starlightPlugin.nix;
      };

      millenniumPlugins = lib.listToAttrs (
        map (plugin: {
          name = plugin.name;
          value = pkgs.callPackage (builders.${plugin.type}) { inherit plugin; };
        }) plugins
      );

      millenniumThemes = lib.listToAttrs (
        map (theme: {
          name = theme.name;
          value = pkgs.callPackage ./nix/theme.nix { inherit theme; };
        }) themes
      );
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nushell
          nurl
          gh
        ];
      };

      legacyPackages.${system} = {
        inherit millenniumPlugins millenniumThemes;
      };

      overlays.default = final: prev: {
        inherit millenniumPlugins millenniumThemes;
      };

      homeManagerModules = {
        millennium = {
          imports = [ ./modules/home.nix ];
          _module.args.millenniumPlugins = self.legacyPackages.${system}.millenniumPlugins;
        };
        default = self.homeManagerModules.millennium;
      };
    };
}
