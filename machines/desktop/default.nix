# desktop machine-specific configuration
{
  config,
  pkgs,
  lib,
  ags,
  ...
}:

{

  networking.hostName = "desktop";
  networking.firewall.enable = true;
  networking.firewall = {
    extraInputRules = ''
      ip saddr 192.168.29.123 tcp dport 22 accept
      ip saddr { 192.168.29.54 } tcp dport { 8080, 3001 } accept
    '';
  };
  networking.nftables.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowAgentForwarding = "no";
    };

    extraConfig = ''
      Match localaddress 127.0.0.1,::1
        PasswordAuthentication yes
    '';
  };

  security.pam.services.sshd.unixAuth = lib.mkForce true;
  security.pam.services.sshd.logFailures = true;

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  networking.interfaces.enp12s0 = {
    useDHCP = false;
    wakeOnLan.enable = true;
  };

  imports = [
    ./users.nix
    ./hardware-configuration.nix
    ./nvidia.nix
    ./fstab.nix
    ../../modules/home-manager
    ./services.nix
    ./modules/sniffnet/default.nix
  ];

  environment.systemPackages = import ./packages.nix { inherit pkgs; };

  services.hardware.deepcool-digital-linux = {
    enable = true;
    extraArgs = [
      "--mode"
      "auto"
    ];
  };
  programs.nh = {
    enable = true;
    flake = "path:/home/halucineight/flake";
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

}
