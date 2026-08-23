{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.mc.home;
in
{

  imports = [
  ];

  options = {
    mc.home = {
      enable = lib.mkEnableOption "enable home";
    };

  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      chromium
      wireguard-tools
      openlogi
      vscode
      zed-editor
      lazygit
      ripgrep
      btop
      fzf
      uv
      odin
      ols

      tidal-hifi
      tidal-dl
      raylib

      elan
      go
      dig
      gopls

      ansible
      rustup
      rust-analyzer

      pnpm
      nodejs
      codex
      t3code
      jetbrains.clion
      jetbrains.rust-rover
      code-cursor
      opencode
      clang
      clang-tools
      bear

      freecad
      blender
      openscad
      openscad-lsp
      orca-slicer


      just
      obsidian
      ente-auth
      bitwarden-cli
    ];
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.sileanth = {
        home.stateVersion = "26.05";
      };
    };
  };
}
