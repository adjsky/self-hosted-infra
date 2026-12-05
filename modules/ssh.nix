{
  services.openssh = {
    enable = true;
    openFirewall = true;

    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PubkeyAuthentication = true;
      AllowUsers = [ "adjika" ];
    };
  };

  users.users.adjika.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKDsyEqRVll9Dhwgsm4VXuiaXQXUD3l/Ju7k2MNcEVjg igorlfmartins@mail.ru"
  ];
}
