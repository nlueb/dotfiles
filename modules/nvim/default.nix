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

  home.sessionVariables = {
    EDITOR = "nvim";
    MANPAGER = "nvim +Man!";
  };
  xdg.configFile.nvim.source = link "modules/nvim/config";
}
