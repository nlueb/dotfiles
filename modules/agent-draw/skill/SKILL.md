---
name: draw
description: Draw diagrams and SVG illustrations in Zellij, export SVG or PNG, or find and reopen recent and saved agent drawings.
---

# Draw

Use `agent-draw --float` on PATH to show a drawing. Pass SVG or JSON on stdin or as one literal argument. For each new float supply a short title, comma-separated topic tags and a one-sentence description with useful search terms. The tool records project and creation time automatically.

Only pane commands need the live Zellij session. If sandboxed, request access up front for those calls. The float opens on the active tab of `ZELLIJ_SESSION_NAME` unless given `--tab-id N`. A pane ID such as `terminal_30` indicates launch. Tell the user that `s` saves and `q` closes.

## Preview and export

For complex drawings, inspect a PNG before opening the pane. Temporary SVGs and previews in a private scratch directory or `/tmp` are fine. Clean them up afterwards. Write to the user's workspace only when requested.

`--png` writes PNG to stdout. `--svg` (default) writes SVG with icons expanded to paths. Both work offline and skip history. Without Zellij, show the PNG inline if supported or offer an export.

```sh
agent-draw --png < scene.svg > preview.png
agent-draw --float --title "Spatial Audio" --tags audio,physics,rooms \
  --description "How sound travels through rooms and around obstacles" < scene.svg
```

## Diagrams

Use short labels and actual project names when available. For open-ended project diagrams, focus on one subsystem and inspect only relevant files.

The complete JSON schema is shown in shorthand. `?` marks optional fields or tuple entries. Use SVG for custom styling or a visible diagram title.

```text
{
  nodes:      [[title, icon, caption?], ...],
  links?:     [label, ...],
  edges?:     [[from, to, label?], ...],
  direction?: "LR" | "TB"
}
icon = string | [[x1, y1, x2, y2, ...], ...]
```

Provide at least one node. Titles, captions and labels are strings. Never combine `links` and `edges`.

For a pipeline, omit `edges` to arrange nodes in a row. Omit `links` for unlabeled arrows or supply one label per gap. Use `""` to skip a label.

```sh
agent-draw --float --title "Rescue" --tags space,time --description "A rescue mission enters a wormhole" '{"nodes":[["Signal","broadcast","03:17"],["Liftoff","rocket-launch","03:21"],["Wormhole","spiral","03:26"]],"links":["SOS","Rescue"]}'
```

For branches or cycles, use `edges` with zero-based node indices. Only graphs use `direction`. Choose left-to-right (`LR`, the default) or top-to-bottom (`TB`).

```sh
agent-draw --float --title "API reads" --tags api,cache --description "Where the API reads data on cache misses" '{"direction":"TB","nodes":[["Client","user"],["API","code"],["Cache","cpu"],["Database","database"]],"edges":[[0,1,"GET"],[1,2,"lookup"],[1,3,"miss"]]}'
```

Find Phosphor Fill names offline with `agent-draw --icons rocket planet`. Either term can match. Custom icons use polylines centered at (0,0) within ±40 pixels. Positive x points right and positive y points down. Supply at least two x,y pairs per polyline. Repeat the first point to close it, as in `[[0,-36,36,0,0,36,-36,0,0,-36]]`.

## Freeform SVG

Aim for 960×540 pixels. Full drawings scale up or down to fit a centered 85% float while preserving aspect ratio. Width and height in pixels set the export size, defaulting to the viewBox dimensions. The viewBox sets drawing coordinates. Limit the canvas to 5 million pixels.

Use inline SVG rendered by resvg. Gradients, masks, clipping and dashed strokes work. Use local fragment references only. Omit DOCTYPE, scripts, event handlers and foreignObject. An `<icon>` centers a glyph at x,y with size 96 by default. It becomes a group retaining fill, opacity, transform and stroke.

```sh
agent-draw --float --title "Orbit" --tags space,planet --description "A rocket circles a blue planet" '<svg viewBox="0 0 960 540">
  <rect width="960" height="540" fill="black"/>
  <g transform="rotate(-18 480 270)">
    <ellipse cx="480" cy="270" rx="352" ry="124" fill="none" stroke="#9aa2b2" stroke-dasharray="12 12"/>
    <icon name="planet" x="480" y="270" size="256" fill="#61afef"/>
    <icon name="rocket-launch" x="802" y="218" size="100" fill="#c3e88d"/>
  </g>
</svg>'
```

The default font is Maple Mono. The root fill #b4bccb applies to shapes, icons and text unless overridden. The palette uses #61afef, #cb6cfe, #56d6d6, #c3e88d, #e0c285 and #f78787 on black. SVG backgrounds are transparent unless painted.

## History and saved drawings

New floats keep the last 10 drawings. Use `--float --no-history` to opt out. Stdin passes through a private temporary file, removed on receipt. CLI arguments including metadata can appear in process listings. Avoid secrets.

- `agent-draw --last` reopens the latest drawing. Add `--png` or `--svg` for offline export.
- `agent-draw --history` opens recent thumbnails. `agent-draw --browse` opens permanent saves.
- `agent-draw --search "sound in rooms"` ranks saved files locally by title, tags, project and description. Add `--browse` for a filtered gallery.

Use `hjkl` or the arrow keys to navigate. In a gallery press Enter to open or `/` to filter. In a drawing, `h`/`k` go back and `j`/`l` go forward. Press Esc for the gallery or `s` to save SVG and full-size PNG under `$XDG_STATE_HOME/agent-drawings/saved` (default `~/.local/state/agent-drawings/saved`).
