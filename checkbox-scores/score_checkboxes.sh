#!/usr/bin/env bash
# Score the ParseBench 2 checkbox sub-metric (avg_forms_v2_checkboxes) for six parsers from their
# published outputs. No API key and no inference: public files and the open scorer, run locally.
#
# usage: checkbox-scores/score_checkboxes.sh [work_dir] [eval_workers]
# needs: scripts/rescore.sh run first with the same work_dir (it sets up the harness and ground truth).
set -euo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(cd "${1:-$HERE/work}" && pwd)
WORKERS=${2:-2}
# shellcheck source=/dev/null
source "$HERE/pins.env"
PB=$WORK/ParseBench
# Commercial parsers' outputs: results dataset main at this revision. Webcite's: pins.env (discussion 14).
RIVALS_REVISION=923c14a06e91b2d64a36e017c8e002ac65de0a07
RIVALS="extend_parse_2 reducto_r1 llamaparse_agentic_plus datalab_accurate paddleocr_vl_1_6_pipeline"
CB=$WORK/checkboxes
mkdir -p "$CB"

fetch() {  # pipeline revision
  mkdir -p "$CB/in/$1"
  for f in forms.jsonl fillable_forms.jsonl; do
    curl -sfL -o "$CB/in/$1/$f" "https://huggingface.co/datasets/$RESULTS_REPO/resolve/$2/results/$1/$f"
  done
}
for p in $RIVALS; do fetch "$p" "$RIVALS_REVISION"; done
fetch webcite "$RESULTS_REVISION"

for p in webcite $RIVALS; do
  rm -rf "$CB/out/$p"
  python3 -I "$WORK/results/tools/explode.py" --benchmark parsebench-2 "$CB/in/$p" "$CB/out/$p" > /dev/null
  parts="forms=$CB/out/$p/forms/$p::$WORK/data/forms,fillable_forms=$CB/out/$p/fillable_forms/$p::$WORK/data/fillable_forms"
  (cd "$PB" && uv run --python 3.12 parse-bench evaluation run "$CB/out/$p" "--next=$parts" --next_only \
    --max_workers "$WORKERS" --report_dir "$CB/score/$p" --export_html False --export_csv False \
    --export_markdown False --export_rule_csv False --force > "$CB/$p.log" 2>&1)
  printf '%-28s' "$p"
  grep -E 'Total Examples|avg_forms_v2_checkboxes:' "$CB/$p.log" | awk '{printf "%s ", $NF}'
  echo
done
echo "columns: forms documents, checkbox score, fillable_forms documents, checkbox score"
