#!/usr/bin/env bash
# Erzeugt deploy/keycloak/verinice-veo-realm.json aus der Vorlage.
# Keycloak ersetzt ${env.*} im Realm-Import nicht, daher setzen wir VEO_PUBLIC_URL hier ein.
# Die erzeugte Datei ist per .gitignore ausgeschlossen. Ohne sie startet Keycloak nicht sauber
# (Docker wuerde den Bind-Mount als Verzeichnis anlegen).
set -euo pipefail

cd "$(dirname "$0")/.."

TEMPLATE="deploy/keycloak/verinice-veo-realm.template.json"
OUTPUT="deploy/keycloak/verinice-veo-realm.json"
ENV_FILE=".env"

[[ -f "$TEMPLATE" ]] || { echo "Fehlt: $TEMPLATE" >&2; exit 1; }

# VEO_PUBLIC_URL aus der Umgebung oder der .env lesen
public_url="${VEO_PUBLIC_URL:-}"
if [[ -z "$public_url" && -f "$ENV_FILE" ]]; then
  public_url="$(grep -E '^VEO_PUBLIC_URL=' "$ENV_FILE" | tail -n1 | cut -d= -f2- || true)"
fi
[[ -n "$public_url" ]] || { echo "VEO_PUBLIC_URL ist leer (.env oder Umgebung)." >&2; exit 1; }
case "$public_url" in
  http://*|https://*) ;;
  *) echo "VEO_PUBLIC_URL muss mit http:// oder https:// beginnen: $public_url" >&2; exit 1 ;;
esac

# Sed-Trennzeichen | ist in URLs nicht erlaubt; sonst Fehler
if [[ "$public_url" == *"|"* || "$public_url" == *"&"* ]]; then
  echo "VEO_PUBLIC_URL enthaelt ein nicht erlaubtes Zeichen (| oder &)." >&2
  exit 1
fi

sed "s|__VEO_PUBLIC_URL__|${public_url}|g" "$TEMPLATE" > "$OUTPUT"

# Ergebnis muss gueltiges JSON sein und darf keinen Platzhalter mehr enthalten
if grep -q "__VEO_PUBLIC_URL__" "$OUTPUT"; then
  echo "Platzhalter nicht ersetzt in $OUTPUT" >&2
  exit 1
fi
python3 -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$OUTPUT"

echo "Realm gerendert: $OUTPUT (VEO_PUBLIC_URL=$public_url)"
