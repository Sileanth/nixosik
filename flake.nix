{
  description = "A very basic flake";

  inputs = {
    # nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";
    masterhub = {
      url = "path:/home/sileanth/Projects/masterhub/implementation";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      # url = "github:nix-community/home-manager";
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-src = {
      url = "github:neovim/neovim/v0.13.0";
      flake = false;
    };
    neovim-nightly = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.neovim-src.follows = "neovim-src";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let

      inherit (self) outputs;
      b = builtins;
      cfg_modules =
        ./nixos-modules
        |> b.readDir
        |> b.attrNames
        |> b.filter (f: nixpkgs.lib.strings.hasSuffix ".nix" f)
        |> b.map (e: ./nixos-modules/${e});
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
      nixosConfigurations =
        let
        in
        {
          helios = nixpkgs.lib.nixosSystem rec {
            system = "x86_64-linux";
            specialArgs = {
              inherit outputs inputs;
              pkgs-unstable = import inputs.nixpkgs-unstable {
                config.allowUnfree = true;
                inherit system;
              };
              pkgs-stable = import inputs.nixpkgs-stable {
                config.allowUnfree = true;
                inherit system;
              };
            };
            modules = cfg_modules ++ [
              ./hosts/helios/configuration.nix
              inputs.masterhub.nixosModules.default
              inputs.home-manager.nixosModules.home-manager
              {
                services.masterhub.enable = true;
                mc = {
                  ddc.enable = true;
                  ollama.enable = true;
                  docker.enable = true;
                  kdeconnect.enable = true;
                  niri.enable = true;
                  nvim.enable = true;
                  shell.enable = true;
                  hyprland.enable = true;
                  steam.enable = true;
                  nix.enable = true;
                  amdGpu.enable = true;
                  home.enable = true;
                  kitty.enable = true;
                  # noctulia.enable = true;
                  noctalia.enable = true;
                  umbriel.enable = true;
                  quickshell.enable = true;
                  android-studio.enable = true;
                  wireguard.enable = true;
                  gdrive.enable = true;
                  paperlessBackup.enable = true;
                  flatpak.enable = true;
                  bluetooth.enable = true;
                  ghostty.enable = true;
                  logitech.enable = true;
                  waydroid.enable = true;
                  raddebugger.enable = true;
                  elegooNotify.enable = true;
                  zram.enable = true;
                };
              }
            ];
          };

          feather = nixpkgs.lib.nixosSystem rec {
            system = "x86_64-linux";
            specialArgs = {
              inherit outputs inputs;
              pkgs-unstable = import inputs.nixpkgs-unstable {
                config.allowUnfree = true;
                inherit system;
              };
              pkgs-stable = import inputs.nixpkgs-stable {
                config.allowUnfree = true;
                inherit system;
              };
            };
            modules = cfg_modules ++ [
              ./hosts/feather/configuration.nix
              inputs.home-manager.nixosModules.home-manager
              {
                mc = {
                  docker.enable = true;
                  home.enable = true;
                  hyprland.enable = true;
                  kdeconnect.enable = true;
                  kitty.enable = true;
                  niri.enable = true;
                  nix.enable = true;
                  noctulia.enable = true;
                  noctalia.enable = true;
                  umbriel.enable = true;
                  nvim.enable = true;
                  shell.enable = true;
                  steam.enable = true;
                  bluetooth.enable = true;
                  flatpak.enable = true;
                  ghostty.enable = true;
                };
              }
            ];
          };

        };
    };
}
