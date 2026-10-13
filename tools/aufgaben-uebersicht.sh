#!/usr/bin/env bash
# Baut docs/aufgaben.html aus docs/TASKS.md.
#
# docs/TASKS.md bleibt die einzige Quelle (siehe CLAUDE.md, "Wo was steht"). Diese Übersicht
# ist nur eine Ansicht darauf: zum Überfliegen, Filtern und Aufklappen, ohne 750 Zeilen
# Markdown scrollen zu müssen. Sie wird NICHT von Hand bearbeitet - wer etwas ändern will,
# ändert TASKS.md und lässt dieses Skript neu laufen.
#
# Warum der Umweg über ein Skript statt einer HTML-Datei, die TASKS.md selbst nachlädt:
# Eine lokal per Doppelklick geöffnete Seite (file://) darf keine Nachbardatei lesen, das
# unterbinden alle Browser. Der Inhalt muss also mit in die Datei - als Base64, damit weder
# Umlaute noch Anführungszeichen noch Backslashes im Markdown etwas kaputtmachen können.
# Base64 besteht nur aus A-Z a-z 0-9 + / = und ist damit auch für awk gsub() ungefährlich
# (kein & und kein Backslash, die dort Sonderbedeutung hätten).
#
# Aufruf, von überall aus:
#   bash tools/aufgaben-uebersicht.sh

set -euo pipefail

WURZEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QUELLE="$WURZEL/docs/TASKS.md"
VORLAGE="$WURZEL/tools/aufgaben-vorlage.html"
ZIEL="$WURZEL/docs/aufgaben.html"

for datei in "$QUELLE" "$VORLAGE"; do
  if [ ! -f "$datei" ]; then
    echo "Fehlt: $datei" >&2
    exit 1
  fi
done

DATEN="$(base64 -w0 "$QUELLE")"
STAND="$(date '+%d.%m.%Y, %H:%M')"

# Branchliste: je Branch der Abstand zu main in beide Richtungen. "vor" = eigene Commits, die
# noch nicht in main sind (das ist die Zahl, die zaehlt), "hinter" = wie weit der Branch
# hinterherhinkt. Getrennt durch | statt Leerzeichen, weil Branchnamen keine Pipes enthalten.
BRANCHES="$(
  git -C "$WURZEL" for-each-ref --format='%(refname:short)' refs/heads 2>/dev/null | while read -r b; do
    [ -z "$b" ] && continue
    vor="$(git -C "$WURZEL" rev-list --count "main..$b" 2>/dev/null || echo 0)"
    hinter="$(git -C "$WURZEL" rev-list --count "$b..main" 2>/dev/null || echo 0)"
    letzte="$(git -C "$WURZEL" log -1 --date=short --format='%ad' "$b" 2>/dev/null)"
    betreff="$(git -C "$WURZEL" log -1 --format='%s' "$b" 2>/dev/null)"
    printf '%s|%s|%s|%s|%s\n' "$b" "$vor" "$hinter" "$letzte" "$betreff"
  done | base64 -w0
)"

# Verlauf als rohe Commit-Liste MIT Elternschaft (%P) - die Seite zeichnet den Graphen daraus
# selbst als SVG. Bewusst NICHT git log --graph: Dessen ASCII-Spalte laesst sich nicht in
# Linien uebersetzen, ohne sie vorher wieder zu zerlegen. Mit Hash und Eltern liegt der echte
# Graph vor, und die Spurverteilung passiert dort, wo auch gezeichnet wird.
# Trennzeichen U+00A7, weil Commit-Betreffs alles andere enthalten koennen.
VERLAUF="$(
  git -C "$WURZEL" log --all --date=short --date-order -n 160 \
    --pretty=format:'%H§%h§%P§%ad§%D§%an§%s' 2>/dev/null | base64 -w0
)"

awk -v daten="$DATEN" -v stand="$STAND" -v branches="$BRANCHES" -v verlauf="$VERLAUF" '
  {
    gsub(/__DATEN__/, daten); gsub(/__STAND__/, stand)
    gsub(/__BRANCHES__/, branches); gsub(/__VERLAUF__/, verlauf)
    print
  }
' "$VORLAGE" > "$ZIEL"

OFFEN="$(grep -c '^- \[ \]' "$QUELLE" || true)"
ARBEIT="$(grep -c '^- \[~\]' "$QUELLE" || true)"
FERTIG="$(grep -c '^- \[x\]' "$QUELLE" || true)"
echo "docs/aufgaben.html geschrieben - $OFFEN offen, $ARBEIT in Arbeit, $FERTIG erledigt (Stand $STAND)"
