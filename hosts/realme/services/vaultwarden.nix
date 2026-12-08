{ config, ... }:

{
  sops.secrets."vaultwarden/admin-token" = { };

  sops.templates."vaultwarden.env" = {
    content = ''
      ADMIN_TOKEN=${config.sops.placeholder."vaultwarden/admin-token"}
    '';

    restartUnits = [ "vaultwarden.service" ];
  };

  systemd.tmpfiles.rules = [
    "d /srv/appdata/vaultwarden 0700 vaultwarden vaultwarden -"
  ];

  systemd.services.vaultwarden.serviceConfig.ReadWritePaths = [
    "/srv/appdata/vaultwarden"
  ];

  services.vaultwarden = {
    enable = true;
    dbBackend = "postgresql";
    configurePostgres = true;

    environmentFile = config.sops.templates."vaultwarden.env".path;

    config = {
      DOMAIN = "https://warden.adjika.dev";
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8101;
      SIGNUPS_ALLOWED = false;
      SHOW_PASSWORD_HINT = false;
      DATA_FOLDER = "/srv/appdata/vaultwarden";
    };
  };
}
