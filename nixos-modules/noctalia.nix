{
  lib,
  config,
  inputs,
  ...
}:
let
  cfg = config.mc.noctalia;
in
{
  imports = [
    inputs.noctalia.nixosModules.default
  ];

  options = {
    mc.noctalia = {
      enable = lib.mkEnableOption "enable noctalia";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.noctalia.enable = true;

    services.upower.enable = lib.mkDefault true;
    services.power-profiles-daemon.enable = lib.mkDefault true;

    home-manager.users.sileanth = {
      imports = [
        inputs.noctalia.homeModules.default
      ];

      programs.noctalia = {
        enable = true;
        settings = {
          theme = {
            mode = "dark";
          };
        };
      };
    };
  };
}
