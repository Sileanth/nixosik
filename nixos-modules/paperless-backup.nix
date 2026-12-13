{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.mc.paperlessBackup;

  backupScript = pkgs.writeShellApplication {
    name = "paperless-pull-backup";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
      openssh
      rsync
      util-linux
    ];
    text = ''
      REMOTE_HOST="${cfg.remoteHost}"
      REMOTE_EXPORT_DIR="${cfg.remoteExportDir}"
      BACKUP_ROOT="${cfg.backupDir}"
      KEEP_SNAPSHOTS="${toString cfg.keepSnapshots}"

      SNAPSHOTS_DIR="''${BACKUP_ROOT}/snapshots"
      LATEST_LINK="''${BACKUP_ROOT}/latest"
      LOCK_FILE="''${BACKUP_ROOT}/.backup.lock"

      mkdir -p "''${SNAPSHOTS_DIR}"

      exec 9>"''${LOCK_FILE}"
      if ! flock -n 9; then
        echo "Another Paperless backup is already running." >&2
        exit 0
      fi

      SSH_OPTS=(
        -o BatchMode=yes
        -o ConnectTimeout=10
        -o ServerAliveInterval=15
        -o ServerAliveCountMax=3
      )

      TIMESTAMP="$(date +%Y-%m-%d_%H%M%S)"
      TMP_DIR="''${SNAPSHOTS_DIR}/.in-progress-''${TIMESTAMP}"
      FINAL_DIR="''${SNAPSHOTS_DIR}/''${TIMESTAMP}"

      cleanup() {
        if [ -d "''${TMP_DIR}" ]; then
          rm -rf "''${TMP_DIR}"
        fi
      }
      trap cleanup EXIT

      echo "[$(date -Is)] Exporting Paperless-ngx on ''${REMOTE_HOST} -> ''${REMOTE_EXPORT_DIR}..."
      ssh "''${SSH_OPTS[@]}" "''${REMOTE_HOST}" \
        "sudo install -d -o paperless -g paperless -m 0750 ${lib.escapeShellArg cfg.remoteExportDir} && sudo paperless-manage document_exporter ${lib.escapeShellArg cfg.remoteExportDir} --compare-checksums --delete --no-progress-bar"

      RSYNC_OPTS=(
        -rlptH
        --delete
        "--chmod=Du=rwx,Dgo=rx,Fu=rw,Fgo=r"
        --rsync-path="sudo rsync"
        -e "ssh ''${SSH_OPTS[*]}"
      )

      if [ -L "''${LATEST_LINK}" ] && [ -d "''${LATEST_LINK}" ]; then
        PREV_TARGET="$(readlink -f "''${LATEST_LINK}")"
        RSYNC_OPTS+=(--link-dest="''${PREV_TARGET}")
      fi

      mkdir -p "''${TMP_DIR}"
      echo "[$(date -Is)] Pulling export to ''${FINAL_DIR}..."
      rsync "''${RSYNC_OPTS[@]}" "''${REMOTE_HOST}:''${REMOTE_EXPORT_DIR}/" "''${TMP_DIR}/"

      mv "''${TMP_DIR}" "''${FINAL_DIR}"
      ln -sfn "snapshots/''${TIMESTAMP}" "''${LATEST_LINK}"

      mapfile -t ALL_SNAPS < <(find "''${SNAPSHOTS_DIR}" -mindepth 1 -maxdepth 1 -type d ! -name '.in-progress-*' | sort)
      TOTAL="''${#ALL_SNAPS[@]}"
      if (( TOTAL > KEEP_SNAPSHOTS )); then
        REMOVE_COUNT=$(( TOTAL - KEEP_SNAPSHOTS ))
        for (( i = 0; i < REMOVE_COUNT; i++ )); do
          echo "[$(date -Is)] Pruning old snapshot: ''${ALL_SNAPS[$i]}"
          rm -rf "''${ALL_SNAPS[$i]}"
        done
      fi

      COUNT="$(find "''${SNAPSHOTS_DIR}" -mindepth 1 -maxdepth 1 -type d ! -name '.in-progress-*' | wc -l)"
      echo "[$(date -Is)] Paperless backup complete: ''${FINAL_DIR} (total snapshots: ''${COUNT})"
    '';
  };
in
{
  options.mc.paperlessBackup = {
    enable = lib.mkEnableOption "Daily local pull backup of Paperless-ngx from main over WireGuard";

    remoteHost = lib.mkOption {
      type = lib.types.str;
      default = "sileanth@10.200.0.1";
      description = "SSH target hosting Paperless-ngx.";
    };

    remoteExportDir = lib.mkOption {
      type = lib.types.str;
      default = "/data/paperless/export";
      description = "Staging directory on the remote host for paperless-manage document_exporter.";
    };

    backupDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/sileanth/Backups/paperless";
      description = "Local directory where hardlinked Paperless-ngx snapshots are stored.";
    };

    keepSnapshots = lib.mkOption {
      type = lib.types.ints.positive;
      default = 30;
      description = "Number of snapshots to retain locally.";
    };

    schedule = lib.mkOption {
      type = lib.types.str;
      default = "daily";
      description = "Systemd OnCalendar schedule for the backup timer.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ backupScript ];

    systemd.user.services.paperless-backup = {
      description = "Pull Paperless-ngx backup from ${cfg.remoteHost}";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${backupScript}/bin/paperless-pull-backup";
        Nice = 10;
        IOSchedulingClass = "idle";
      };
    };

    systemd.user.timers.paperless-backup = {
      description = "Scheduled local pull backup of Paperless-ngx";
      wantedBy = [ "timers.target" ];

      timerConfig = {
        OnCalendar = cfg.schedule;
        RandomizedDelaySec = "15m";
        Persistent = true;
        Unit = "paperless-backup.service";
      };
    };
  };
}
