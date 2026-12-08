{ config, ... }:

{
  sops.secrets."vaultwarden/admin-token" = { };

  sops.templates."vaultwarden.env" = {
    content = ''
      ADMIN_TOKEN=${config.sops.placeholder."vaultwarden/admin-token"}
    '';

    restartUnits = [ "vaultwarden.service" ];
  };

  services.vaultwarden = {
    enable = true;
    dbBackend = "postgresql";
    configurePostgres = true;

    environmentFile = config.sops.templates."vaultwarden.env".path;

    config = {
      DOMAIN = "https://warden.adjika.dev";
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;
      SIGNUPS_ALLOWED = false;
      SHOW_PASSWORD_HINT = false;
    };
  };
}
