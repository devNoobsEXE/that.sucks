#!/usr/bin/env bash
# Statuszeile für Claude Code. Zeigt den Verbrauch des 5-Stunden- und des Wochenkontingents
# und merkt ihn sich in .claude/limit-stand.json.
#
# Warum der Umweg über eine Datei: Claude Code gibt die Kontingent-Werte (rate_limits)
# ausschließlich an die Statuszeile weiter — nicht an Hooks, nicht an Skripte, nicht an den
# Agenten selbst. Wer wissen will, wo das Kontingent steht, muss sie hier abgreifen.
# tools/limit-stand.sh und der Hook tools/limit-sperre.sh lesen die Datei.
#
# Läuft lokal (Git Bash) wie in der Cloud. jq ist unter Windows meist nicht installiert,
# deshalb gibt es einen Rückfall auf sed.

eingabe=$(cat)
wurzel="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
ziel="$wurzel/.claude/limit-stand.json"

if command -v jq >/dev/null 2>&1; then
    fuenf=$(jq -r '.rate_limits.five_hour.used_percentage // empty' <<<"$eingabe")
    fuenf_reset=$(jq -r '.rate_limits.five_hour.resets_at // empty' <<<"$eingabe")
    woche=$(jq -r '.rate_limits.seven_day.used_percentage // empty' <<<"$eingabe")
    woche_reset=$(jq -r '.rate_limits.seven_day.resets_at // empty' <<<"$eingabe")
    modell=$(jq -r '.model.display_name // empty' <<<"$eingabe")
else
    flach=$(tr -d '\n\r\t ' <<<"$eingabe")
    feld() { sed -n "s/.*\"$1\":{\([^}]*\)}.*/\1/p" <<<"$flach" | sed -n "s/.*\"$2\":\"\{0,1\}\([0-9.]*\).*/\1/p"; }
    fuenf=$(feld five_hour used_percentage)
    fuenf_reset=$(feld five_hour resets_at)
    woche=$(feld seven_day used_percentage)
    woche_reset=$(feld seven_day resets_at)
    modell=$(sed -n 's/.*"display_name":"\([^"]*\)".*/\1/p' <<<"$flach")
fi

# Nur schreiben, wenn wirklich Werte da sind. rate_limits fehlt bis zur ersten Antwort einer
# Sitzung; ein leerer Stand würde einen echten, gerade erst geschriebenen überdecken.
if [ -n "$fuenf$woche" ]; then
    mkdir -p "$(dirname "$ziel")"
    printf '{"fuenf_stunden":%s,"fuenf_stunden_reset":%s,"woche":%s,"woche_reset":%s,"geschrieben":%s}\n' \
        "${fuenf:-null}" "${fuenf_reset:-null}" "${woche:-null}" "${woche_reset:-null}" "$(date +%s)" \
        > "$ziel.tmp" && mv -f "$ziel.tmp" "$ziel"
fi

zeile="${modell:-Claude}"
[ -n "$fuenf" ] && zeile="$zeile · 5h ${fuenf%.*} %"
[ -n "$woche" ] && zeile="$zeile · Woche ${woche%.*} %"
[ -f "$wurzel/.claude/autonom.aktiv" ] && zeile="$zeile · autonom"
echo "$zeile"
