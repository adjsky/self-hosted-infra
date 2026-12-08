{ config, ... }:

{
  sops.secrets."anchor/db-password" = {
    owner = "postgres";
    restartUnits = [ "postgresql-setup.service" ];
  };

  sops.templates."anchor.env" = {
    owner = "containers";
    restartUnits = [ "podman-anchor.service" ];

    content = ''
      PG_PASSWORD=${config.sops.placeholder."anchor/db-password"}
    '';
  };

  services.postgresql = {
    ensureDatabases = [ "anchor" ];

    ensureUsers = [
      {
        name = "anchor";
        ensureDBOwnership = true;
      }
    ];

    passwordFiles.anchor = config.sops.secrets."anchor/db-password".path;
  };

  systemd.tmpfiles.rules = [
    "d /srv/appdata/anchor 0700 containers users -"
  ];

  systemd.services.podman-anchor = {
    after = [ "postgresql-setup.service" ];
    requires = [ "postgresql-setup.service" ];
  };

  virtualisation.oci-containers.containers.anchor = {
    image = "ghcr.io/zhfahim/anchor:0.18.1";
    podman.user = "containers";

    ports = [ "127.0.0.1:8109:3000" ];

    environment = {
      APP_URL = "https://anchor.adjika.dev";
      PG_HOST = "127.0.0.1";
      PG_USER = "anchor";
      PG_DATABASE = "anchor";
    };

    environmentFiles = [
      config.sops.templates."anchor.env".path
    ];

    volumes = [
      "/srv/appdata/anchor:/data"
    ];

    extraOptions = [
      "--network=pasta:-T,5432"
    ];
  };

}
