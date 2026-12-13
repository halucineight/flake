{
  config,
  pkgs,
  lib,
  dotfiles,
  gruvboxTmux,
  ...
}:

{
  home.stateVersion = "25.11";

  home.enableNixpkgsReleaseCheck = false;

  programs.home-manager.enable = true;

  #for one-off stuff
  home.file.".config/nixpkgs/config.nix".text = ''
    {
      allowUnfree = true;
    }
  '';

  home.packages = with pkgs; [
    tmux
    neovim
    yazi
    fastfetch
    ripgrep
    htop
    tree
    gcc
    gnumake42
    libgcc
    tree-sitter
    lua-language-server
    stylua
    nixd
    nixfmt
    vscode-langservers-extracted
    rust-analyzer
    elixir-ls
    github-cli
    nodejs_latest
    dotnet-aspnetcore_10
    dotnet-runtime_10
    dotnet-sdk_10
  ];

  home.file.".config/tmux/tmux.conf".source = "${dotfiles}/tmux/.config/tmux/tmux.conf";
  home.file.".config/tmux/plugins/tmux-gruvbox".source = "${gruvboxTmux}";

  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/nvim/.config/nvim";

  home.file.".config/yazi".source = "${dotfiles}/yazi/.config/yazi";

  home.file.".config/fastfetch".source = "${dotfiles}/fastfetch/.config/fastfetch";

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.zsh = {
    enable = true;

    enableCompletion = true;
    autosuggestion.enable = true;

    sessionVariables = {
      EDITOR = "nvim";
    };

    initContent = lib.mkAfter ''
      if command -v tmux > /dev/null && [[ -z "$TMUX" ]] && [[ -o interactive ]]; then
        exec tmux new-session -A -s main
      fi
    '';

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
        "sudo"
        "command-not-found"
      ];
    };

    plugins = [
      {
        name = "zsh-autosuggestions";
        src = pkgs.zsh-autosuggestions;
        file = "share/zsh-autosuggestions/zsh-autosuggestions.zsh";
      }
      {
        name = "zsh-completions";
        src = pkgs.zsh-completions;
        file = "share/zsh-completions/zsh-completions.plugin.zsh";
      }
    ];
  };
}
