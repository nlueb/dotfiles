{
  lib,
  link,
  pkgs,
  ...
}:
{
  home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.ghostty;
  xdg.configFile.ghostty.source = link "modules/ghostty/config";
}
