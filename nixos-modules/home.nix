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

      tidal-hifi
      tidal-dl

      elan
      go
      dig
      gopls

      ansible
      rustup
      rust-analyzer

      gemini-cli
      pnpm
      nodejs
      codex
      t3code
      # chatgpt
      jetbrains.clion
      jetbrains.rust-rover
      code-cursor
      opencode
      clang
      clang-tools
      bear
      # solaar

      freecad
      blender
      openscad
      openscad-lsp
      orca-slicer


      just
      obsidian
      ghostty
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
