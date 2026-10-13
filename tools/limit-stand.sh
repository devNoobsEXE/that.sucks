#!/usr/bin/env bash
# Sagt, ob ein autonomer Lauf weitermachen darf. Erste Ausgabezeile ist genau eines von:
#
#   WEITER     unter beiden weichen Grenzen
#   WEICH      eine weiche Grenze erreicht: laufende Aufgabe fertig machen, keine neue anfangen
#   HART       eine harte Grenze erreicht: Zwischenstand committen, pushen, aufhören
#   UNBEKANNT  kein frischer Stand vorhanden (Statuszeile läuft nicht oder noch keine Antwort)
#
# Darunter eine Zeile mit den Zahlen, für den Bericht. Grenzen: tools/limit-grenzen.conf.
# Exit-Code ist immer 0 — das Ergebnis steht in der Ausgabe, damit niemand einen
# Fehlercode mit „Limit erreicht" verwechselt.

wurzel="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
# shellcheck disable=SC1091
. "$wurzel/tools/limit-grenzen.conf"
datei="$wurzel/.claude/limit-stand.json"

if [ ! -f "$datei" ]; then
    echo "UNBEKANNT"
    echo "kein gemerkter Stand ($datei fehlt)"
    exit 0
fi

wert() { sed -n "s/.*\"$1\":\([0-9.]*\).*/\1/p" "$datei"; }
fuenf=$(wert fuenf_stunden)
woche=$(wert woche)
geschrieben=$(wert geschrieben)
fuenf_reset=$(wert fuenf_stunden_reset)
woche_reset=$(wert woche_reset)
jetzt=$(date +%s)

alter=$(( (jetzt - ${geschrieben:-0}) / 60 ))
if [ "$alter" -gt "$MAX_ALTER_MINUTEN" ]; then
    echo "UNBEKANNT"
    echo "Stand ist $alter Minuten alt"
    exit 0
fi

# Ein Fenster, dessen Reset schon vorbei ist, zählt als 0 — der gemerkte Wert ist dann überholt.
[ -n "$fuenf_reset" ] && [ "$fuenf_reset" -le "$jetzt" ] && fuenf=0
[ -n "$woche_reset" ] && [ "$woche_reset" -le "$jetzt" ] && woche=0

# Nachkommastellen abschneiden; die Grenzen sind ganze Prozent.
f=${fuenf%.*}; f=${f:-0}
w=${woche%.*}; w=${w:-0}

if [ "$f" -ge "$FUENF_STUNDEN_HART" ] || [ "$w" -ge "$WOCHE_HART" ]; then
    echo "HART"
elif [ "$f" -ge "$FUENF_STUNDEN_WEICH" ] || [ "$w" -ge "$WOCHE_WEICH" ]; then
    echo "WEICH"
else
    echo "WEITER"
fi

# Deutsche Zeit, auch wenn die Cloud auf UTC läuft — der Bericht wird hier gelesen.
zeit() { [ -n "$1" ] && TZ=Europe/Berlin date -d "@$1" '+%a %H:%M' 2>/dev/null; }
echo "5h: ${f} % (Grenzen ${FUENF_STUNDEN_WEICH}/${FUENF_STUNDEN_HART}, Reset $(zeit "$fuenf_reset")) · Woche: ${w} % (Grenzen ${WOCHE_WEICH}/${WOCHE_HART}, Reset $(zeit "$woche_reset"))"
