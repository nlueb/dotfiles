{ link, pkgs, ... }:
{
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  xdg.configFile."starship.toml".source = link "modules/starship/starship.toml";

  home.packages = [
    (pkgs.writeShellApplication {
      name = "print-working-git-project";
      runtimeInputs = [ pkgs.git ];
      text = builtins.readFile ./scripts/print-working-git-project.sh;
    })

    (pkgs.writeShellApplication {
      name = "print-working-git-subdir";
      runtimeInputs = [ pkgs.git ];
      text = builtins.readFile ./scripts/print-working-git-subdir.sh;
    })

    (pkgs.writeShellApplication {
      name = "print-working-directory";
      text = builtins.readFile ./scripts/print-working-directory.sh;
    })
  ];
}
