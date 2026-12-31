#!/bin/bash
# Generates /etc/vim/vimrc from configfiles/vimrc, keeping only Plugin blocks
# whose plugin directory is actually installed under /etc/vim/bundle/.
# Appends /etc/vim/lsp-examples/vimrc.generated when present.

set -xeu

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_VIMRC="${1:-${SCRIPT_DIR}/vimrc}"
OUT_VIMRC="${2:-/etc/vim/vimrc}"
BUNDLE_DIR="${3:-/etc/vim/bundle}"

mkdir -p "$(dirname "$OUT_VIMRC")"

python3 - "$SRC_VIMRC" "$OUT_VIMRC" "$BUNDLE_DIR" <<'PYEOF'
import os
import re
import sys

src, out, bundle_dir = sys.argv[1], sys.argv[2], sys.argv[3]

with open(src, "r", encoding="utf-8") as f:
    lines = f.readlines()

result = []
in_vundle = False
keep_current = True
plugin_re = re.compile(r"^\s*Plugin\s+'([^']+)'")

for line in lines:
    stripped = line.strip()
    if stripped.startswith("call vundle#begin("):
        in_vundle = True
        keep_current = True
        result.append(line)
        continue
    if stripped.startswith("call vundle#end()"):
        in_vundle = False
        keep_current = True
        result.append(line)
        continue

    if in_vundle:
        m = plugin_re.match(line)
        if m:
            name = m.group(1)
            # Some plugins are referenced without .vim suffix (e.g. 'vista' -> 'vista.vim')
            candidates = [name, f"{name}.vim", name.removesuffix(".vim")]
            keep_current = any(
                os.path.isdir(os.path.join(bundle_dir, c)) for c in candidates
            )
        if keep_current:
            result.append(line)
    else:
        result.append(line)

with open(out, "w", encoding="utf-8") as f:
    f.writelines(result)
PYEOF

if [[ -f /etc/vim/lsp-examples/vimrc.generated ]]; then
    cat /etc/vim/lsp-examples/vimrc.generated >>"$OUT_VIMRC"
fi

chmod 777 "$OUT_VIMRC"
