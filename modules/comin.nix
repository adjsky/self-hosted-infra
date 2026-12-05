{
  services.comin = {
    enable = true;

    remotes = [
      {
        name = "origin";
        url = "https://github.com/adjsky/self-hosted-infra.git";
        poller.period = 600;
      }
    ];

    exporter.listen_address = "127.0.0.1";
  };
}
