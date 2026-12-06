{ self, deploy-rs }:

{
  deploy.nodes.realme = {
    hostname = "127.0.0.1";
    sshUser = "deploy";
    remoteBuild = true;

    sshOpts = [
      "-p"
      "2222"
      "-J"
      "bastion@gateway.adjika.dev"
      "-o"
      "HostKeyAlias=realme"
      "-o"
      "StrictHostKeyChecking=yes"
    ];

    profiles.system = {
      user = "root";
      path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.realme;
    };
  };

  packages.x86_64-linux.deploy-rs = deploy-rs.packages.x86_64-linux.default;

  checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;
}
