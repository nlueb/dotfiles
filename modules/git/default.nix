{
  dotfiles,
  lib,
  pkgs,
  ...
}:
let
  gitIdentities = builtins.concatMap (
    {
      host,
      name,
      email,
      signingKey,
    }:
    let
      contents = {
        user = { inherit name email signingKey; };
      };
    in
    [
      {
        condition = "hasconfig:remote.*.url:ssh://git@${host}/**";
        inherit contents;
      }
      {
        condition = "hasconfig:remote.*.url:git@${host}:*/**";
        inherit contents;
      }
    ]
  );
in
{
  imports = [ ./delta.nix ];

  home.packages = [
    pkgs.tuicr

    (pkgs.writeShellApplication {
      name = "clone";
      runtimeInputs = [ pkgs.git ];
      text = builtins.readFile ./clone.sh;
    })

    (pkgs.writeShellApplication {
      name = "gw-impl";
      runtimeInputs = [
        pkgs.git
        pkgs.fzf
      ];
      text = builtins.readFile ./gw-impl.sh;
    })

    (pkgs.writeShellApplication {
      name = "cdd-impl";
      runtimeInputs = [
        pkgs.git
        pkgs.fzf
        pkgs.fd
      ];
      text = builtins.readFile ./cdd-impl.sh;
    })
  ];

  programs.zsh = {
    shellAliases = {
      ga = "git add";
      gc = "git commit";
      gs = "git status";
      cdr = ''cd "$(git rev-parse --show-toplevel)"'';
    };

    initContent = lib.mkAfter ''
      source "${dotfiles}/modules/git/functions.zsh"
    '';
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };

  programs.git = {
    enable = true;

    settings = {
      core.editor = "nvim";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rerere.enabled = true;
      commit.verbose = true;
    };

    lfs.enable = true;

    signing = {
      format = "ssh";
      signByDefault = true;
    };

    includes = gitIdentities [
      {
        host = "github.com";
        name = "nlueb";
        email = "9465658+nlueb@users.noreply.github.com";
        signingKey = "~/.ssh/github.pub";
      }
      {
        host = "gist.github.com";
        name = "nlueb";
        email = "9465658+nlueb@users.noreply.github.com";
        signingKey = "~/.ssh/github.pub";
      }
      {
        host = "codeberg.org";
        name = "nlueb";
        email = "nlueb@noreply.codeberg.org";
        signingKey = "~/.ssh/codeberg.pub";
      }
    ];
  };
}
