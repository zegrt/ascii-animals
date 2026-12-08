#!/bin/zsh
# The golden frames (reports/l1.md): every habitat rendered offscreen by OceanTool through a fixed matrix, compared
# with the manifests in Sources/OceanChecks/Fixtures/golden (each PNG's SHA-256, each frame's CPU digest, the host's
# timelines). The PNGs are bound to this Mac's GPU and macOS; record again only with the director's say.
#   Tools/golden.sh quick    a few cases from every group (about a minute), against the recorded lines and quick.txt
#   Tools/golden.sh full     the whole matrix, the manifests byte for byte
#   Tools/golden.sh record   the whole matrix, written into Fixtures/golden
#   Tools/golden.sh full snapshots | record snapshots   the app's snapshot group alone (snapshots.sha256)
#   KEEP=1 keeps the PNGs. Output goes to a new temporary folder, never the repo.
set -euo pipefail
cd "${0:A:h}/.."
mode="${1:-}" only="${2:-}"
[[ "$mode" == (quick|full|record) && ( -z "$only" || ( "$only" == snapshots && "$mode" != quick ) ) ]] ||
  { echo "usage: $0 quick|full|record, or $0 full|record snapshots" >&2; exit 2; }
fixtures="Sources/OceanChecks/Fixtures/golden"
groups=(stills lineups scripted pace long desk relayout sheets)

swift build -c release --product OceanTool >/dev/null
swift build -c release --product ASCIIAnimals >/dev/null
bin="$(swift build -c release --show-bin-path)"
tool="$bin/OceanTool"
out="$(mktemp -d "${TMPDIR:-/tmp}/golden.XXXXXX")"
echo "== $mode into $out"
start=$SECONDS
flags=()
[[ -n "${KEEP:-}" ]] && flags+=(--keep)
render() { # $1 folder, then OceanTool's flags: every group at once
  local dir="$1" p failed=0; shift
  local -a pids=()
  for g in $groups; do
    "$tool" golden "$dir" --group "$g" "$@" > "$dir/$g.log" 2>&1 &
    pids+=($!)
  done
  for p in $pids; do wait "$p" || failed=1; done
  (( failed )) && { cat "$dir"/*.log; echo "a group failed to render"; exit 1; }
  return 0
}
# The app's own pictures (the card, the welcome, Settings, About) and the menu's outline, each a case name, its
# environment and its flag. The bare binary draws them offscreen and exits: no window is shown, the hand-over is off,
# and it reads no saved defaults (each case starts from the defaults). Bound to this Mac's macOS and fonts, like the PNGs. The
# welcome's menu step is left out: its arrow bobs with the clock.
snapshot_cases=(
  "card-dark||--snapshot-whatsnew"
  "card-light|ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-whatsnew"
  "card-web|ASCII_ANIMALS_SNAPSHOT_HABITAT=web|--snapshot-whatsnew"
  "card-icon-hidden|ASCII_ANIMALS_SNAPSHOT_ICON_HIDDEN=1|--snapshot-whatsnew"
  "card-narrow-ended|ASCII_ANIMALS_SNAPSHOT_SCREEN=900x600 ASCII_ANIMALS_SNAPSHOT_REMAINING=0|--snapshot-whatsnew"
  "welcome-ocean-0||--snapshot-onboarding"
  "welcome-ocean-1|ASCII_ANIMALS_ONBOARDING_STEP=1|--snapshot-onboarding"
  "welcome-ocean-2|ASCII_ANIMALS_ONBOARDING_STEP=2|--snapshot-onboarding"
  "welcome-ocean-3|ASCII_ANIMALS_ONBOARDING_STEP=3|--snapshot-onboarding"
  "welcome-ocean-5|ASCII_ANIMALS_ONBOARDING_STEP=5|--snapshot-onboarding"
  "welcome-ocean-6|ASCII_ANIMALS_ONBOARDING_STEP=6|--snapshot-onboarding"
  "welcome-ocean-0-light|ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-onboarding"
  "welcome-web-1|ASCII_ANIMALS_SNAPSHOT_HABITAT=web ASCII_ANIMALS_ONBOARDING_STEP=1|--snapshot-onboarding"
  "welcome-web-3|ASCII_ANIMALS_SNAPSHOT_HABITAT=web ASCII_ANIMALS_ONBOARDING_STEP=3|--snapshot-onboarding"
  "welcome-web-6-light|ASCII_ANIMALS_SNAPSHOT_HABITAT=web ASCII_ANIMALS_ONBOARDING_STEP=6 ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-onboarding"
  "welcome-meadow-1|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow ASCII_ANIMALS_ONBOARDING_STEP=1|--snapshot-onboarding"
  "welcome-meadow-2|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow ASCII_ANIMALS_ONBOARDING_STEP=2|--snapshot-onboarding"
  "welcome-meadow-3|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow ASCII_ANIMALS_ONBOARDING_STEP=3|--snapshot-onboarding"
  "welcome-meadow-6-light|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow ASCII_ANIMALS_ONBOARDING_STEP=6 ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-onboarding"
  "welcome-sharks-card|ASCII_ANIMALS_ONBOARDING_STEP=card|--snapshot-onboarding"
  "welcome-sharks-card-light|ASCII_ANIMALS_ONBOARDING_STEP=card ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-onboarding"
  "settings-ocean||--snapshot-settings"
  "settings-ocean-light|ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-settings"
  "settings-web|ASCII_ANIMALS_SNAPSHOT_HABITAT=web|--snapshot-settings"
  "settings-meadow|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow|--snapshot-settings"
  "settings-meadow-custom-light|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow ASCII_ANIMALS_SNAPSHOT_BUTTERFLIES=monarch,white:7 ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-settings"
  "about-ocean||--snapshot-about"
  "about-ocean-light|ASCII_ANIMALS_SNAPSHOT_LIGHT=1|--snapshot-about"
  "about-web|ASCII_ANIMALS_SNAPSHOT_HABITAT=web|--snapshot-about"
  "about-meadow|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow|--snapshot-about"
  "menu-ocean||--snapshot-menu"
  "menu-web|ASCII_ANIMALS_SNAPSHOT_HABITAT=web|--snapshot-menu"
  "menu-meadow|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow|--snapshot-menu"
  "menu-meadow-before-3.1|ASCII_ANIMALS_SNAPSHOT_HABITAT=meadow ASCII_ANIMALS_SNAPSHOT_ARRIVAL=before-3.1|--snapshot-menu"
)
snapshots() { # $1 folder: every case drawn, their SHA-256 in $1/snapshots.sha256
  local dir="$1/snapshots" c name envs flag file
  mkdir -p "$dir"
  for c in $snapshot_cases; do
    name="${c%%|*}" envs="${${c#*|}%|*}" flag="${c##*|}"
    file="$dir/$name.$([[ "$flag" == --snapshot-menu ]] && echo txt || echo png)"
    # Only the case's own settings: nothing from the caller's environment that the app reads.
    env -u ASCII_ANIMALS_ENERGY_LAUNCH $(env | sed -n 's/^\(ASCII_ANIMALS_[A-Z_]*\)=.*/-u \1/p') \
      ASCII_ANIMALS_NO_HANDOVER=1 ${(z)envs} "$bin/ASCIIAnimals" "$flag" "$file" > "$dir/$name.log" 2>&1 &&
      [[ -s "$file" ]] || { cat "$dir/$name.log"; echo "snapshot $name failed"; exit 1; }
  done
  (cd "$dir" && shasum -a 256 *.png *.txt) > "$1/snapshots.sha256"
}

# Each case and its frame count (a line per screen per frame), from one kind of manifest.
cases() { cat "$1"/*."$2" | grep -v '^#' | sed 's#/[^/]*$##' | LC_ALL=C sort | uniq -c | awk '{ print $2, $1 }'; }
files=()
if [[ -z "$only" ]]; then
  if [[ "$mode" == quick ]]; then render "$out" --quick $flags; else render "$out" $flags; fi
  "$tool" timelines > "$out/timelines.txt"
  frames=$(cat "$out"/*.png.sha256 | wc -l | tr -d ' ')
  echo "$frames frames, $(( SECONDS - start )) s"
  files=(timelines.txt)
  for g in $groups; do files+=("$g.png.sha256" "$g.cpu"); done
fi
if [[ "$mode" != quick ]]; then
  snapshots "$out"
  echo "${#snapshot_cases} snapshots, $(( SECONDS - start )) s"
  files+=(snapshots.sha256)
fi
if [[ "$mode" == record && "$only" == snapshots ]]; then
  cp "$out/snapshots.sha256" "$fixtures/snapshots.sha256"
  [[ -z "${KEEP:-}" ]] && rm -rf "$out"
  echo "recorded the snapshots into $fixtures"
  exit 0
fi
if [[ "$mode" == record ]]; then
  mkdir -p "$fixtures"
  for f in $files; do cp "$out/$f" "$fixtures/$f"; done
  # The quick set's cases and frame counts, so a case or group gone from it fails quick and the CPU check.
  mkdir "$out/quick" && render "$out/quick" --quick && cases "$out/quick" png.sha256 > "$fixtures/quick.txt"
  [[ -z "${KEEP:-}" ]] && rm -rf "$out"
  echo "recorded into $fixtures"
  exit 0
fi

bad=0
for f in $files; do
  [[ -f "$fixtures/$f" ]] || { echo "MISSING $fixtures/$f"; bad=1; continue; }
  if [[ "$mode" == full || "$f" == timelines.txt ]]; then
    cmp -s "$out/$f" "$fixtures/$f" && continue
    echo "DIFFERS $f:"; diff "$fixtures/$f" "$out/$f" | head -6 || true
  else
    # Quick: every line rendered must be a recorded line (the .cpu header names the macOS it was recorded on).
    miss=$(grep -v '^#' "$out/$f" | grep -cvxFf "$fixtures/$f" || true)
    (( miss == 0 )) && continue
    echo "DIFFERS $f: $miss lines, first:"; grep -v '^#' "$out/$f" | grep -vxFf "$fixtures/$f" | head -3
  fi
  bad=1
done
if [[ "$mode" == quick ]]; then
  for ext in png.sha256 cpu; do
    cases "$out" "$ext" | cmp -s - "$fixtures/quick.txt" && continue
    echo "DIFFERS the quick set's cases (.$ext):"; cases "$out" "$ext" | diff "$fixtures/quick.txt" - | head -6 || true
    bad=1
  done
fi
(( bad )) && { echo "golden $mode: FAILED (output kept in $out)"; exit 1; }
[[ -z "${KEEP:-}" ]] && rm -rf "$out"
echo "golden $mode: identical"
