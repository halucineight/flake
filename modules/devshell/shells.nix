{
  lib,
  pkgs ? null,
  localConfig ? { },
  ...
}:

let
  cfg = localConfig.modules or { };

  shellPackages = {
    elixir = with pkgs; [
      elixir
      erlang
      tailwindcss_4
      esbuild
      rebar3
      inotify-tools
      pgcli
      elixir-ls
      tailwindcss-language-server
    ];

    rust = with pkgs; [
      cargo
      clippy
      rust-analyzer
      rustc
      rustfmt
      mdbook
      rustup
      probe-rs-tools
      cargo-generate
    ];

    dotnet = with pkgs; [
      dotnet-sdk_10
      dotnet-aspnetcore_10
      dotnet-runtime_10
    ];

    nodejs = with pkgs; [
      nodejs
      pnpm
    ];
  };

  mkShell = name: pkgs.mkShell { packages = shellPackages.${name}; };
in
{
  module = {
    options = {
      modules.enableElixirDevShell = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Elixir devshell";
      };
      modules.enableRustDevShell = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Rust devshell";
      };
      modules.enableDotNetDevShell = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable dotnet devshell";
      };
      modules.enableNodejsDevShell = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Nodejs devshell";
      };
    };
  };

  devShells =
    { }
    // lib.optionalAttrs cfg.enableElixirDevShell {
      elixir = mkShell "elixir";
    }
    // lib.optionalAttrs cfg.enableRustDevShell {
      rust = mkShell "rust";
    }
    // lib.optionalAttrs cfg.enableDotNetDevShell {
      dotnet = mkShell "dotnet";
    }
    // lib.optionalAttrs cfg.enableNodejsDevShell {
      nodejs = mkShell "nodejs";
    };

  allDevShells = lib.mapAttrs (_name: packages: pkgs.mkShell { packages = packages; }) shellPackages;

  inherit shellPackages;
}
