{ lib, pkgs, ... }:
let
  gitHost =
    host: key:
    {
      identityFile = "~/.ssh/${key}.pub";
      identitiesOnly = true;
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      hostname = host;
      user = "git";
    };
in
{
  home.sessionVariables.SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "config.local" ];
    settings = {
      "*".identityAgent = "~/.bitwarden-ssh-agent.sock";
      "github.com" = gitHost "github.com" "github";
      "codeberg.org" = gitHost "codeberg.org" "codeberg";
    };
  };
}
