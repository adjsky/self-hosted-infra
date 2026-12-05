{
  users.users.deploy = {
    isNormalUser = true;
    hashedPassword = "!";
  };

  nix.settings.trusted-users = [ "deploy" ];

  security.sudo.extraRules = [
    {
      users = [ "deploy" ];
      runAs = "root";

      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
