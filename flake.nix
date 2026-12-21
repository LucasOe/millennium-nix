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
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nushell
          gh
        ];
      };

      legacyPackages.${system} = {
        inherit millenniumPlugins;
      };

      overlays.default = final: prev: {
        inherit millenniumPlugins;
      };

      homeManagerModules = {
        millennium = ./modules/home.nix;
        default = self.homeManagerModules.millennium;
      };
    };
}
