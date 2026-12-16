{
  dotfiles,
  lib,
  pkgs,
  ...
}:
{
  home.packages = [ pkgs.zinit ];

  programs.nix-your-shell = {
    enable = true;
    enableZshIntegration = true;
  };

  # Refresh the completion target when zinit changes store paths.
  home.file.".local/share/zinit/plugins/_local---zinit/_zinit" =
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux
      {
        source = "${pkgs.zinit}/share/zinit/_zinit";
      };

  programs.zsh = {
    enable = true;
    initContent = ''
      source ${pkgs.zinit}/share/zinit/zinit.zsh
      source "${dotfiles}/modules/zsh/zshrc"
    '';
  };
}
