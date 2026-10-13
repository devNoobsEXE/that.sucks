#!/usr/bin/env bash
# Baut den Spiel-Branch für die Ergebnisse der autonomen Läufe neu:
# claude/auto-testsammlung = main + alle offenen claude/auto-*-Branches.
#
# Das ist die Regel aus CLAUDE.md („Zum Spielen gehört EIN Branch, auf dem alles
# zusammenliegt"), angewandt auf die Automatik. Du checkst diesen einen Branch aus, startest
# das Spiel und siehst alles, was seit dem letzten Mal liegen geblieben ist.
#
# Der Branch ist NICHT zum Mergen da. Gemergt werden die Einzel-Branches, und zwar von dir.
# Lässt sich ein Branch nicht konfliktfrei dazunehmen, bleibt er draußen und wird genannt.
#
# Ausgabe: je Branch eine Zeile „drin" / „KONFLIKT", danach das Ergebnis des Headless-Laufs.

set -u
wurzel="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$wurzel" || exit 1
sammel="claude/auto-testsammlung"

# Genug Geschichte holen, damit sich die Branches gegen main mergen lassen. Ein flacher
# Klon (Tiefe 1) kennt keinen gemeinsamen Vorfahren, und der Merge bricht ab.
git fetch --quiet --depth=500 origin main '+refs/heads/claude/auto-*:refs/remotes/origin/claude/auto-*' || exit 2

zweige=$(git for-each-ref --format='%(refname:strip=3)' 'refs/remotes/origin/claude/auto-*' \
         | grep -v "^auto-testsammlung$" | sed 's|^|claude/|')

if [ -z "$zweige" ]; then
    echo "keine offenen claude/auto-*-Branches"
    exit 0
fi

git checkout --quiet -B "$sammel" origin/main || exit 3

for z in $zweige; do
    # Schon in main? Dann ist er gemergt und gehört gelöscht, nicht gesammelt.
    if [ "$(git rev-list --count "origin/main..origin/$z")" = "0" ]; then
        echo "schon in main: $z"
        continue
    fi
    if git merge --quiet --no-edit --no-ff "origin/$z" >/dev/null 2>&1; then
        echo "drin:       $z"
    else
        git merge --abort
        echo "KONFLIKT:   $z (nicht drin)"
    fi
done

echo "--- Headless-Lauf"
if timeout 120 bash tools/godot.sh --headless --quit-after 300 2>&1 | grep -E 'SCRIPT ERROR|Parse Error|Failed to load script' ; then
    echo "FEHLER beim Start — Sammel-Branch nicht pushen, Ursache im Bericht nennen"
    exit 4
fi
echo "startet ohne Skriptfehler"
