{
  description = "Millennium Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = nixpkgs.lib;

      plugins = lib.importJSON ./latest-plugins.json;
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nushell
          gh
        ];
      };

      packages.${system} = lib.listToAttrs (
        lib.map (
          plugin:
          lib.nameValuePair plugin.name (
            pkgs.stdenvNoCC.mkDerivation {
              pname = plugin.name;
              version = plugin.version;

              src =
                if plugin.type == "star" then
                  pkgs.fetchurl {
                    url = plugin.url;
                    sha256 = plugin.hash;
                  }
                else if plugin.type == "zip" then
                  pkgs.fetchzip {
                    url = plugin.url;
                    sha256 = plugin.hash;
                  }
                else
                  throw "Unsupported plugin type: ${plugin.type}";

              dontBuild = true;
              # A .star file is one packaged file, so there is nothing to extract
              dontUnpack = plugin.type == "star";

              installPhase = ''
                runHook preInstall

                if [ "${plugin.type}" = "star" ]; then
                  mkdir -p "$out/share/millennium/plugins/"
                  cp "$src" "$out/share/millennium/plugins/${plugin.name}.star"
                else
                  mkdir -p "$out/share/millennium/plugins/$pname"
                  cp -r . "$out/share/millennium/plugins/${plugin.name}/"
                fi

                runHook postInstall
              '';
            }
          )
        ) plugins
      );
    };
}
