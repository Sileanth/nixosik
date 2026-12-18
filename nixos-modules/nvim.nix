{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.mc.nvim;
in
{

  imports = [
  ];

  options = {
    mc.nvim = {
      enable = lib.mkEnableOption "enable nvim";
    };

  };
  config = lib.mkIf cfg.enable {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      package = inputs.neovim-nightly.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };

    environment.systemPackages = with pkgs; [
      nixd
      nixfmt
      curl
      gnutar
      unzip
    ];

    home-manager.users.sileanth =
      { config, ... }:
      {
        xdg.configFile."nvim".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix/nixosik/nvim";
      };

  };
}
