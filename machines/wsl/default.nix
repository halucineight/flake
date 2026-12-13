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

  programs.zsh.enable = true;
  users.users.halucineight.shell = pkgs.zsh;

  programs.nh = {
    enable = true;
    flake = "/home/halucineight/flake";
  };

  time.timeZone = "Etc/UTC";

  system.stateVersion = "25.05";

  environment.systemPackages = with pkgs; [
    git
    vim
    curl
  ];
}
