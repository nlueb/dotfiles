{
  link,
  pkgs,
  ...
}:
let
  drawPython = pkgs.python3.withPackages (ps: [ ps.fonttools ]);
  drawSkill = link "modules/agent-draw/skill";
in
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "agent-draw";
      runtimeInputs = [
        pkgs.graphviz
        pkgs.resvg
        pkgs.zellij
      ];
      text = ''
        export DRAW_EXECUTABLE="$0"
        export DRAW_FONT_DIR="${pkgs.maple-mono.truetype}/share/fonts/truetype"
        exec ${drawPython}/bin/python3 -EsB ${./scripts}/draw.py "$@"
      '';
    })
  ];

  home.file.".codex/skills/draw".source = drawSkill;
  home.file.".claude/skills/draw".source = drawSkill;
  home.file.".gemini/antigravity-cli/skills/draw".source = drawSkill;
}
