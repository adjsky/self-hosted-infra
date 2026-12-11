# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix

    ./services/ssh.nix
    ./services/frp.nix
    ./services/caddy.nix
    ./services/oauth2-proxy.nix
    ./services/gatus.nix
    ./services/postgres.nix
    ./services/vaultwarden.nix
    ./services/anchor.nix
    ./services/jodi.nix
    ./services/backup.nix

    ../../modules/ssh.nix
    ../../modules/laptop.nix
    ../../modules/sops.nix
    ../../modules/deploy.nix
    ../../modules/maintenance.nix
    ../../modules/podman.nix
    ../../modules/postgres.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "realme";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";

  users.users.adjika = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  sops.defaultSopsFile = ../../secrets/realme.yaml;

  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    wget
    btop
  ];

  systemd.tmpfiles.rules = [
    "d /srv/appdata 0711 root root -"
  ];

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
}
