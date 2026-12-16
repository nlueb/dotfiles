{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.neovim
    pkgs.tree-sitter
  ];
}
