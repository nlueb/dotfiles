import base64
import fcntl
from functools import lru_cache
import json
import os
import select
import struct
import subprocess
import sys
import termios
import tty
import unicodedata

import library
from render import png

CELL = (13, 28)
FLOAT_FRACTION = 0.85
ARROWS = {b"A": "up", b"B": "down", b"C": "right", b"D": "left"}
VIM_KEYS = {"h": "left", "j": "down", "k": "up", "l": "right"}


def open_float(mode, tab_id, *, options=()):
    session = os.environ.get("ZELLIJ_SESSION_NAME")
    if not session:
        raise ValueError("No Zellij session. Use --png or --svg for a standalone drawing.")
    action = ["zellij", "--session", session, "action"]
    tabs = json.loads(subprocess.check_output(
        action + ["list-tabs", "--state", "--dimensions", "--json"], text=True
    ))
    targets = [tab for tab in tabs if (tab["active"] if tab_id is None else tab["tab_id"] == tab_id)]
    if len(targets) != 1:
        raise ValueError("Cannot identify one target tab. Specify --tab-id.")
    tab = targets[0]
    cols, rows = tab["viewport_columns"], tab["viewport_rows"]
    width = round(cols * FLOAT_FRACTION)
    height = round(rows * FLOAT_FRACTION)
    subprocess.run(action + [
        "new-pane", "--floating", "--tab-id", str(tab["tab_id"]),
        "--width", str(width), "--height", str(height),
        "--x", str((cols - width) // 2), "--y", str((rows - height) // 2),
        "--name", "Draw  ·  q close", "--close-on-exit", "--",
        os.environ["DRAW_EXECUTABLE"], "--display", mode, *options,
    ], check=True)


def key():
    char = os.read(0, 1)
    if char == b"\x1b":
        if select.select([0], [], [], 0.06)[0] and os.read(0, 1) in (b"[", b"O"):
            return ARROWS.get(os.read(0, 1), "")
        return "escape"
    if char in (b"", b"\x04"):
        return "quit"
    if char in (b"\x7f", b"\x08"):
        return "backspace"
    if char in (b"\r", b"\n"):
        return "enter"
    while len(char) < 4:
        try:
            return char.decode()
        except UnicodeDecodeError:
            if not select.select([0], [], [], 0.06)[0]:
                return ""
            char += os.read(0, 1)
    return char.decode(errors="replace")


def clip(text, width):
    used = 0
    for i, char in enumerate(text):
        used += 2 if unicodedata.east_asian_width(char) in "WF" else 1
        if used > width:
            return text[:max(0, i - 1)] + "…"
    return text


def line(x, y, width, text, style="37"):
    text = clip("".join(c if c.isprintable() else " " for c in text), width)
    sys.stdout.write(f"\033[{y};{x}H\033[{width}X\033[{style}m{text}\033[0m")


@lru_cache(maxsize=16)
def raster(path, data, zoom):
    svg = data if data is not None else path.read_bytes()
    return base64.b64encode(png(svg, zoom)).decode("ascii")


class Screen:
    def __init__(self):
        self.ids = []
        self.content = None

    def clear(self):
        for number in self.ids:
            sys.stdout.write(f"\033_Ga=d,d=I,i={number},q=2;\033\\")
        self.ids.clear()
        self.content = None
        sys.stdout.write("\033[2J\033[H")

    def start(self):
        rows, cols, w, h = struct.unpack("HHHH", fcntl.ioctl(1, termios.TIOCGWINSZ, bytes(8)))
        self.cw, self.ch = (w / cols, h / rows) if w and h else CELL
        self.rows, self.cols = rows, cols - 1

    def changed(self, view, items):
        content = (view, self.cols, self.rows, self.cw, self.ch, tuple(item.name for item in items))
        if self.content == content:
            return False
        self.clear()
        self.content = content
        return True

    def read_key(self):
        while not select.select([0], [], [], 0.4)[0]:
            size = os.get_terminal_size()
            if (size.columns, size.lines) != (self.cols + 1, self.rows):
                return "resize"
        return key()

    def image(self, item, x, y, cols, rows, *, thumbnail=False):
        scale = min(cols * self.cw / item.width, rows * self.ch / item.height)
        if thumbnail:
            scale = min(1, scale)
        data = raster(item.path, item.data, scale)
        x += max(0, int((cols - item.width * scale / self.cw) / 2))
        y += max(0, int((rows - item.height * scale / self.ch) / 2))
        number = os.getpid() * 32 + len(self.ids)
        self.ids.append(number)
        sys.stdout.write(f"\033[{y};{x}H")
        for i in range(0, len(data), 4096):
            header = f"a=T,f=100,i={number},q=2,C=1," if i == 0 else ""
            more = int(i + 4096 < len(data))
            sys.stdout.write(f"\033_G{header}m={more};{data[i:i+4096]}\033\\")

    def gallery(self, items, index, title, query, editing):
        cols, rows = self.cols, self.rows
        columns = min(3, max(1, cols // 26))
        bands = min(3, max(1, (rows - 5) // 9))
        page = columns * bands
        width, height = cols // columns, (rows - 5) // bands
        start = index // page * page
        visible = items[start:start + page]
        redraw = self.changed("gallery", visible)
        search = f"/ {query}" + ("▏" if editing else "")
        line(2, 1, cols - 2, f"{title}   {index + 1 if items else 0}/{len(items)}    {search}", "1;96")
        for pos, item in enumerate(visible):
            x = pos % columns * width + 1
            y = pos // columns * height + 3
            selected = start + pos == index
            if redraw:
                try:
                    self.image(item, x + 1, y, width - 2, height - 3, thumbnail=True)
                except (OSError, subprocess.CalledProcessError):
                    line(x + 1, y, width - 2, "Preview unavailable", "91")
            line(x + 1, y + height - 3, width - 2,
                 ("▶ " if selected else "") + item.meta.title, "1;93" if selected else "1;37")
            line(x + 1, y + height - 2, width - 2, " · ".join(item.meta.tags), "36")
        if items:
            meta = items[index].meta
            detail = "   ".join(filter(None, (meta.created[:10], meta.project, meta.description)))
            line(2, rows - 1, cols - 2, detail)
        else:
            line(2, 4, cols - 2, "No matches" if query else "No drawings yet", "90")
        help_text = "Type to filter   Enter accept   Esc clear" if editing else (
            "hjkl or arrows move   Enter open   / search   q close"
        )
        line(2, rows, cols - 2, help_text, "96")
        return columns

    def full(self, item, index, count, status):
        redraw = self.changed("full", [item])
        line(2, 1, self.cols - 2, f"{index + 1}/{count}   {item.meta.title}", "1;96")
        if redraw:
            try:
                self.image(item, 1, 2, self.cols, self.rows - 3)
            except (OSError, subprocess.CalledProcessError) as error:
                line(2, 3, self.cols - 2, f"Could not render: {error}", "91")
        info = " · ".join(filter(None, (item.meta.project, *item.meta.tags)))
        line(2, self.rows - 1, self.cols - 2, status or info, "93" if status else "36")
        line(2, self.rows, self.cols - 2, "hjkl or arrows browse   s save   Esc gallery   q close", "96")


def interact(screen, items, title, gallery, query, pending):
    matches = library.rank(items, query)
    index, editing, status = 0, False, ""
    while True:
        screen.start()
        columns = 1
        if screen.cols < 20 or screen.rows < 10:
            screen.clear()
            line(1, 1, screen.cols, "Enlarge pane or q")
        elif gallery:
            columns = screen.gallery(matches, index, title, query, editing)
        else:
            screen.full(matches[index], index, len(matches), status)
        sys.stdout.flush()
        if pending and screen.ids and not gallery and index == 0:
            try:
                library.remember(items[0])
            except OSError as error:
                status = f"History unavailable: {error}"
                pending = False
                continue
            pending = False

        pressed = screen.read_key()
        status = ""
        if pressed == "quit":
            return
        if editing:
            if pressed == "enter":
                editing = False
            elif pressed == "escape":
                query, editing = "", False
            elif pressed == "backspace":
                query = query[:-1]
            elif len(pressed) == 1 and pressed.isprintable():
                query += pressed
            matches, index = library.rank(items, query), 0
            continue

        pressed = VIM_KEYS.get(pressed, pressed)
        if pressed == "q":
            return
        elif pressed in ARROWS.values() and matches:
            stride = {"left": -1, "right": 1, "up": -columns, "down": columns}
            index = max(0, min(len(matches) - 1, index + stride[pressed]))
        elif pressed == "/" and gallery:
            editing = True
        elif pressed == "escape":
            if gallery:
                query, matches, index = "", items, 0
            gallery = True
        elif pressed == "enter" and gallery and matches:
            gallery = False
        elif pressed == "s" and not gallery:
            try:
                path = library.save(matches[index])
                status = f"Saved SVG + PNG   {path.stem}"
            except (OSError, subprocess.CalledProcessError) as error:
                status = f"Save failed: {error}"


def display(mode, query, private):
    pending = mode not in ("saved", "history", "last")
    if pending:
        items = [library.receive(mode)]
        if not private:
            items.extend(library.catalog(library.HISTORY, keep=True)[:library.LIMIT - 1])
    else:
        items = library.catalog(library.SAVED if mode == "saved" else library.HISTORY, keep=mode != "saved")
    title = "Saved drawings" if mode == "saved" else "Recent drawings"
    if private:
        title = "Private drawing"
    gallery = mode in ("saved", "history") or not items
    previous = termios.tcgetattr(0)
    screen = Screen()
    try:
        tty.setcbreak(0)
        sys.stdout.write("\033[?1049h\033[?25l")
        interact(screen, items, title, gallery, query, pending and not private)
    except KeyboardInterrupt:
        pass
    finally:
        termios.tcsetattr(0, termios.TCSADRAIN, previous)
        screen.clear()
        print("\033[?25h\033[?1049l", end="", flush=True)
