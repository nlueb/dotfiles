{ config, ... }:
let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
in
{
  imports = [
    ./agents.nix
    ./cli.nix
    ./development.nix
    ./direnv
    ./fonts.nix
    ./ghostty
    ./git
    ./nvim
    ./ssh
    ./starship
    ./zellij
    ./zsh
  ];

  _module.args = {
    inherit dotfiles;
    link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
  };

  programs.home-manager.enable = true;
}
