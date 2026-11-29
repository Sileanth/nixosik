{ config, lib, pkgs, inputs, ... }:
let
  packages = inputs.masterhub.packages.${pkgs.stdenv.hostPlatform.system};
in {
  config = lib.mkIf (config.networking.hostName == "helios") {
    environment.systemPackages = [ packages.opendeck packages.opendeck-plugin ];
    services.udev.packages = [ packages.opendeck ];
    environment.pathsToLink = [ "/share/opendeck" ];
    systemd.user.services.opendeck = {
      description = "OpenDeck with MASTERHUB bridge";
      after = [ "graphical-session.target" "masterhub.service" ];
      wants = [ "masterhub.service" ];
      partOf = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${packages.opendeck}/bin/opendeck";
        Restart = "on-failure";
        RestartSec = 5;
        Environment = "WEBKIT_DISABLE_DMABUF_RENDERER=1";
      };
    };
  };
}
