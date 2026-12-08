{
  services.caddy = {
    enable = true;

    globalConfig = ''
      servers :443 {
        listener_wrappers {
          proxy_protocol {
            allow 127.0.0.1/32
            fallback_policy reject
          }
          tls
        }
      }
    '';

    virtualHosts."adjika.dev" = {
      logFormat = "format console";

      extraConfig = ''
        encode

        root * ${./www/adjika.dev}
        file_server
      '';
    };
  };
}
