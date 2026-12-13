{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.mc.gdrive;
in
{
  options.mc.gdrive = {
    enable = lib.mkEnableOption "Mount encrypted Google Drive media (gdrive-crypt) at ~/GDriveMedia";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      rclone
      fuse3
    ];

    systemd.user.services.rclone-gdrive-media = {
      description = "Mount Google Drive (gdrive-crypt) at ~/GDriveMedia";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "default.target" ];
      unitConfig.ConditionPathExists = "%h/.config/rclone/rclone.conf";

      path = [ "/run/wrappers" ];

      serviceConfig = {
        Type = "notify";
        Restart = "on-failure";
        RestartSec = "15s";
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/GDriveMedia";
        ExecStart = ''
          ${pkgs.rclone}/bin/rclone mount gdrive-crypt: %h/GDriveMedia \
            --vfs-cache-mode writes \
            --drive-chunk-size 128M \
            --transfers 6 \
            --poll-interval 1m \
            --dir-cache-time 72h \
            --log-level INFO \
            --stats 30s
        '';
        ExecStop = "/run/wrappers/bin/fusermount3 -uz %h/GDriveMedia";
      };
    };
  };
}
