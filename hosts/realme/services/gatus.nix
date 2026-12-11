{ config, pkgs, ... }:

let
  gatusConfig = (pkgs.formats.yaml { }).generate "gatus.yaml" {
    web = {
      address = "0.0.0.0";
      port = 8080;
    };

    storage = {
      type = "postgres";
      path = "postgres://gatus:\${GATUS_DB_PASSWORD}@127.0.0.1:5432/gatus?sslmode=disable";
    };

    alerting.telegram = {
      token = "\${TELEGRAM_BOT_TOKEN}";
      id = "\${TELEGRAM_CHAT_ID}";
      client.proxy-url = "\${TELEGRAM_PROXY_URL}";
      default-alert = {
        failure-threshold = 3;
        success-threshold = 2;
        send-on-resolved = true;
      };
    };

    endpoints = [
      {
        name = "Website";
        url = "https://adjika.dev";
        conditions = [
          "[STATUS] == 200"
          "[CERTIFICATE_EXPIRATION] > 336h"
        ];
        alerts = [ { type = "telegram"; } ];
      }
      {
        name = "Vaultwarden";
        url = "https://warden.adjika.dev/alive";
        conditions = [
          "[STATUS] == 200"
          "[CERTIFICATE_EXPIRATION] > 336h"
        ];
        alerts = [ { type = "telegram"; } ];
      }
      {
        name = "Jodi";
        url = "https://jodi.adjika.dev/health";
        conditions = [
          "[STATUS] == 200"
          "[CERTIFICATE_EXPIRATION] > 336h"
        ];
        alerts = [ { type = "telegram"; } ];
      }
    ];
  };
in
{
  sops.secrets = {
    "gatus/db-password" = {
      owner = "postgres";
      restartUnits = [ "postgresql-setup.service" ];
    };

    "gatus/tg-bot-token" = { };
    "gatus/tg-chat-id" = { };
    "gatus/tg-proxy-url" = { };
  };

  sops.templates."gatus.env" = {
    owner = "containers";
    restartUnits = [ "podman-gatus.service" ];

    content = ''
      GATUS_DB_PASSWORD=${config.sops.placeholder."gatus/db-password"}
      TELEGRAM_BOT_TOKEN=${config.sops.placeholder."gatus/tg-bot-token"}
      TELEGRAM_CHAT_ID=${config.sops.placeholder."gatus/tg-chat-id"}
      TELEGRAM_PROXY_URL=${config.sops.placeholder."gatus/telegram-proxy-url"}
    '';
  };

  services.postgresql = {
    ensureDatabases = [ "gatus" ];
    ensureUsers = [
      {
        name = "gatus";
        ensureDBOwnership = true;
      }
    ];

    passwordFiles.gatus = config.sops.secrets."gatus/db-password".path;
  };

  systemd.services.podman-gatus = {
    after = [ "postgresql-setup.service" ];
    requires = [ "postgresql-setup.service" ];
  };

  virtualisation.oci-containers.containers.gatus = {
    image = "ghcr.io/twin/gatus:v5.38.0";
    podman.user = "containers";

    ports = [ "127.0.0.1:8103:8080" ];

    environmentFiles = [ config.sops.templates."gatus.env".path ];

    volumes = [ "${gatusConfig}:/config/config.yaml:ro" ];

    extraOptions = [ "--network=pasta:-T,5432" ];
  };
}
