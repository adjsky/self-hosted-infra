{ pkgs, ... }:

{
  services.caddy = {
    enable = true;

    package = pkgs.caddy.withPlugins {
      plugins = [ "github.com/mholt/caddy-ratelimit@v0.0.0-20260612195517-5625512f24f6" ];
      hash = "sha256-c0iwT2dPXQWdZ6iQDnj3SvA13ihv6mBrQViLj90eovE=";
    };

    globalConfig = ''
      order rate_limit before forward_auth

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

    extraConfig = ''
      (github_auth) {
        forward_auth 127.0.0.1:4180 {
          uri /oauth2/auth

          @login status 401

          handle_response @login {
            redir https://auth.adjika.dev/oauth2/start?rd=https://{host}{%uri} 302
          }
        }
      }
    '';

    virtualHosts."auth.adjika.dev" = {
      logFormat = "format console";

      extraConfig = ''
        encode

        rate_limit {
          zone auth {
            key {remote_host}
            events 60
            window 1m
          }
        }

        header {
          Strict-Transport-Security "max-age=31536000"
          X-Robots-Tag "noindex, nofollow"
          X-Content-Type-Options "nosniff"
          -Server
        }

        @login path / /oauth2

        redir @login /oauth2/sign_in?rd=/oauth2/userinfo 302

        handle /oauth2/* {
          reverse_proxy 127.0.0.1:4180 {
            header_up X-Real-IP {remote_host}
          }
        }

        handle {
          respond 404
        }
      '';
    };

    virtualHosts."gatus.adjika.dev" = {
      logFormat = "format console";

      extraConfig = ''
        encode

        header {
          Strict-Transport-Security "max-age=31536000"
          X-Robots-Tag "noindex, nofollow"
          X-Content-Type-Options "nosniff"
          -Server
        }

        rate_limit {
          zone gatus {
            key {remote_host}
            events 120
            window 1m
          }
        }

        import github_auth

        reverse_proxy 127.0.0.1:8103
      '';
    };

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

        @admin path /admin /admin/*

        route @admin {
          import github_auth
        }

        reverse_proxy 127.0.0.1:8101 {
          header_up X-Real-IP {remote_host}
        }
      '';
    };

    virtualHosts."jodi.adjika.dev" = {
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
