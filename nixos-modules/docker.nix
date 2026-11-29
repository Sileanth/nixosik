{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.mc.docker;
in
{

  imports = [
  ];

  options = {
    mc.docker = {
      enable = lib.mkEnableOption "enable docker";
    };

  };
  config = lib.mkIf cfg.enable {
    home-manager.users.sileanth = {
    };
    virtualisation.podman = {
  enable = true;
  dockerCompat = true; # Creates a symlink from docker to podman
  defaultNetwork.settings.dns_enabled = true; # Required for containers under podman-compose to be able to talk to each other.
};

users.users.sileanth = { # replace `<USERNAME>` with the actual username
  extraGroups = [
    "podman"
  ];
};


    environment.systemPackages = with pkgs; [
      podman-compose
    ];
  };
}
