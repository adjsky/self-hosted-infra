{
  config,
  lib,
  pkgs,
  ...
}:

{
  sops.secrets = {
    "backup/restic-password" = { };
    "backup/rclone-config" = { };
  };

  services.postgresqlBackup = {
    enable = true;
    startAt = "03:00";
    compression = "none";
  };

  services.restic.backups = lib.genAttrs [ "yandex" "mega" ] (remote: {
    repository = "rclone:${remote}:backups/realme";
    passwordFile = config.sops.secrets."backup/restic-password".path;
    rcloneConfigFile = "/var/lib/rclone/${remote}.conf";

    initialize = true;
    timerConfig = null;

    paths = [
      "/srv/appdata"
      "/var/backup/postgresql/all.sql"
    ];

    extraOptions = [
      "rclone.program=${lib.getExe pkgs.rclone}"
    ];

    backupPrepareCommand = ''
      set -e
      install -d -m 0700 /var/lib/rclone

      if [ ! -f /var/lib/rclone/${remote}.conf ]; then
        install -m 0600 \
          ${config.sops.secrets."backup/rclone-config".path} \
          /var/lib/rclone/${remote}.conf
      fi
    '';

    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 6"
    ];
  });

  systemd.services.postgresqlBackup.unitConfig.OnSuccess = [
    "restic-backups-yandex.service"
    "restic-backups-mega.service"
  ];

  systemd.timers.postgresqlBackup.timerConfig.Persistent = true;
}
