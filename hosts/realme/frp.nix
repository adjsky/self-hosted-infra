{ config, ... }:

let
  network = import ../../lib/network.nix;
  domains = [
    "jodi.adjika.dev"
    "warden.adjika.dev"
    "anchor.adjika.dev"
  ];
in
{
  sops.secrets."frp/token" = {
    mode = "0400";
    restartUnits = [ "frp-realme.service" ];
  };

  systemd.services.frp-realme.serviceConfig.LoadCredential = [
    "frp-token:${config.sops.secrets."frp/token".path}"
  ];

  services.frp.instances.realme = {
    enable = true;
    role = "client";

    settings = {
      serverAddr = network.vps.host;
      serverPort = network.vps.frpPort;

      auth = {
        method = "token";

        tokenSource = {
          type = "file";
          file.path = "{{ .Envs.CREDENTIALS_DIRECTORY }}/frp-token";
        };
      };

      transport.tls.enable = true;

      log = {
        to = "console";
        level = "info";
      };

      proxies = [
        {
          name = "realme-ssh";
          type = "tcp";
          localIP = "127.0.0.1";
          localPort = 22;
          remotePort = 2222;
        }
        {
          name = "realme-http";
          type = "http";
          localIP = "127.0.0.1";
          localPort = 80;
          customDomains = domains;
        }
        {
          name = "realme-https";
          type = "https";
          localIP = "127.0.0.1";
          localPort = 443;
          customDomains = domains;
        }
      ];
    };
  };
}
