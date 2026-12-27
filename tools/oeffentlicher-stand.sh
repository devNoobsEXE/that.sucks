#!/usr/bin/env bash
# Baut aus origin/main eine bereinigte Kopie für das öffentliche Repo. Lädt NICHTS hoch.
#
#   bash tools/oeffentlicher-stand.sh <zielordner>
#
# Warum ein eigenes Repo: In den Commits hier steht eine private Mailadresse, und alte
# Pull Requests halten die Commits auf GitHub auch nach einem Umschreiben erreichbar.
#
# Der Lauf ist wiederholbar: Gleiche Eingabe ergibt gleiche Commit-Hashes. Ein neuer Stand
# schließt deshalb an den alten an und braucht keinen Force-Push. Wer die Ersetzungen
# unten ändert, bricht genau das.
set -euo pipefail

ziel="${1:?Aufruf: bash tools/oeffentlicher-stand.sh <zielordner>}"
wurzel="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
quelle="$(git -C "$wurzel" remote get-url origin)"
[ -e "$ziel" ] && { echo "Gibt es schon: $ziel" >&2; exit 1; }

# Nur main, keine Tags und keine anderen Branches: Was nicht geholt wird, kann auch nicht
# versehentlich mit hochgeladen werden.
git clone -q --single-branch --branch main --no-tags "$quelle" "$ziel"
cd "$ziel"
# Ohne origin kann von hier nichts ins private Repo zurücklaufen.
git remote remove origin

# Ersetzt wird nach NAME, nicht nach Adresse - sonst stünde die private Adresse in diesem
# Skript und damit wieder im öffentlichen Repo.
export FILTER_BRANCH_SQUELCH_WARNING=1
git filter-branch --env-filter '
    oeffentlich="331277050+devNoobsEXE@users.noreply.github.com"
    if [ "$GIT_AUTHOR_NAME" = "devNoobsEXE" ]; then export GIT_AUTHOR_EMAIL="$oeffentlich"; fi
    if [ "$GIT_COMMITTER_NAME" = "devNoobsEXE" ]; then export GIT_COMMITTER_EMAIL="$oeffentlich"; fi
' --msg-filter 'sed "/^Claude-Session:/d"' -- main >/dev/null

# Die alten Commits liegen sonst noch im Ordner.
git for-each-ref --format='%(refname)' refs/original | while read -r ref; do git update-ref -d "$ref"; done
git reflog expire --expire=now --all
git gc -q --prune=now

git config user.name "devNoobsEXE"
git config user.email "331277050+devNoobsEXE@users.noreply.github.com"

# Gegenprobe: Es dürfen nur noreply-Adressen übrig sein.
rest="$(git log --all --format='%ae%n%ce' | sort -u | grep -v -i 'noreply' || true)"
[ -z "$rest" ] || { echo "ABBRUCH, noch private Adressen in der Historie. Nicht hochladen." >&2; exit 2; }
echo "Fertig: $ziel ($(git rev-list --count main) Commits). Nichts hochgeladen."
