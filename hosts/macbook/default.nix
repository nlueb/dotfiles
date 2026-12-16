let
  username = "nlueb";
in
{
  imports = [
    ./defaults.nix
    ./homebrew.nix
    ../../modules/ghostty/darwin.nix
    ../../modules/nvim/darwin.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  system.stateVersion = 1;
  system.primaryUser = username;

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
  };
  home-manager.users.${username} = ./home.nix;

  security.pam.services.sudo_local.touchIdAuth = true;
  security.pam.services.sudo_local.reattach = true;
  system.defaults.loginwindow.GuestEnabled = false;
  system.defaults.screensaver.askForPassword = true;
  system.defaults.screensaver.askForPasswordDelay = 0;
  networking.applicationFirewall.enable = true;
  networking.applicationFirewall.enableStealthMode = true;

  system.startup.chime = false;
  system.activationScripts.postActivation.text = ''
    softwareupdate --install-rosetta --agree-to-license || true
  '';

  determinateNix = {
    enable = true;
    customSettings = {
      eval-cores = 0;
      auto-optimise-store = true;
      extra-experimental-features = [ "build-time-fetch-tree" ];
    };
  };
}
