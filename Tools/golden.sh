#!/bin/zsh
# The golden frames (reports/l1.md): every habitat rendered offscreen by OceanTool through a fixed matrix, compared
# with the manifests in Sources/OceanChecks/Fixtures/golden (each PNG's SHA-256, each frame's CPU digest, the host's
# timelines). The PNGs are bound to this Mac's GPU and macOS; record again only with the director's say.
#   Tools/golden.sh quick    a few cases from every group (about a minute), against the recorded lines and quick.txt
#   Tools/golden.sh full     the whole matrix, the manifests byte for byte
#   Tools/golden.sh record   the whole matrix, written into Fixtures/golden
#   KEEP=1 keeps the PNGs. Output goes to a new temporary folder, never the repo.
set -euo pipefail
cd "${0:A:h}/.."
mode="${1:-}"
[[ "$mode" == (quick|full|record) ]] || { echo "usage: $0 quick|full|record" >&2; exit 2; }
fixtures="Sources/OceanChecks/Fixtures/golden"
groups=(stills lineups scripted pace long desk relayout sheets)

swift build -c release --product OceanTool >/dev/null
tool="$(swift build -c release --show-bin-path)/OceanTool"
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
# Each case and its frame count (a line per screen per frame), from one kind of manifest.
cases() { cat "$1"/*."$2" | grep -v '^#' | sed 's#/[^/]*$##' | LC_ALL=C sort | uniq -c | awk '{ print $2, $1 }'; }
if [[ "$mode" == quick ]]; then render "$out" --quick $flags; else render "$out" $flags; fi
"$tool" timelines > "$out/timelines.txt"
frames=$(cat "$out"/*.png.sha256 | wc -l | tr -d ' ')
echo "$frames frames, $(( SECONDS - start )) s"

files=(timelines.txt)
for g in $groups; do files+=("$g.png.sha256" "$g.cpu"); done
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
