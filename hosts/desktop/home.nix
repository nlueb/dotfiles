{
  config,
  dotfiles,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules
    ../../modules/desktop-apps.nix
    ../../modules/gaming
    ../../modules/niri
  ];

  home.username = "nils";
  home.homeDirectory = "/home/nils";
  home.stateVersion = "25.11";

  systemd.user.startServices = "suggest";
  systemd.user.sessionVariables.SSH_AUTH_SOCK = config.home.sessionVariables.SSH_AUTH_SOCK;

  home.packages = with pkgs; [
    wootility
    dnsutils # dig, nslookup
    netcat-openbsd # nc
    whois
    usbutils
    iw
    vulkan-tools

    shader-slang
    bubblewrap
  ];

  programs.zsh.shellAliases.nixrs = "sudo nixos-rebuild switch --flake ${dotfiles}#nixos && source /etc/zshrc";

  programs.git.settings = {
    init.defaultBranch = "main";
    pull.rebase = true;
  };
}
