{ pkgs, ... }:

{
  imports = [
    ../../nix.nix
  ];

  wsl = {
    enable = true;
    defaultUser = "halucineight";
  };

  security.sudo.wheelNeedsPassword = true;

  networking.hostName = "wsl";

  time.timeZone = "Etc/UTC";

  system.stateVersion = "25.05";

  environment.systemPackages = with pkgs; [
    git
    vim
    curl
  ];
}
