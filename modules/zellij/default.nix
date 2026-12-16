{ link, pkgs, ... }:
{
  home.packages = [ pkgs.zellij ];
  xdg.configFile.zellij.source = link "modules/zellij/config";
}
