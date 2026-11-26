{
  lib,
  dotfiles,
  gruvshell,
  gruvboxTmux,
  ...
}:

let
  mkHomeUser = name: {
    imports = [
      ./common.nix
      ./gtk.nix
    ];

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings."*" = {
        AddKeysToAgent = "yes";
        ForwardAgent = "no";
      };
      extraConfig = ''
        Host halupie
          HostName 192.168.29.123
          User piman

        Host desktop
          HostName 192.168.29.176
          User halucineight
          ProxyJump halupie
      '';
    };
  };
in
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    extraSpecialArgs = {
      inherit dotfiles gruvshell gruvboxTmux;
    };

    users = lib.genAttrs [ "halucineight" "playground" ] mkHomeUser;
  };
}
