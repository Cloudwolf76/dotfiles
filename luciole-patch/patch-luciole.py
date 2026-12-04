#!/usr/bin/env python3
"""Local Luciole patch: one translucent background layer instead of two.

With background_opacity < 1 upstream paints the window background
(surface_container_low x opacity) and then each content view again on top
(surface x opacity): file view, preview, archive, disk usage. Those views end
up darker and less see-through than the sidebar/toolbar.

This makes the window background `surface` when translucent and clears the
views' own fill, so the whole window is a single `surface` layer like
Zed/Obsidian/Strata. At opacity 1 nothing changes.

Matches the expressions themselves (not line numbers), so it survives upstream
moving code around. Exits non-zero if an expression is gone: upstream changed
that code, so check whether the double layer still exists before adapting.

Usage: patch-luciole.py <luciole source dir>
"""
import pathlib
import re
import sys

src = pathlib.Path(sys.argv[1])

# Content views: Surface at backgroundOpacity -> clear when translucent.
VIEW = re.compile(
    r"colorSpecFromRole\(ColorRole::Surface, static_cast<float>\(([\w.\->()]+)\.backgroundOpacity\)\)"
)
VIEW_NEW = r"colorSpecFromRole(ColorRole::Surface, \1.backgroundOpacity < 1.0 ? 0.0F : 1.0F) /* local patch: single layer */"

# Window background: SurfaceContainerLow -> Surface when translucent.
WINDOW_OLD = "colorSpecFromRole(ColorRole::SurfaceContainerLow, static_cast<float>(host.backgroundOpacity))"
WINDOW_NEW = (
    "colorSpecFromRole(host.backgroundOpacity < 1.0 ? ColorRole::Surface : ColorRole::SurfaceContainerLow, "
    "static_cast<float>(host.backgroundOpacity)) /* local patch: single layer */"
)

views = 0
for path in sorted((src / "src/app/page").glob("*.cpp")):
    text = path.read_text()
    new, n = VIEW.subn(VIEW_NEW, text)
    if n:
        path.write_text(new)
        views += n
        print(f"patched {n} view fill(s) in {path.relative_to(src)}")

window = src / "src/app/workspace_application.cpp"
text = window.read_text()
windows = text.count(WINDOW_OLD)
window.write_text(text.replace(WINDOW_OLD, WINDOW_NEW))
print(f"patched {windows} window background(s) in {window.relative_to(src)}")

# browser_page.cpp has two fills for the file view (build + settings change).
if views < 2 or windows != 1:
    sys.exit(f"luciole patch: expected >=2 view fills and 1 window background, found {views} and {windows}")
