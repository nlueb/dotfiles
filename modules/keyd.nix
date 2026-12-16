{ lib, ... }:
{
  services.keyd = {
    enable = true;
    keyboards.mouse = {
      ids = [ "046d:40a9" ];
      settings.main.mouse2 = "layer(control)";
    };
  };
  systemd.services.keyd.wantedBy = lib.mkForce [ ];

  security.sudo.extraRules = [
    {
      users = [ "nils" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/systemctl start keyd";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/systemctl stop keyd";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
