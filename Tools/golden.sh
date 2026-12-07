#!/bin/zsh
# The golden frames (reports/l1.md): every habitat rendered offscreen by OceanTool through a fixed matrix, compared
# with the manifests in Sources/OceanChecks/Fixtures/golden (each PNG's SHA-256, each frame's CPU digest, the host's
# timelines). The PNGs are bound to this Mac's GPU and macOS; record again only with the director's say.
#   Tools/golden.sh quick    a few cases from every group (about a minute), against the recorded lines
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
[[ "$mode" == quick ]] && flags+=(--quick)
[[ -n "${KEEP:-}" ]] && flags+=(--keep)
pids=()
for g in $groups; do
  "$tool" golden "$out" --group "$g" $flags > "$out/$g.log" 2>&1 &
  pids+=($!)
done
"$tool" timelines > "$out/timelines.txt"
failed=0
for p in $pids; do wait "$p" || failed=1; done
(( failed )) && { cat "$out"/*.log; echo "a group failed to render"; exit 1; }
frames=$(cat "$out"/*.png.sha256 | wc -l | tr -d ' ')
echo "$frames frames, $(( SECONDS - start )) s"

files=(timelines.txt)
for g in $groups; do files+=("$g.png.sha256" "$g.cpu"); done
if [[ "$mode" == record ]]; then
  mkdir -p "$fixtures"
  for f in $files; do cp "$out/$f" "$fixtures/$f"; done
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
(( bad )) && { echo "golden $mode: FAILED (output kept in $out)"; exit 1; }
[[ -z "${KEEP:-}" ]] && rm -rf "$out"
echo "golden $mode: identical"
