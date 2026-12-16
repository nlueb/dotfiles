{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.zsh-completions ];

  programs.nix-your-shell = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    autocd = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    setOptions = [ "HIST_REDUCE_BLANKS" ];

    history = {
      size = 100000;
      share = true;
      findNoDups = true;
      ignoreAllDups = true;
      saveNoDups = true;
    };

    shellAliases = {
      v = "nvim";
      ls = "eza --icons=auto";
      c = "bat";
      htop = "btop";
      _ = "sudo";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      ctl = "sudo systemctl";
      uctl = "systemctl --user";
    };

    initContent = ''
      ex() {
        local exit_code=0
        ouch d "$@" || exit_code=$?
        local reminder="Next time, use 'ouch d' instead of 'ex'."
        if [[ -t 2 && -z $NO_COLOR ]]; then
          reminder="%B%F{yellow}$reminder%f%b"
        fi
        print -P -u2 -- "$reminder"
        return "$exit_code"
      }
    '';

    localVariables = {
      ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE = 20;
      ZVM_INIT_MODE = "sourcing";
      ZVM_VI_SURROUND_BINDKEY = "s-prefix";
      ZVM_SYSTEM_CLIPBOARD_ENABLED = true;
    };

    plugins = [
      {
        name = "zsh-vi-mode";
        src = pkgs.zsh-vi-mode;
        file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      }
    ];
  };
}
