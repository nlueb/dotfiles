import argparse
import subprocess
import sys
import xml.etree.ElementTree as ET

import library
import render
import viewer


def arguments():
    parser = argparse.ArgumentParser(
        prog="agent-draw",
        description="Render a diagram or SVG, or revisit drawings in Zellij.",
    )
    output = parser.add_mutually_exclusive_group()
    output.add_argument("--float", action="store_true", help="Open a Zellij float")
    output.add_argument("--png", action="store_true", help="Write PNG to stdout")
    output.add_argument("--svg", action="store_true", help="Write prepared SVG to stdout (default)")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--icons", nargs="*", metavar="TERM", help="List icons matching any term")
    mode.add_argument("--last", action="store_true", help="Reopen the latest drawing or export it")
    mode.add_argument("--history", action="store_true", help="Browse the last 10 drawings in Zellij")
    mode.add_argument("--browse", action="store_true", help="Browse saved drawings in Zellij")
    mode.add_argument("--display", help=argparse.SUPPRESS)
    parser.add_argument("--search", metavar="QUERY", help="Rank saved drawings or filter a gallery")
    parser.add_argument("--no-history", action="store_true", help="Keep a new float out of history")
    parser.add_argument("--tab-id", type=int, help="Target a specific Zellij tab")
    parser.add_argument("--title", "--name", help="Drawing title and suggested filename")
    parser.add_argument("--tags", default="", help="Comma-separated topics")
    parser.add_argument("--description", default="", help="Short searchable description")
    parser.add_argument("drawing", nargs="?", help="JSON diagram or inline SVG (defaults to stdin)")
    args = parser.parse_args()
    if args.display:
        return args
    if args.no_history and not args.float:
        parser.error("--no-history requires --float")
    if args.search is not None and (args.last or args.icons is not None):
        parser.error("Use --search alone or with --browse or --history")
    if args.browse or args.history or args.search is not None or args.icons is not None:
        if args.drawing is not None or args.png or args.svg:
            parser.error("Library and icon commands do not take a drawing or export format")
    if args.last and args.drawing is not None:
        parser.error("--last does not take a drawing")
    return args


def main():
    args = arguments()
    if args.display:
        viewer.display(args.display, args.search or "", args.no_history)
        return
    if args.icons is not None:
        _, names = render.phosphor()
        for name in sorted(names):
            if not args.icons or any(term.lower() in name for term in args.icons):
                print(name)
        return
    if args.history or args.browse or (args.search is not None and args.float):
        mode = "history" if args.history else "saved"
        options = [f"--search={args.search}"] if args.search else []
        viewer.open_float(mode, args.tab_id, options=options)
        return
    if args.search is not None:
        for item in library.rank(library.catalog(library.SAVED), args.search):
            meta = item.meta
            print(f"{meta.title}  [{', '.join(meta.tags)}]  {meta.project}  {meta.created[:10]}")
            if meta.description:
                print(f"  {meta.description}")
            print(f"  {item.path}")
        return
    if args.last:
        if not (args.svg or args.png):
            viewer.open_float("last", args.tab_id)
            return
        items = library.catalog(library.HISTORY)
        if not items:
            raise ValueError("No recent drawings")
        svg = items[0].svg()
    else:
        source = args.drawing if args.drawing is not None else sys.stdin.read()
        root = render.drawing(source)
        if args.float or args.title or args.tags or args.description:
            library.annotate(root, args.title, args.tags, args.description)
        svg = ET.tostring(root, encoding="utf-8")
        if args.float:
            path = library.stage(svg)
            try:
                options = ["--no-history"] if args.no_history else []
                viewer.open_float(path.name, args.tab_id, options=options)
            except BaseException:
                path.unlink(missing_ok=True)
                raise
            return
    sys.stdout.buffer.write(render.png(svg) if args.png else svg)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, TypeError, ET.ParseError, OSError, subprocess.CalledProcessError) as error:
        sys.exit(f"agent-draw: {error}")
