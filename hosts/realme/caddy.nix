{
  services.caddy = {
    enable = true;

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
