# millennium-nix

Declarative configuration for [Millennium](https://github.com/SteamClientHomebrew/Millennium), an open-source framework for customizing the Steam client with themes and plugins.

`millennium-nix` provides pre-packaged Millennium plugins and themes, together with a [Home Manager](https://github.com/nix-community/home-manager) module to manage their installation and configuration declaratively.

## Installation

Add `millennium-nix` to your flake inputs:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    millennium-nix = {
      url = "github:LucasOe/millennium-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

## Usage

### Home Manager

Import the Home Manager module and configure Millennium through `programs.millennium`.

For example:

```nix
{ inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  millenniumPkgs = inputs.millennium-nix.legacyPackages.${system};
in
{
  imports = [ inputs.millennium-nix.homeManagerModules.default ];

  programs.millennium = {
    enable = true;

    themes = with millenniumPkgs.millenniumThemes; [
      simply-dark
    ];

    plugins = with millenniumPkgs.millenniumPlugins; [
      extendium
    ];

    # Chromium extensions to install through Extendium.
    # Extension IDs can be found in their Chrome Web Store URLs.
    extensions = [
      "kdbmhfkmnlmbkgbabkdealhhbfhlmmon" # SteamDB
    ];

    config = {
      plugins.enabledPlugins = [ "extendium" ];
      themes.activeTheme = "simply-dark";
    };
  };
}
```

### Configuration options

The module exposes the following options:

| Option | Type | Default | Description |
|---|---|---|---|
| `programs.millennium.enable` | Boolean | `false` | Enables the Millennium configuration module |
| `programs.millennium.disableUpdates` | Boolean | `true` | Disables automatic Millennium, plugin, and theme updates and their notifications |
| `programs.millennium.themes` | List of packages | `[]` | Themes to install |
| `programs.millennium.plugins` | List of packages | `[]` | Plugins to install |
| `programs.millennium.extensions` | List of strings | `[]` | Chromium extension IDs to install through Extendium |
| `programs.millennium.config` | Attribute set | `{}` | Millennium configuration at `~/.config/millennium/config.json` |

## Available packages

Packages are exposed through the following flake outputs:

- `legacyPackages.x86_64-linux.millenniumPlugins`: All plugins from the official [PluginDatabase](https://github.com/SteamClientHomebrew/PluginDatabase) that provide a release.
- `legacyPackages.x86_64-linux.millenniumThemes`: All themes from the official [ThemeDatabase](https://github.com/SteamClientHomebrew/ThemeDatabase)
- `overlays.default` — exposes both collections through `pkgs.millenniumPlugins` and `pkgs.millenniumThemes`

Plugins and themes are automatically updated daily. For a full list of package names and versions, see [latest-plugins.json](./latest-plugins.json) and [latest-themes.json](./latest-themes.json).

## Differences from nixos-millennium

This project is heavily inspired by [nixos-millennium](https://github.com/re1n0/nixos-millennium) and provides an alternative approach to declaratively managing Millennium.

The main difference is how plugins and themes are packaged.

This flake uses the official Millennium databases as its package source and fetches pre-existing upstream releases or repository snapshots.

This approach has a few advantages:

- No need to build individual plugins or themes from source.
- No binary cache is required.
- Package updates can be automated independently of the Nix module.

The two projects have different module interfaces and package implementations, so their configurations are not directly interchangeable.

## Acknowledgments

- [re1n0/nixos-millennium](https://github.com/re1n0/nixos-millennium) for the original inspiration and reference implementation.
- [SteamClientHomebrew/PluginDatabase](https://github.com/SteamClientHomebrew/PluginDatabase) for the official plugin database.
- [SteamClientHomebrew/ThemeDatabase](https://github.com/SteamClientHomebrew/ThemeDatabase) for the official theme database.
- [Millennium](https://github.com/SteamClientHomebrew/Millennium) for making Steam customization possible.
