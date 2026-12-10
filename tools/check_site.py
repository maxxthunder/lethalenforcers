"""Checks the codes page and stories against the repo, without the ROMs:
- every picture they show is in docs/images as WebP and PNG, and every WebP there has its PNG (python tools/webp.py);
- every compare pair and story link on the codes page points at a real file;
- every sound room clip is in docs/audio;
- every card's, the sound room's and the stories' link names a notes file and a heading that exists (GitHub's anchor rules);
- every story's links to other pages resolve, and its footer has the CHANGELOG's version.

    python tools/check_site.py
"""
import re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOOLS, IMG, DOCS = ROOT / "tools", ROOT / "docs" / "images", ROOT / "docs"
bad = []


def slugs(md):
    """GitHub's heading anchors: lower case, drop everything but letters, digits, _, - and spaces, spaces to -."""
    seen, out = {}, set()
    for h in re.findall(r"^#+ (.+)$", md.read_text(encoding="utf-8"), re.M):
        h = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", h).replace("`", "")
        a = re.sub(r"[^\w\- ]", "", h.lower()).replace(" ", "-")
        n = seen.get(a, 0); seen[a] = n + 1
        out.add(a if n == 0 else f"{a}-{n}")
    return out


page = (TOOLS / "codes.html").read_text(encoding="utf-8")
pics = set(re.findall(r'"([a-z0-9_]+\.png)"', page)) | set(re.findall(r'images/([a-z0-9_]+)\.webp', page))
for p in pics:
    p = re.sub(r"\.(png|webp)$", "", p)
    for ext in (".png", ".webp"):
        if not (IMG / (p + ext)).exists():
            bad.append(f"codes.html: docs/images/{p}{ext} is missing")
for f in IMG.glob("*.png"):
    if not f.with_suffix(".webp").exists():
        bad.append(f"docs/images/{f.name} has no WebP (run python tools/webp.py)")
for f in IMG.glob("*.webp"):
    if not f.with_suffix(".png").exists():
        bad.append(f"docs/images/{f.name} has no PNG")

for a in re.findall(r'src="\.\./docs/audio/([^"]+)"', page):
    if not (ROOT / "docs" / "audio" / a).exists():
        bad.append(f"codes.html: docs/audio/{a} is missing")

cache = {}
stories = "".join(f.read_text(encoding="utf-8") for f in (TOOLS / "stories").glob("*.html"))
for doc in re.findall(r'doc: "([^"]+)"', page) + re.findall(r'blob/main/docs/([^"]+\.md#[^"]+)"', page + stories):
    name, _, anchor = doc.partition("#")
    md = DOCS / name
    if not md.exists():
        bad.append(f"link to {doc}: no docs/{name}")
    elif anchor and anchor not in cache.setdefault(name, slugs(md)):
        bad.append(f"link to {doc}: no such heading in docs/{name}")
for f in re.findall(r'"([a-z0-9-]+\.html)"', page) + re.findall(r'href="(stories/[^"$]*)"', page):
    target = TOOLS / (f if f.startswith("stories/") else "stories/" + f)
    if not (target / "index.html" if f.endswith("/") else target).exists():
        bad.append(f"codes.html: links to {f}, which isn't there")

version = re.search(r"^## ([0-9.]+)", (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"), re.M).group(1)
for st in sorted((TOOLS / "stories").glob("*.html")):
    s = st.read_text(encoding="utf-8")
    for ref in re.findall(r'(?:src|href)="([^"#:]+)[#"]', s):
        if ref.startswith("//"):
            continue
        t = (st.parent / ref).resolve()
        if not (t / "index.html" if ref.endswith("/") else t).exists():
            bad.append(f"stories/{st.name}: {ref} isn't there")
        if ref.endswith(".webp") and not t.with_suffix(".png").exists():
            bad.append(f"stories/{st.name}: {ref} has no PNG")
    if f">v{version}</a>" not in s:
        bad.append(f"stories/{st.name}: footer isn't v{version}")

print("\n".join(bad) or f"{len(pics)} pictures, {len(cache)} notes files and the stories check out")
sys.exit(1 if bad else 0)
