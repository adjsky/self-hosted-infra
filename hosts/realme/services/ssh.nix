{
  services.openssh.settings.AllowUsers = [
    "adjika"
    "deploy"
  ];

  users.users = {
    adjika.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKDsyEqRVll9Dhwgsm4VXuiaXQXUD3l/Ju7k2MNcEVjg igorlfmartins@mail.ru"
    ];

    deploy.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINlebKOk6tNHUVy2wD3B7PMzV7PZBMYNMC/EX2FnEyMv github-actions-realme"
    ];
  };
}
