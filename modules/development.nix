{ pkgs, ... }:
{
  home.packages = with pkgs; [
    openssl
    nodejs
    python3
    go
    clang
    clang-tools
    shellcheck
    luajit
    luarocks

    cmake
    just
    ninja

    nixfmt
    stylua
    shfmt

    lua-language-server
    nixd
    gopls
    bash-language-server
  ];
}
