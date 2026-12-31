#!/usr/bin/env bash
# Invoked via lake env from the pinned lean_verification folder.
set -euo pipefail
mode="$1"; g="$2"; ev="$PWD/evidence/vp12d_concrete_20261231"
g="$(realpath "$g")"
IFS=: read -ra xs <<< "${LEAN_PATH:-}"
lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done
export LEAN_PATH="$g:$lp"
cd "$g"
mkdir -p logs
build() {
  local m="$1" dur="$2"
  timeout "$dur" lean -DwarningAsError=true -o "$m.olean" "$m.lean" 2>&1 | tee "logs/$m.log"
}
gate() {
  local m="$1" dur="$2"
  if ! build "$m" "$dur"; then return 1; fi
  python3 "$ev/check_kernel.py" GENERATION_RESULT.json "$m" "logs/$m.log"
}
case "$mode" in
  base)
    build VP12Bounded 180
    gate VP12Nodes 360
    ;;
  family)
    build VP12Diagram 360
    build VP12Witness333 480
    build VP12Bridge 180
    build VP12FiniteRules 180
    gate VP12FamilyBridge 480
    ;;
  clauses)
    # Continue after a failed clause, so each outcome is observable.
    fail=0
    : > logs/CLAUSE_STATUS.tsv
    for i in 02 01 03 04 05 07 09 14 16 20 21 06 10 12 15 17 18 19 08 00 13 11; do
      m="VP12Clause$i"
      if gate "$m" 480; then printf '%s\tPASS\n' "$m" | tee -a logs/CLAUSE_STATUS.tsv
      else printf '%s\tFAIL_OR_TIMEOUT\n' "$m" | tee -a logs/CLAUSE_STATUS.tsv; fail=1; fi
    done
    if [[ "$fail" != 0 ]]; then exit 1; fi
    gate VP12AllClauses 360
    ;;
  combined)
    gate VP12SemanticSentence 360
    ;;
  *) exit 2;;
esac
