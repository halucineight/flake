{ pkgs, lib, ... }:

let
  devshell = import ./devshell.nix { inherit lib pkgs; };
in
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
  users.users.halucineight.linger = true;

  programs.nh = {
    enable = true;
    flake = "/home/halucineight/flake";
  };

  time.timeZone = "Etc/UTC";

  system.stateVersion = "25.05";

  environment.systemPackages =
    with pkgs;
    [
      git
      vim
      curl
    ]
    ++ devshell.devShellPackages;
}
