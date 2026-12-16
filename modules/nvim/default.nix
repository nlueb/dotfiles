{
  lib,
  link,
  pkgs,
  ...
}:
{
  home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.neovim
    pkgs.tree-sitter
  ];

  home.sessionVariables.EDITOR = "nvim";
  xdg.configFile.nvim.source = link "modules/nvim/config";
}
