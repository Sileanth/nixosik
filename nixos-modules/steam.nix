{
  lib,
  config,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  cfg = config.mc.steam;
in
{

  imports = [
  ];

  options = {
    mc.steam = {
      enable = lib.mkEnableOption "enable steam";
    };

  };
  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;

    };
    programs.gamescope.enable = true;
    programs.gamemode.enable = true;
   

    home-manager.users.sileanth = {

      home.packages = (with pkgs; [
        bottles
	lutris

      ] )++
     (with pkgs-unstable; [
      heroic
     ]);
       
    };

  };
}
