{ pkgs, ... }:
{
  home.packages = with pkgs; [
    atuin
    bat
    btop
    chafa
    curl
    eza
    fastfetch
    fd
    fzf
    graphviz
    heh
    jq
    nix-du
    nix-tree
    ripgrep
    scc
    unzip
  ];
}
