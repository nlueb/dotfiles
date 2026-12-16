{ config, pkgs, ... }:
{
  home.packages = [ pkgs.taterclient-ddnet ];

  xdg.configFile."openxr/1/active_runtime.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.local/share/Steam/steamapps/common/SteamVR/steamxr_linux64.json";

  programs.mangohud = {
    enable = true;
    settings = {
      hud_no_margin = true;
      hud_compact = true;
      fps = true;
      frametime = true;
      gpu_stats = true;
      gpu_temp = true;
      cpu_stats = true;
      cpu_temp = true;
      ram = true;
      vram = true;
      position = "top-left";
      horizontal = true;
      horizontal_stretch = 0;
      legacy_layout = 0;
      font_size = 14;
      offset_x = 0;
      offset_y = 0;
      round_corners = 0;
      background_alpha = 0;
    };
  };
}
