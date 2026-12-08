{ config, ... }:

{
  sops.secrets = {
    "jodi/db-password" = {
      owner = "postgres";
      restartUnits = [ "postgresql-setup.service" ];
    };

    "jodi/app-key" = { };
    "jodi/resend-key" = { };
    "jodi/firebase-credentials" = { };
    "jodi/firebase-web-config" = { };
    "jodi/firebase-vapid-key" = { };
  };

  sops.templates."jodi.env" = {
    owner = "containers";
    restartUnits = [ "podman-jodi.service" ];

    content = ''
      DB_PASSWORD=${config.sops.placeholder."jodi/db-password"}
      APP_KEY=${config.sops.placeholder."jodi/app-key"}
      RESEND_KEY=${config.sops.placeholder."jodi/resend-key"}
      FIREBASE_CREDENTIALS=${config.sops.placeholder."jodi/firebase-credentials"}
      FIREBASE_WEB_CONFIG=${config.sops.placeholder."jodi/firebase-web-config"}
      FIREBASE_VAPID_KEY=${config.sops.placeholder."jodi/firebase-vapid-key"}
    '';
  };

  services.postgresql = {
    ensureDatabases = [ "jodi" ];

    ensureUsers = [
      {
        name = "jodi";
        ensureDBOwnership = true;
      }
    ];

    passwordFiles.jodi = config.sops.secrets."jodi/db-password".path;
  };

  systemd.tmpfiles.rules = [
    "d /srv/appdata/jodi 0700 containers users -"
  ];

  systemd.services.podman-jodi = {
    after = [ "postgresql-setup.service" ];
    requires = [ "postgresql-setup.service" ];
  };

  virtualisation.oci-containers.containers.jodi = {
    image = "ghcr.io/adjsky/jodi:0.25.1";
    podman.user = "containers";

    ports = [ "127.0.0.1:8102:8000" ];

    environment = {
      APP_URL_SCHEME = "https";
      APP_URL_HOSTNAME = "jodi-pg.adjika.dev";

      APP_ID = "io.github.adjsky.jodi";
      ASSETLINKS_SHA256_CERT_FINGERPRINTS = "A3:DF:FB:81:15:03:DC:00:75:C1:77:28:79:DF:80:4B:3F:1C:47:39:1C:A7:C2:A1:94:6F:93:13:B9:0C:C9:CB";

      DB_CONNECTION = "pgsql";
      DB_DATABASE = "jodi";
      DB_USERNAME = "jodi";

      MAIL_MAILER = "resend";
      TRUST_PROXIES = "*";
    };

    environmentFiles = [
      config.sops.templates."jodi.env".path
    ];

    volumes = [
      "/srv/appdata/jodi:/var/www/jodi/api/storage/app:U"
    ];

    extraOptions = [
      "--network=pasta:-T,5432"
    ];
  };
}
