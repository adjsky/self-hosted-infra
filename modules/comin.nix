{
  users.groups.comin = { };

  services.comin = {
    enable = true;

    remotes = [
      {
        name = "origin";
        url = "https://github.com/adjsky/self-hosted-infra.git";
        poller.period = 600;
      }
    ];

    grpc = {
      unix_socket_group = "comin";
      unix_socket_mode = "0770";
    };

    exporter.listen_address = "127.0.0.1";
  };
}
