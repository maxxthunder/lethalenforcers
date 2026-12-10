# Stories

Short write-ups of the bigger finds, published beside the codes page. Each is one static HTML file sharing
`story.css` (layout and both themes) and `story.js` (the light/dark button).

## Adding one

1. **Copy an existing story** (for example `le2-arcade-ending.html`) to `<topic>.html`. Keep the `<head>` as it is
   apart from the title and description, including the one-line theme script before `story.css`.
2. **Write it from the notes.** Every claim comes from `docs/` at the same strength: ✓ (seen in an emulator) or
   ○ (read from the code). No new findings appear first in a story. The `meta` line links to the notes heading it
   comes from.
3. **Pictures** are `../../docs/images/<name>.webp` with `width`, `height` and real `alt` text (open the picture
   and describe it). Add a new picture as PNG to `docs/images/`, then run `python tools/webp.py` for the WebP.
4. **Footer** version matches the top of `CHANGELOG.md`.
5. **Link it** from:
   - `index.html` here (a `.card`);
   - the Stories row near the top of `tools/codes.html`;
   - `STORY` in `tools/codes.html`, which maps a card's title to the story, for each card it explains.
6. **Check:** `python tools/check_site.py`. It checks pictures, links between the pages, links to headings in the
   notes and the footer version.

## Links and the published site

Write links for the repo layout: `../codes.html`, `index.html`, `../../docs/images/`. When CI publishes the site,
the codes page becomes `index.html` and pictures move to `img/`, and the pages job rewrites those paths with `sed`
(`.github/workflows/checks.yml`). A new kind of local link needs a rewrite there too.
