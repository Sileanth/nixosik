{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.mc.elegooNotify;
  pythonEnv = pkgs.python3.withPackages (ps: [ ps.paho-mqtt ]);
in
{
  options.mc.elegooNotify = {
    enable = lib.mkEnableOption "Desktop notifications for Elegoo Centauri Carbon 2 printer errors";

    host = lib.mkOption {
      type = lib.types.str;
      default = "192.168.1.112";
      description = "IP address or hostname of the Elegoo Centauri Carbon 2 printer.";
    };

    accessCode = lib.mkOption {
      type = lib.types.str;
      default = "DHPPmp";
      description = "LAN access code configured on the printer (used when token_status=1).";
    };

    notifyOnStart = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Send a desktop notification when a print starts.";
    };

    notifyOnComplete = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Also send a desktop notification when a print completes.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.libnotify ];

    systemd.user.services.elegoo-cc2-notify = {
      description = "Elegoo Centauri Carbon 2 desktop notification monitor";
      after = [
        "network-online.target"
        "graphical-session.target"
      ];
      wants = [ "network-online.target" ];
      wantedBy = [ "default.target" ];

      environment = {
        DBUS_SESSION_BUS_ADDRESS = "unix:path=/run/user/%U/bus";
        ELEGOO_HOST = cfg.host;
        ELEGOO_ACCESS_CODE = cfg.accessCode;
        ELEGOO_NOTIFY_ON_START = lib.boolToString cfg.notifyOnStart;
        ELEGOO_NOTIFY_ON_COMPLETE = lib.boolToString cfg.notifyOnComplete;
        NOTIFY_SEND = "${pkgs.libnotify}/bin/notify-send";
      };

      serviceConfig = {
        Type = "simple";
        Restart = "always";
        RestartSec = "10s";
        ExecStart = "${pythonEnv}/bin/python3 ${../scripts/elegoo-cc2-notify.py}";
      };
    };
  };
}
