{ pkgs, ... }:
{
  home.packages = [ pkgs.docker ];

  services.colima = {
    enable = true;
    profiles.default.settings = {
      cpu = 2;
      memory = 4;
    };
  };
}
