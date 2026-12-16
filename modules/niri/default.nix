{ link, pkgs, ... }:
{
  xdg.configFile.niri.source = link "modules/niri/config";
  home.sessionVariables.GTK_USE_PORTAL = "1";

  home.packages = with pkgs; [
    wev
    fuzzel
    swaylock
    playerctl
    orca
    mako
    swaybg
    grim
    slurp
    wl-clipboard
    lxqt.lxqt-policykit
    xwayland-satellite
  ];
}
