{ pkgs, ... }:
let
  theme =
    if pkgs.stdenv.hostPlatform.isDarwin then
      {
        name = "dobri-next";
        decoration = "#22272f";
        accent = "#F78C6C";
        lineNumber = "#3a404b";
        plus = "#A6E22E";
        plusBackground = "#1f2a23";
        minusBackground = "#2d1f1d";
        muted = "#8a92a3";
        context = "#5c6370";
      }
    else
      {
        name = "vscode-theme";
        decoration = "#2D2D2D";
        accent = "#f28b25";
        lineNumber = "#373737";
        plus = "#6A9955";
        plusBackground = "#2B2E26";
        minusBackground = "#2E2626";
        muted = "#898989";
        context = "#636369";
      };
in
{
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      features = theme.name;
      ${theme.name} = {
        dark = true;
        light = false;
        true-color = "always";
        side-by-side = false;
        syntax-theme = "none";
        commit-decoration-style = ''"${theme.decoration}" ol'';
        commit-style = ''"${theme.accent}" bold'';
        file-decoration-style = "omit";
        file-style = ''bold "${theme.accent}"'';
        hunk-header-style = "omit";
        line-numbers = true;
        line-numbers-left-format = "{nm:^4} ┆";
        line-numbers-left-style = ''"${theme.lineNumber}"'';
        line-numbers-right-format = "{np:^4} │ ";
        line-numbers-right-style = ''"${theme.lineNumber}"'';
        line-numbers-minus-style = ''"#F44747"'';
        line-numbers-plus-style = ''"${theme.plus}"'';
        minus-emph-style = ''"#F44747" bold "${theme.minusBackground}"'';
        minus-non-emph-style = ''"${theme.muted}" "${theme.minusBackground}"'';
        minus-style = ''"${theme.muted}" "${theme.minusBackground}"'';
        plus-emph-style = ''"${theme.plus}" bold "${theme.plusBackground}"'';
        plus-non-emph-style = ''"${theme.muted}" "${theme.plusBackground}"'';
        plus-style = ''"${theme.muted}" "${theme.plusBackground}"'';
        zero-style = ''"${theme.context}"'';
      };
    };
  };
}
