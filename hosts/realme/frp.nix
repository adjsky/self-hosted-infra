{ config, ... }:

let
  common = {
    serverAddr = "gateway.adjika.dev";
    serverPort = 7000;

    auth = {
      method = "token";
      tokenSource = {
        type = "file";
        file.path = "{{ .Envs.CREDENTIALS_DIRECTORY }}/frp-token";
      };
    };

    transport.tls.enable = true;
  };
  credential = "frp-token:${config.sops.secrets."frp/token".path}";
in
{
  sops.secrets."frp/token" = {
    mode = "0400";
    restartUnits = [
      "frp-ssh.service"
      "frp-web.service"
    ];
  };

  services.frp.instances = {
    ssh = {
      enable = true;
      role = "client";

      settings = common // {
        proxies = [
          {
            name = "ssh";
            type = "tcp";
            localIP = "127.0.0.1";
            localPort = 22;
            remotePort = 2222;
          }
        ];
      };
    };

    web = {
      enable = true;
      role = "client";

      settings = common // {
        proxies = [
          {
            name = "http";
            type = "http";
            localIP = "127.0.0.1";
            localPort = 80;
            customDomains = builtins.attrNames config.services.caddy.virtualHosts;
          }
          {
            name = "https";
            type = "https";
            localIP = "127.0.0.1";
            localPort = 443;
            customDomains = builtins.attrNames config.services.caddy.virtualHosts;
            transport.proxyProtocolVersion = "v2";
          }
        ];
      };
    };
  };

  systemd.services = {
    frp-ssh.serviceConfig.LoadCredential = credential;
    frp-web.serviceConfig.LoadCredential = credential;
  };
}
