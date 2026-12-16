{ dotfiles, ... }:
{
  imports = [
    ../../modules
    ../../modules/colima.nix
  ];

  home.stateVersion = "25.11";

  programs.zsh.shellAliases.nixrs = "sudo darwin-rebuild switch --flake ${dotfiles}#macbook && source /etc/zshrc";
}
