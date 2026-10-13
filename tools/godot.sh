#!/usr/bin/env bash
# Ruft Godot 4.7.2 auf, egal wo wir gerade laufen. Argumente gehen unverändert durch,
# ausgeführt wird aus game/ heraus:
#
#   bash tools/godot.sh --headless --check-only --script scripts/main.gd
#   timeout 60 bash tools/godot.sh --headless --quit-after 300
#
# Lokal (Windows, Git Bash) wird die Binary aus CLAUDE.md genommen. In der Cloud gibt es
# sie nicht: Dort wird die Linux-Version aus den offiziellen Godot-Releases auf GitHub
# geladen und unter ~/.cache/godot abgelegt. Ausprobiert am 2026-10-14 in einer
# Cloud-Sitzung: Download, Import, --check-only und --quit-after laufen dort.
#
# Danach stellt das Skript project.godot und export_presets.cfg selbst zurück — Godot
# schreibt beide bei jedem Start um (Fallstrick in CLAUDE.md). Ein autonomer Lauf, der das
# vergisst, würde es sonst in jeden Commit mitnehmen.

VERSION="4.7.2"
wurzel="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
windows_bin="/c/Tools/Godot/Godot_v${VERSION}-stable_win64.exe"
linux_dir="$HOME/.cache/godot"
linux_bin="$linux_dir/Godot_v${VERSION}-stable_linux.x86_64"

if [ -n "$GODOT_BIN" ]; then
    bin="$GODOT_BIN"
elif [ -x "$windows_bin" ]; then
    bin="$windows_bin"
else
    if [ ! -x "$linux_bin" ]; then
        echo "godot.sh: lade Godot ${VERSION} für Linux …" >&2
        mkdir -p "$linux_dir"
        url="https://github.com/godotengine/godot-builds/releases/download/${VERSION}-stable/Godot_v${VERSION}-stable_linux.x86_64.zip"
        curl -fsSL --max-time 300 -o "$linux_dir/godot.zip" "$url" \
            && unzip -oq "$linux_dir/godot.zip" -d "$linux_dir" \
            && rm -f "$linux_dir/godot.zip" \
            && chmod +x "$linux_bin" \
            || { echo "godot.sh: Download fehlgeschlagen ($url)" >&2; exit 90; }
    fi
    bin="$linux_bin"
fi

cd "$wurzel/game" || exit 91

# Frischer Checkout: Ohne Import kennt Godot die Assets nicht, und --check-only meldet
# dann Fehler, die keine sind. Lokal existiert .godot/ längst, dort passiert hier nichts.
if [ ! -d .godot/imported ]; then
    echo "godot.sh: erster Start, importiere Assets …" >&2
    timeout 600 "$bin" --headless --import >/dev/null 2>&1
fi

"$bin" "$@"
rc=$?
git -C "$wurzel" checkout -- game/project.godot game/export_presets.cfg 2>/dev/null
exit $rc
