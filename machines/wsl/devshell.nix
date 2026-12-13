{ lib, pkgs, ... }:

let
  shells = import ../../modules/devshell/shells.nix { inherit lib pkgs; };
in
{
  devShellPackages = lib.concatLists (lib.attrValues shells.shellPackages);
}
