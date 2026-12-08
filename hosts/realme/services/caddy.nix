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

        root * ${../www/adjika.dev}
        file_server
      '';
    };

    virtualHosts."warden.adjika.dev" = {
      logFormat = "format console";

      extraConfig = ''
        encode

        header {
          Strict-Transport-Security "max-age=31536000"
          X-Frame-Options "SAMEORIGIN"
          X-Robots-Tag "noindex, nofollow"
          X-Content-Type-Options "nosniff"
          -Server
        }

        reverse_proxy 127.0.0.1:8101 {
          header_up X-Real-IP {remote_host}
        }
      '';
    };

    virtualHosts."jodi-pg.adjika.dev" = {
      logFormat = "format console";

      extraConfig = ''
        encode

        reverse_proxy 127.0.0.1:8102 {
          header_up X-Real-IP {remote_host}
        }
      '';
    };

    virtualHosts."anchor.adjika.dev" = {
      logFormat = "format console";

      extraConfig = ''
        encode

        reverse_proxy 127.0.0.1:8109 {
          header_up X-Real-IP {remote_host}
        }
      '';
    };
  };
}
