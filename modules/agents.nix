{ pkgs, ... }:
{
  imports = [ ./agent-draw ];

  home.packages = with pkgs; [
    claude-code
    codex
    antigravity-cli
  ];
}
