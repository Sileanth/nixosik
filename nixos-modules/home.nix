{
  lib,
  config,
  pkgs,
  pkgs-unstable,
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
    programs.java.enable = true;

    environment.systemPackages = with pkgs; [
      kotlin
      gradle
      maven
      chromium
      pkgs-unstable.antigravity-hub
      wireguard-tools
      ryubing
      pkgs-unstable.openlogi
      zed-editor
      proton-vpn
      calibre
      lazygit
      jujutsu
      jjui
      qbittorrent
      ripgrep
      btop
      fzf
      vlc
      jellyfin-desktop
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
      vscodium


      ansible
      rustup
      rust-analyzer

      pnpm
      nodejs
      pkgs-unstable.codex
      pkgs-unstable.t3code
      # jetbrains.clion
      # jetbrains.rust-rover
      # code-cursor
      # opencode
      clang
      clang-tools
      bear

      # freecad
      blender
      openscad
      openscad-lsp
      pkgs-unstable.orca-slicer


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
