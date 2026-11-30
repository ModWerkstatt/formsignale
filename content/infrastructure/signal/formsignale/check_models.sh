#!/usr/bin/env bash
set -euo pipefail

# Pfad zum Mod- bzw. Modell-Verzeichnis anpassen (z. B. res/models/model/railroad/...)
MDL_DIR="${1:-.}"
YEAR_FILTER="${2:-1915}"     # "1915", "1930", "1948" oder "all"
INCLUDE_3FL="${3:-1}"         # 1 = inkl. 3-Flügel-Zweig ab 8m, 0 = nur 1 & 2 Flügel
INCLUDE_COMBI="${4:-0}"       # 1 = inkl. _hsig_vsig (falls ergänzt), 0 = nur _hsig und _vsig

if [[ ! -d "$MDL_DIR" ]]; then
  echo "Fehler: Verzeichnis '$MDL_DIR' nicht gefunden." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

EXPECTED_FILE="$TMP_DIR/expected.txt"
ACTUAL_FILE="$TMP_DIR/actual.txt"
: > "$EXPECTED_FILE"

case "$YEAR_FILTER" in
  all) YEARS=(1915 1930 1948) ;;
  1915|1930|1948) YEARS=("$YEAR_FILTER") ;;
  *)
    echo "Ungültiger Jahr-Filter '$YEAR_FILTER'. Nutze: 1915, 1930, 1948 oder all." >&2
    exit 1
    ;;
esac

NEGATIVES=("" "_nf")

for y in "${YEARS[@]}"; do
  # 1. Hauptsignale (_hsig): Höhen 4m, 6m, 8m, 10m, 12m (Index 1..5)
  hsig_heights=("_4m:1" "_6m:2" "_8m:3" "_10m:4" "_12m:5")
  for entry in "${hsig_heights[@]}"; do
    h="${entry%%:*}"
    h_idx="${entry##*:}"
    for neg in "${NEGATIVES[@]}"; do
      # 1 Flügel: Hp2 wird im Skript auf Hp1 zurückgesetzt -> nur _hp0 und _hp1
      for opt in "_hp0" "_hp1"; do
        echo "${y}_hsig${h}${opt}${neg}.mdl" >> "$EXPECTED_FILE"
      done
      # 2 Flügel: _hp0, _hp1, _hp2
      for opt in "_hp0" "_hp1" "_hp2"; do
        echo "${y}_hsig${h}${opt}${neg}_2fl.mdl" >> "$EXPECTED_FILE"
      done
      # 3 Flügel: greift im Skript nur bei h_idx >= 3 (_8m, _10m, _12m)
      if [[ "$INCLUDE_3FL" -eq 1 && "$h_idx" -ge 3 ]]; then
        for opt in "_hp0" "_hp1" "_hp2"; do
          echo "${y}_hsig${h}${opt}${neg}_3fl.mdl" >> "$EXPECTED_FILE"
        done
      fi
    done
  done

  # 2. Vorsignale (_vsig): Höhen 3m, 5m
  for h in "_3m" "_5m"; do
    for neg in "${NEGATIVES[@]}"; do
      for opt in "_vr0" "_vr1" "_vr2"; do
        echo "${y}_vsig${h}${opt}${neg}.mdl" >> "$EXPECTED_FILE"
        echo "${y}_vsig${h}${opt}${neg}_2fl.mdl" >> "$EXPECTED_FILE"
      done
    done
  done

  # 3. Optional: Kombinationssignale (_hsig_vsig), falls im Skript ergänzt
  if [[ "$INCLUDE_COMBI" -eq 1 ]]; then
    for entry in "${hsig_heights[@]}"; do
      h="${entry%%:*}"
      h_idx="${entry##*:}"
      for neg in "${NEGATIVES[@]}"; do
        for hp in "_hp0" "_hp1"; do
          for vr in "_vr0" "_vr1" "_vr2"; do
            echo "${y}_hsig_vsig${h}${hp}${vr}${neg}.mdl" >> "$EXPECTED_FILE"
            echo "${y}_hsig_vsig${h}${hp}${vr}${neg}_2fl.mdl" >> "$EXPECTED_FILE"
          done
        done
        for hp in "_hp0" "_hp1" "_hp2"; do
          for vr in "_vr0" "_vr1" "_vr2"; do
            echo "${y}_hsig_vsig${h}${hp}${vr}${neg}_2fl.mdl" >> "$EXPECTED_FILE"
            if [[ "$INCLUDE_3FL" -eq 1 && "$h_idx" -ge 3 ]]; then
              echo "${y}_hsig_vsig${h}${hp}${vr}${neg}_3fl.mdl" >> "$EXPECTED_FILE"
            fi
          done
        done
      done
    done
  fi
done

sort -u -o "$EXPECTED_FILE" "$EXPECTED_FILE"

# Vorhandene .mdl-Dateien im Zielverzeichnis (inkl. Unterordner) sammeln
find "$MDL_DIR" -type f -name '*.mdl' -printf '%f\n' | sort -u > "$ACTUAL_FILE"

MISSING_COUNT="$(comm -23 "$EXPECTED_FILE" "$ACTUAL_FILE" | wc -l)"
EXTRA_COUNT="$(comm -13 "$EXPECTED_FILE" "$ACTUAL_FILE" | wc -l)"
MATCH_COUNT="$(comm -12 "$EXPECTED_FILE" "$ACTUAL_FILE" | wc -l)"

echo "=== Vergleichsergebnis ($MDL_DIR | Jahr: $YEAR_FILTER) ==="
echo "Erwartet gesamt : $(wc -l < "$EXPECTED_FILE")"
echo "Vorhanden (Treffer): $MATCH_COUNT"
echo "Fehlend          : $MISSING_COUNT"
echo "Überzählig       : $EXTRA_COUNT"

echo ""
echo "--- Fehlende .mdl-Dateien (im Skript erwartet, aber nicht gefunden) ---"
comm -23 "$EXPECTED_FILE" "$ACTUAL_FILE"

echo ""
echo "--- Überzählige .mdl-Dateien (gefunden, aber nicht in erwarteter Liste) ---"
comm -13 "$EXPECTED_FILE" "$ACTUAL_FILE"
