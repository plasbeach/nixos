# fish (login shell, like CachyOS) + zsh as a backup
{ pkgs, ... }:

{
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_greeting
    '';
    # The handy bits of cachyos-fish-config
    shellAliases = {
      ls = "eza -al --color=always --group-directories-first --icons";
      la = "eza -a --color=always --group-directories-first --icons";
      ll = "eza -l --color=always --group-directories-first --icons";
      lt = "eza -aT --color=always --group-directories-first --icons";
      grep = "grep --color=auto";
      ".." = "cd ..";
      "..." = "cd ../..";
      # NixOS equivalents of the usual pacman habits
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos#beach";
      update = "nix flake update --flake ~/nixos && sudo nixos-rebuild switch --flake ~/nixos#beach";
      cleanup = "sudo nix-collect-garbage --delete-older-than 14d";
    };
    functions = {
      # `!!` expands to the previous command, like bash
      __history_previous_command = ''
        switch (commandline -t)
          case "!"
            commandline -t $history[1]; commandline -f repaint
          case "*"
            commandline -i !
        end
      '';
    };
    plugins = [
      { name = "done"; src = pkgs.fishPlugins.done.src; }
    ];
    shellInitLast = ''
      bind ! __history_previous_command
    '';
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
  };

  programs.eza.enable = true;
  programs.bat.enable = true;
  programs.fzf.enable = true;
  programs.zoxide.enable = true;
}
