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

awk -v daten="$DATEN" -v stand="$STAND" '
  { gsub(/__DATEN__/, daten); gsub(/__STAND__/, stand); print }
' "$VORLAGE" > "$ZIEL"

OFFEN="$(grep -c '^- \[ \]' "$QUELLE" || true)"
ARBEIT="$(grep -c '^- \[~\]' "$QUELLE" || true)"
FERTIG="$(grep -c '^- \[x\]' "$QUELLE" || true)"
echo "docs/aufgaben.html geschrieben - $OFFEN offen, $ARBEIT in Arbeit, $FERTIG erledigt (Stand $STAND)"
