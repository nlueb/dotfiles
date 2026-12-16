{ pkgs, ... }:
{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    silent = true;
  };

  home.packages = [
    (pkgs.writeShellApplication {
      name = "envrc";
      runtimeInputs = [
        pkgs.git
        pkgs.direnv
      ];
      text = builtins.readFile ./envrc.sh;
    })
  ];
}
