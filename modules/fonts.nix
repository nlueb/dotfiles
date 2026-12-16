{ pkgs, ... }:
let
  codicon = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "codicon";
    version = "0.0.46-24";

    src = pkgs.fetchurl {
      url = "https://registry.npmjs.org/@vscode/codicons/-/codicons-${finalAttrs.version}.tgz";
      hash = "sha256-13vy7RUugsS4EojFJxo0gcYVWdGlQWWTdW47D+igK/E=";
    };

    installPhase = ''
      install -Dm444 dist/codicon.ttf "$out/share/fonts/truetype/codicon.ttf"
    '';
  });
in
{
  home.packages = [
    pkgs.maple-mono.truetype
    codicon
    pkgs.nerd-fonts._3270
  ];
}
