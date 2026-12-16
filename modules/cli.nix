{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bat
    btop
    chafa
    curl
    eza
    fastfetch
    fd
    graphviz
    heh
    jq
    nix-du
    nix-tree
    ouch
    ripgrep
    scc
    unzip
  ];
}
