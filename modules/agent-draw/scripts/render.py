import difflib
from functools import cache
import json
import math
import os
from pathlib import Path
import re
import subprocess
import unicodedata
import xml.etree.ElementTree as ET

SVG = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG)
ET.register_namespace("xlink", "http://www.w3.org/1999/xlink")
TEXT = "#b4bccb"
LINE = "#9aa2b2"
COLORS = ("#61afef", "#cb6cfe", "#56d6d6", "#c3e88d", "#e0c285", "#f78787")
ALIASES = {"pane": "layout", "server": "hard-drives", "chip": "cpu", "box": "cube"}


@cache
def phosphor():
    from fontTools.ttLib import TTFont

    font = TTFont(Path(__file__).parent / "icons" / "phosphor_fill.ttf")
    chars = {glyph: chr(code) for code, glyph in font.getBestCmap().items()}
    names = {}
    for lookup in font["GSUB"].table.LookupList.Lookup:
        for table in lookup.SubTable:
            for first, ligatures in table.ligatures.items():
                for ligature in ligatures:
                    name = "".join(chars[g] for g in [first, *ligature.Component])
                    names[name.removesuffix("-fill")] = ligature.LigGlyph
    names.update({alias: names[target] for alias, target in ALIASES.items()})
    return font.getGlyphSet(), names


@cache
def icon_path(name):
    from fontTools.pens.svgPathPen import SVGPathPen

    glyphs, names = phosphor()
    if name not in names:
        matches = difflib.get_close_matches(name, names)
        hint = f"Try {', '.join(matches)}." if matches else "Use --icons to search."
        raise ValueError(f"Unknown icon {name!r}. {hint}")
    pen = SVGPathPen(glyphs)
    glyphs[names[name]].draw(pen)
    return pen.getCommands()


def expand_icon(element):
    attrs = element.attrib
    name = attrs.pop("name")
    x, y = float(attrs.pop("x", 0)), float(attrs.pop("y", 0))
    scale = float(attrs.pop("size", 96)) / 1024
    element.tag = "g"
    ET.SubElement(element, "path", d=icon_path(name), transform=(
        f"translate({x} {y}) scale({scale} {-scale}) translate(-512 -448)"
    ))


def canvas(width, height):
    root = ET.Element("svg", xmlns=SVG, width=str(math.ceil(width)), height=str(math.ceil(height)),
                      fill=TEXT, **{"font-family": "Maple Mono", "text-anchor": "middle"})
    ET.SubElement(root, "rect", width="100%", height="100%", fill="black")
    return root


def label(root, x, y, text, color=TEXT, size=19):
    ET.SubElement(root, "text", x=str(x), y=str(y + size * 0.34), fill=color, **{
        "font-size": str(size), "font-weight": "bold" if size == 27 else "normal",
    }).text = text


def stroke(root, path, color=LINE, width=2):
    ET.SubElement(root, "path", d=path, fill="none", stroke=color, **{
        "stroke-width": str(width), "stroke-linejoin": "round", "stroke-linecap": "round",
    })


def node(root, x, y, item, index):
    title, symbol, *caption = item
    color = COLORS[index % len(COLORS)]
    if isinstance(symbol, list):
        group = ET.SubElement(root, "g", transform=f"translate({x} {y})")
        for path in symbol:
            if len(path) < 4 or len(path) % 2:
                raise ValueError("A polyline needs at least two x,y pairs")
            stroke(group, "M" + " ".join(str(float(p)) for p in path), color, 3)
    else:
        ET.SubElement(root, "icon", x=str(x), y=str(y), name=symbol, fill=color)
    label(root, x, y + 76, title, color, 27)
    if caption:
        label(root, x, y + 116, caption[0])


def text_width(text, size=19):
    cells = sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in text)
    return cells * 0.6 * size


def node_width(item):
    title, _, *caption = item
    return max(120, text_width(title, 27), text_width(caption[0]) if caption else 0) + 24


def row(nodes, links):
    if len(links) != len(nodes) - 1:
        raise ValueError("Provide one link label per gap")
    widths = [node_width(item) for item in nodes]
    positions = [max(96, widths[0] / 2 + 12)]
    for i, text in enumerate(links):
        gap = max(300, (widths[i] + widths[i + 1]) / 2 + 36, text_width(text) + 152)
        positions.append(positions[-1] + gap)
    height = 238 if any(len(n) > 2 for n in nodes) else 198
    root = canvas(positions[-1] + max(96, widths[-1] / 2 + 12), height)
    for i, (x, item) in enumerate(zip(positions, nodes)):
        node(root, x, 76, item, i)
        if i:
            left, right = positions[i - 1] + 63, x - 64
            label(root, (left + right) / 2, 56, links[i - 1])
            stroke(root, f"M{left} 82 H{right} m-10 -8 l10 8 -10 8")
    return root


def graph(nodes, edges, direction):
    if direction not in ("LR", "TB"):
        raise ValueError("Use LR or TB for direction")
    height = 184 if any(len(n) > 2 for n in nodes) else 144
    dot = [
        "digraph {",
        f"rankdir={direction}; nodesep=0.5; ranksep=0.9;",
        f'node [shape=box fixedsize=true label="" height={height / 72}];',
        'edge [fontname="Maple Mono" fontsize=19 arrowsize=1.2];',
    ]
    for i, item in enumerate(nodes):
        dot.append(f"n{i} [width={node_width(item) / 72}];")
    for start, end, *text in edges:
        if any(type(idx) is not int or not 0 <= idx < len(nodes) for idx in (start, end)):
            raise ValueError("Edge references an unknown node")
        if text and (len(text) != 1 or not isinstance(text[0], str)):
            raise ValueError("Expected one optional string label per edge")
        title = json.dumps(text[0] if text else "", ensure_ascii=False)
        dot.append(f"n{start} -> n{end} [label={title}];")
    layout = json.loads(subprocess.check_output(
        ["dot", "-Tjson"], input="\n".join(dot + ["}"]), text=True
    ))
    _, _, width, top = map(float, layout["bb"].split(","))
    root = canvas(width + 56, top + 56)

    def point(pair):
        x, y = map(float, pair)
        return x + 28, top - y + 28

    for edge in layout.get("edges", []):
        for op in edge.get("_draw_", []):
            if op["op"] == "b":
                points = [f"{x},{y}" for x, y in map(point, op["points"])]
                stroke(root, f"M{points[0]} C{' '.join(points[1:])}")
        for op in edge.get("_hdraw_", []):
            if op["op"] == "P":
                points = " ".join(f"{x},{y}" for x, y in map(point, op["points"]))
                ET.SubElement(root, "polygon", points=points, fill=LINE)
        if "lp" in edge:
            x, y = point(edge["lp"].split(","))
            label(root, x, y, edge["label"])
    for obj in layout["objects"]:
        i = int(obj["name"][1:])
        x, y = point(obj["pos"].split(","))
        node(root, x, y - height / 2 + 52, nodes[i], i)
    return root


def diagram(spec):
    nodes = spec["nodes"]
    if not nodes:
        raise ValueError("Provide at least one node")
    for item in nodes:
        if not isinstance(item, list) or len(item) not in (2, 3):
            raise ValueError("Expected [title, icon, optional caption] per node")
        if not isinstance(item[1], (str, list)):
            raise ValueError("Expected an icon name or a list of polylines")
    if "edges" in spec:
        if "links" in spec:
            raise ValueError("Choose either links or edges")
        return graph(nodes, spec["edges"], spec.get("direction", "LR"))
    return row(nodes, spec.get("links", [""] * (len(nodes) - 1)))


def drawing(source):
    if source.lstrip().startswith("<"):
        if "<!DOCTYPE" in source:
            raise ValueError("Use inline SVG without a DOCTYPE")
        root = ET.fromstring(source)
        if root.tag == "svg":
            root.set("xmlns", SVG)
        elif root.tag != f"{{{SVG}}}svg":
            raise ValueError("Expected an SVG root element")
        root.attrib.setdefault("font-family", "Maple Mono")
        root.attrib.setdefault("fill", TEXT)
    else:
        root = diagram(json.loads(source))

    for element in root.iter():
        tag = element.tag.rsplit("}", 1)[-1]
        if tag in ("script", "foreignObject"):
            raise ValueError(f"Unsupported SVG element: {tag}")
        if tag == "icon":
            expand_icon(element)
        for key, value in element.attrib.items():
            attr = key.rsplit("}", 1)[-1].lower()
            if attr.startswith("on"):
                raise ValueError("SVG event handlers are unsupported")
            if attr == "href" and not value.strip().startswith("#"):
                raise ValueError("Use only local fragment references in SVG")

    if "viewBox" in root.attrib:
        _, _, vw, vh = map(float, re.split(r"[\s,]+", root.get("viewBox").strip()))
        if not (vw > 0 and vh > 0):
            raise ValueError("Expected a positive viewBox size")
        root.attrib.setdefault("width", str(vw))
        root.attrib.setdefault("height", str(vh))
    dimensions(root)
    return root


def dimensions(root):
    if "width" not in root.attrib or "height" not in root.attrib:
        raise ValueError("Provide width and height in pixels or a viewBox")
    width, height = (float(root.get(k).removesuffix("px")) for k in ("width", "height"))
    if not (1 <= width and 1 <= height and width * height <= 5_000_000):
        raise ValueError("Expected a positive canvas up to 5 million pixels")
    return width, height


def png(svg, scale=1):
    return subprocess.check_output([
        "resvg", "--resources-dir", Path(__file__).parent,
        "--skip-system-fonts", "--use-fonts-dir", os.environ["DRAW_FONT_DIR"],
        "--font-family", "Maple Mono", "--monospace-family", "Maple Mono",
        "--zoom", str(scale), "-", "-c",
    ], input=svg)
