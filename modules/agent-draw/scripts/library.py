from dataclasses import asdict, dataclass
from datetime import datetime, timezone
import fcntl
import json
import os
from pathlib import Path
import re
import tempfile
import time
import uuid
import xml.etree.ElementTree as ET

from render import dimensions, png

STATE = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "agent-drawings"
HISTORY = STATE / "history"
SAVED = STATE / "saved"
RUNTIME = Path(os.environ.get("XDG_RUNTIME_DIR") or "/tmp") / f"agent-draw-{os.getuid()}"
LIMIT = 10
META_ID = "agent-draw"
FILE_NAME = re.compile(r"\d{8}-\d{6}-\d{6}-[a-z0-9-]+-[a-f0-9]{8}\.svg")
STOP = set("a an and are for how in is of on or the through to what with".split())


@dataclass(frozen=True)
class Metadata:
    title: str
    tags: list[str]
    description: str
    project: str
    created: str


@dataclass
class Picture:
    name: str
    meta: Metadata
    width: float
    height: float
    path: Path
    data: bytes | None = None

    def svg(self):
        return self.data if self.data is not None else self.path.read_bytes()


def clean(text):
    return " ".join("".join(c if c.isprintable() else " " for c in text).split())


def project():
    cwd = Path.cwd()
    for folder in (cwd, *cwd.parents):
        if (folder / ".git").exists():
            return folder.name
    return cwd.name if cwd != Path.home() else ""


def metadata(element):
    meta = Metadata(**json.loads(element.text))
    if not isinstance(meta.tags, list) or not all(isinstance(s, str) for s in (
        meta.title, meta.description, meta.created, meta.project, *meta.tags
    )):
        raise ValueError("Invalid drawing metadata")
    return meta


def annotate(root, title, tags, description):
    previous = None
    for child in list(root):
        if child.get("id") == META_ID and child.tag.rsplit("}", 1)[-1] == "metadata":
            previous = metadata(child)
            root.remove(child)
    if previous:
        title = title or previous.title
        tags = tags or ",".join(previous.tags)
        description = description or previous.description
    fallback = root.findtext("{*}title") or root.findtext(".//{*}text") or "Drawing"
    meta = Metadata(
        clean(title or fallback) or "Drawing",
        list(dict.fromkeys(clean(t) for t in tags.split(",") if t.strip())),
        clean(description or root.findtext("{*}desc") or ""),
        clean(project()),
        datetime.now(timezone.utc).isoformat(timespec="microseconds"),
    )
    element = ET.Element("metadata", id=META_ID)
    element.text = json.dumps(asdict(meta), ensure_ascii=False)
    root.insert(0, element)


def private_dir(path):
    path.mkdir(mode=0o700, exist_ok=True)
    if path.is_symlink() or path.stat().st_uid != os.getuid():
        raise ValueError(f"Expected a private directory at {path}")
    path.chmod(0o700)


def prepare_state(folder):
    STATE.parent.mkdir(parents=True, exist_ok=True)
    private_dir(STATE)
    private_dir(folder)


def write_file(path, data):
    tmp = tempfile.NamedTemporaryFile(dir=path.parent, delete=False)
    try:
        with tmp:
            tmp.write(data)
        os.replace(tmp.name, path)
    finally:
        Path(tmp.name).unlink(missing_ok=True)


def stage(svg):
    private_dir(RUNTIME)
    for stale in RUNTIME.glob("*.svg"):
        if re.fullmatch(r"[a-f0-9]{32}\.svg", stale.name):
            try:
                if time.time() - stale.lstat().st_mtime > 3600:
                    stale.unlink()
            except FileNotFoundError:
                pass
    path = RUNTIME / f"{uuid.uuid4().hex}.svg"
    write_file(path, svg)
    return path


def receive(name):
    if not re.fullmatch(r"[a-f0-9]{32}\.svg", name):
        raise ValueError("Invalid drawing handoff")
    private_dir(RUNTIME)
    path = RUNTIME / name
    try:
        item = read_picture(path, keep=True)
    finally:
        path.unlink(missing_ok=True)
    slug = re.sub(r"[^a-z0-9]+", "-", item.meta.title.casefold())[:64].strip("-") or "drawing"
    stamp = datetime.fromisoformat(item.meta.created).strftime("%Y%m%d-%H%M%S-%f")
    item.name = f"{stamp}-{slug}-{name[:8]}.svg"
    return item


def read_picture(path, keep=False):
    with path.open("rb") as stream:
        parser = ET.iterparse(stream, events=("start", "end"))
        _, root = next(parser)
        width, height = dimensions(root)
        for event, element in parser:
            if event == "end" and element.get("id") == META_ID and element.tag.endswith("}metadata"):
                meta = metadata(element)
                break
        else:
            raise ValueError("Missing drawing metadata")
        if keep:
            stream.seek(0)
            data = stream.read()
        else:
            data = None
    return Picture(path.name, meta, width, height, path, data)


def catalog(folder, *, keep=False):
    items = []
    for path in sorted(folder.glob("*.svg"), reverse=True):
        if not FILE_NAME.fullmatch(path.name) or path.is_symlink():
            continue
        try:
            items.append(read_picture(path, keep=keep))
        except (OSError, ValueError, TypeError, ET.ParseError, StopIteration):
            continue
    return items


def remember(picture):
    prepare_state(HISTORY)
    with (STATE / ".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        write_file(HISTORY / picture.name, picture.svg())
        items = catalog(HISTORY)
        for item in items[LIMIT:]:
            item.path.unlink(missing_ok=True)


def save(picture):
    prepare_state(SAVED)
    path = SAVED / picture.name
    image = path.with_suffix(".png")
    if not path.exists() or not image.exists():
        svg = picture.svg()
        write_file(image, png(svg))
        write_file(path, svg)
    return path


def rank(items, query):
    def words(text):
        return re.findall(r"[^\W_]+", text.casefold())

    terms = set(words(query))
    if not terms:
        return items
    terms = terms - STOP or terms

    def score(item):
        meta = item.meta
        fields = [(words(text), weight) for text, weight in (
            (meta.title, 5), (" ".join(meta.tags), 4), (meta.project, 3), (meta.description, 2)
        )]
        scores = [
            max((weight * (2 if term == word else 1)
                 for field, weight in fields for word in field
                 if word.startswith(term) or term == word + "s"), default=0)
            for term in terms
        ]
        return sum(bool(s) for s in scores), sum(scores)

    hits = [(score(item), item) for item in items]
    return [item for key, item in sorted(hits, key=lambda hit: hit[0], reverse=True) if key[0]]
