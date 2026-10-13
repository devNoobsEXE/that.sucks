#!/usr/bin/env bash
# PreToolUse-Hook: setzt die Grenzen aus tools/limit-grenzen.conf durch, statt sich darauf zu
# verlassen, dass der Agent sie beachtet.
#
# Wirkt NUR, wenn .claude/autonom.aktiv existiert. Die Datei legt ein autonomer Lauf als
# Erstes an (docs/AUTONOM.md); in normalen Sitzungen fehlt sie, und der Hook tut nichts.
# Sonst würde er dich auch beim eigenen Arbeiten bei 80 % aussperren — gewollt ist nur,
# dass die Automatik dir die letzten 20 % übrig lässt.
#
#   WEICH  sperrt das Starten von Unteragenten. Jede Aufgabe geht an den `umsetzer`
#          (Arbeitsregel 8) — ohne neuen Unteragenten keine neue Aufgabe. Ein schon
#          laufender `umsetzer` arbeitet weiter.
#   HART   sperrt alles außer git/gh und den Limit-Skripten. Committen und pushen muss
#          gehen, sonst ist eine halbfertige Aufgabe beim Abbruch einfach weg.
#   UNBEKANNT sperrt nichts: Ohne Zahlen lässt sich nichts entscheiden. Dafür gibt es in
#          docs/AUTONOM.md eine feste Obergrenze an Aufgaben pro Lauf.

eingabe=$(cat)
wurzel="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
[ -f "$wurzel/.claude/autonom.aktiv" ] || exit 0

stand=$(bash "$wurzel/tools/limit-stand.sh")
stufe=$(head -n1 <<<"$stand")
zahlen=$(sed -n 2p <<<"$stand")

flach=$(tr -d '\n\r' <<<"$eingabe")
werkzeug=$(sed -n 's/.*"tool_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' <<<"$flach")
befehl=$(sed -n 's/.*"command"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' <<<"$flach")

sperren() {
    # JSON von Hand, damit der Hook auch ohne jq läuft. Der Grund darf keine " enthalten.
    printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}\n' "$1"
    exit 0
}

case "$stufe" in
    HART)
        if [ "$werkzeug" = "Bash" ]; then
            # Nur das erste Wort zählt. Ketten wie "git add -A && rm ..." bleiben gesperrt,
            # weil sie nicht mit einem erlaubten Befehl anfangen UND enden müssten — einfacher:
            # Befehlsverkettung ist in diesem Zustand grundsätzlich nicht erlaubt.
            case "$befehl" in
                *'&&'*|*'||'*|*';'*|*'|'*) ;;
                git\ *|gh\ *|bash\ tools/limit-*|bash\ */tools/limit-*) exit 0 ;;
            esac
        fi
        sperren "Harte Kontingent-Grenze erreicht ($zahlen). Nur noch einzelne git- oder gh-Befehle: Zwischenstand committen, pushen, Bericht schreiben (docs/AUTONOM.md), dann aufhoeren."
        ;;
    WEICH)
        case "$werkzeug" in
            Agent|Task)
                sperren "Weiche Kontingent-Grenze erreicht ($zahlen). Keine neue Aufgabe anfangen. Laufende Arbeit abschliessen, pushen, Bericht schreiben, aufhoeren."
                ;;
        esac
        ;;
esac
exit 0
