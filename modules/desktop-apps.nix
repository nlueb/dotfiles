{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    ungoogled-chromium
    firefox
    mullvad-browser
    bitwarden-desktop
    nautilus
    ffmpegthumbnailer # nautilus video thumbnails
    evince # PDF viewer + nautilus PDF thumbnailer
    swayimg
    signal-desktop
    spotify
    discord
    zed-editor
    vlc
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      lib.genAttrs [
        "image/png"
        "image/jpeg"
        "image/gif"
        "image/webp"
        "image/avif"
        "image/heif"
        "image/jxl"
        "image/bmp"
        "image/tiff"
        "image/svg+xml"
      ] (_: "swayimg.desktop")
      // {
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
        "x-scheme-handler/bitwarden" = "bitwarden.desktop";
      };
  };
}
