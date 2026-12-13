{
  description = "My multi-machine NixOS config";

  inputs = {
    nixpkgs.url = "https://nixos.org/channels/nixos-unstable/nixexprs.tar.xz";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quickshell = {
      # add ?ref=<tag> to track a tag
      url = "github:quickshell-mirror/quickshell";

      # THIS IS IMPORTANT
      # Mismatched system dependencies will lead to crashes and other issues.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dotfiles = {
      url = "github:halucineight/dotfiles";
      flake = false;
    };

    gruvshell = {
      url = "github:halucineight/gruvshell";
      flake = false;
    };
    gruvboxTmux = {
      url = "github:egel/tmux-gruvbox";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      nixos-wsl,
      home-manager,
      quickshell,
      dotfiles,
      gruvshell,
      gruvboxTmux,
      ...
    }:
    let
      system = "x86_64-linux";
      overlays = (import ./overlays/default.nix).nixpkgs.overlays;
      pkgs = import nixpkgs {
        inherit system;
        inherit overlays;
      };

      hasLocalConfig = builtins.pathExists ./local.nix;
      localConfig =
        if hasLocalConfig then
          import ./local.nix {
            config = { };
            lib = nixpkgs.lib;
            inherit pkgs;
          }
        else
          { };
      devShellConfig = import ./modules/devshell/shells.nix {
        lib = nixpkgs.lib;
        inherit pkgs localConfig;
      };
    in
    {
      nixosConfigurations = {
        wsl = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              self
              dotfiles
              gruvboxTmux
              ;
          };
          modules = [
            nixos-wsl.nixosModules.default
            home-manager.nixosModules.home-manager
            ./machines/wsl
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = {
                  inherit dotfiles gruvboxTmux;
                };
                users.halucineight.imports = [ ./machines/wsl/home.nix ];
              };
            }
          ];
        };

        raspberry-pi = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [ ./machines/raspberry-pi ];
        };

        desktop = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              self
              dotfiles
              gruvshell
              gruvboxTmux
              ;
            quickshellFlake = quickshell;
          };
          modules = [
            ./configuration.nix
            ./machines/desktop
            home-manager.nixosModules.home-manager
          ];
        };
        ph315 = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              self
              dotfiles
              gruvshell
              gruvboxTmux
              ;
            quickshellFlake = quickshell;
          };
          modules = [
            disko.nixosModules.disko
            ./configuration.nix
            ./machines/ph315
            home-manager.nixosModules.home-manager
          ];
        };

      };

      devShells.${system} =
        if hasLocalConfig then devShellConfig.devShells else devShellConfig.allDevShells;
    };

}
