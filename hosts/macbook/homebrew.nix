{
  environment.systemPath = [ "/opt/homebrew/bin" ];
  homebrew = {
    enable = true;
    onActivation.cleanup = "uninstall";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
    brews = [
      "msdf-atlas-gen"
    ];
    casks = [
      "bitwarden"
      "rex-app"
      "claude"
      "steam"
      "signal"
      "spotify"
      "ungoogled-chromium"
    ];
  };
}
