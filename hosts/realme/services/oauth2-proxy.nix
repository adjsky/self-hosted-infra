{ config, ... }:

{
  sops.secrets = {
    "oauth2-proxy/client-id" = { };
    "oauth2-proxy/client-secret" = { };
    "oauth2-proxy/cookie-secret" = { };
  };

  sops.templates."oauth2-proxy.env" = {
    content = ''
      OAUTH2_PROXY_CLIENT_ID=${config.sops.placeholder."oauth2-proxy/client-id"}
      OAUTH2_PROXY_CLIENT_SECRET=${config.sops.placeholder."oauth2-proxy/client-secret"}
      OAUTH2_PROXY_COOKIE_SECRET=${config.sops.placeholder."oauth2-proxy/cookie-secret"}
    '';
    restartUnits = [ "oauth2-proxy.service" ];
  };

  services.oauth2-proxy = {
    enable = true;
    provider = "github";
    scope = "user:email read:org";
    keyFile = config.sops.templates."oauth2-proxy.env".path;

    httpAddress = "127.0.0.1:4180";
    reverseProxy = true;
    trustedProxyIP = [ "127.0.0.1/32" ];
    redirectURL = "https://auth.adjika.dev/oauth2/callback";
    upstream = [ "static://202" ];
    passBasicAuth = false;

    email.domains = [ "*" ];

    cookie = {
      name = "__Secure-sso";
      domain = "adjika.dev";
      secure = true;
      httpOnly = true;
      expire = "12h";
    };

    extraConfig = {
      github-user = [ "adjsky" ];
      whitelist-domain = [
        "gatus.adjika.dev"
        "warden.adjika.dev"
      ];
      cookie-samesite = "lax";
      skip-provider-button = true;
      pass-user-headers = false;
    };
  };
}
