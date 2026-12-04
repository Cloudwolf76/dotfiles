#!/usr/bin/bash
# Post-hook for the "obsidian" user template: copy the rendered snippet into
# every vault (searched like the community template does: $HOME, 4 levels) as
# snippets/noctalia.css and make sure it is enabled in appearance.json.
set -euo pipefail
src="$HOME/.cache/noctalia/obsidian.css"
find "$HOME" -maxdepth 4 -name .obsidian -type d 2>/dev/null | sort -u | while read -r dir; do
    mkdir -p "$dir/snippets"
    cp "$src" "$dir/snippets/noctalia.css"
    python3 - "$dir/appearance.json" <<'PY' || true
import json, os, sys
p = sys.argv[1]
data = json.load(open(p)) if os.path.exists(p) else {}
s = data.setdefault("enabledCssSnippets", [])
if "noctalia" not in s:
    s.append("noctalia")
    with open(p, "w") as f:
        json.dump(data, f, indent=2); f.write("\n")
PY
done
