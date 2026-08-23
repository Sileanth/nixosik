{
  lib,
  config,
  ...
}:
let
  cfg = config.mc.ghostty;
in
{

  imports = [
  ];

  options = {
    mc.ghostty = {
      enable = lib.mkEnableOption "enable kityy";
    };

  };
  config = lib.mkIf cfg.enable {
    home-manager.users.sileanth = {
      programs.ghostty = {
        enable = true;
        shellIntegration = {
          enableFishIntegration = true;
          enableZshIntegration = true;
        };
        settings = {
          command = "zsh";

        };
      };
    };
  };
}
