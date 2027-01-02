#!/bin/bash
set -uo pipefail
export RUNNER_TEMP=/home/claude/vp17tmp
mkdir -p $RUNNER_TEMP
export PATH=/home/claude/leantc/lean-4.19.0-linux/bin:$PATH
cd /home/claude/vp17wt/DSD_Audit/audits/formal_proof/lean_verification
echo "=== STEP: Reconstruct exact record and node definitions"; st=$(date +%s)
( set -euo pipefail
g="$RUNNER_TEMP/vp17"
e=evidence/vp13_source_decode_20270101
d=evidence/vp12d_concrete_20261231
c=evidence/vp12c_clause_intake_20261231
p=../verification_program/runs
a=evidence/vp12e_record_labels_20261231
PYTHONHASHSEED=1 python3 "$a/prepare_record_labels.py" "$p/20261229_VP11/FORMULA.zlib.b64" "$p/20261229_VP10/WITNESS.json" "$c" "$d" "$g"
PYTHONHASHSEED=123 python3 "$a/prepare_record_labels.py" "$p/20261229_VP11/FORMULA.zlib.b64" "$p/20261229_VP10/WITNESS.json" "$c" "$d" "$RUNNER_TEMP/vp17-clause-replay"
diff -qr "$g" "$RUNNER_TEMP/vp17-clause-replay"
cmp "$a/RECORD_LABELS_RESULT.json" "$g/RECORD_LABELS_RESULT.json"
cp evidence/vp12b_diagram_20261231/VP12{Diagram,Witness333}.lean "$g/"
cp "$c/VP12Bridge.lean" evidence/registry_reconciliation_20261231/VP12FiniteRules.lean "$g/"
cp "$a/VP12FamilyBridge.lean" "$d/VP12SemanticSentence.lean" "$g/"
cmp "$d/GENERATION_RESULT.json" "$g/GENERATION_RESULT.json"
PYTHONHASHSEED=1 python3 "$e/generate_source_decode.py" "$p/20261229_VP10/WITNESS.json" "$g"
PYTHONHASHSEED=123 python3 "$e/generate_source_decode.py" "$p/20261229_VP10/WITNESS.json" "$RUNNER_TEMP/vp17-replay"
cmp "$g/VP13PinnedDecode.lean" "$RUNNER_TEMP/vp17-replay/VP13PinnedDecode.lean"
cmp "$e/SOURCE_DECODE_RESULT.json" "$g/SOURCE_DECODE_RESULT.json"
cmp "$g/SOURCE_DECODE_RESULT.json" "$RUNNER_TEMP/vp17-replay/SOURCE_DECODE_RESULT.json"
cp "$e/VP13Decode.lean" evidence/vp12b_diagram_20261231/VP12Bounded.lean "$g/"

) ; rc=$?
echo "=== END: Reconstruct exact record and node definitions rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict generic source semantics"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP13Decode.olean VP13Decode.lean' | tee "$RUNNER_TEMP/vp17/generic.log"
python3 evidence/vp13_source_decode_20270101/check_vp13.py generic "$RUNNER_TEMP/vp17/SOURCE_DECODE_RESULT.json" "$RUNNER_TEMP/vp17/generic.log"

) ; rc=$?
echo "=== END: Strict generic source semantics rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict exact concrete source decoding"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash evidence/vp12e_record_labels_20261231/run_kernel.sh base "$RUNNER_TEMP/vp17"
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP13PinnedDecode.olean VP13PinnedDecode.lean | tee pinned.log'
python3 evidence/vp13_source_decode_20270101/check_vp13.py pinned "$RUNNER_TEMP/vp17/SOURCE_DECODE_RESULT.json" "$RUNNER_TEMP/vp17/pinned.log"

) ; rc=$?
echo "=== END: Strict exact concrete source decoding rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Check previous VP13 exact dependency logs and VP14 checker controls"; st=$(date +%s)
( set -euo pipefail
g="$RUNNER_TEMP/vp17"
p=evidence/vp13_source_decode_20270101
e=evidence/vp14_transport_20270101
cmp "$e/VP13_GENERIC_BASELINE.txt" "$g/generic.log"
cmp "$e/VP13_PINNED_BASELINE.txt" "$g/pinned.log"
cp "$e/VP14Transport.lean" "$e/VP14PinnedTransport.lean" "$g/"
python3 "$e/check_vp14.py" --selftest | tee "$g/checker_controls.log"

) ; rc=$?
echo "=== END: Check previous VP13 exact dependency logs and VP14 checker controls rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP14 generic transport"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP14Transport.olean VP14Transport.lean' | tee "$RUNNER_TEMP/vp17/transport_generic.log"
python3 evidence/vp14_transport_20270101/check_vp14.py generic "$RUNNER_TEMP/vp17/transport_generic.log"

) ; rc=$?
echo "=== END: Strict VP14 generic transport rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP14 pinned transport"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP14PinnedTransport.olean VP14PinnedTransport.lean' | tee "$RUNNER_TEMP/vp17/transport_pinned.log"
python3 evidence/vp14_transport_20270101/check_vp14.py pinned "$RUNNER_TEMP/vp17/transport_pinned.log"

) ; rc=$?
echo "=== END: Strict VP14 pinned transport rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Concrete ZFSet ambient assumptions (early separate gate)"; st=$(date +%s)
( set -euo pipefail
g="$RUNNER_TEMP/vp17"
e=evidence/vp17_realization_20270101
cp "$e/VP17Ambient.lean" "$g/"
python3 "$e/check_vp17.py" --selftest | tee "$g/vp17_checker_controls.log"
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP17Ambient.olean VP17Ambient.lean' | tee "$g/ambient.log"
python3 "$e/check_vp17.py" ambient "$g/ambient.log"

) ; rc=$?
echo "=== END: Concrete ZFSet ambient assumptions (early separate gate) rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Check previous VP14 exact dependency logs and VP15 controls"; st=$(date +%s)
( set -euo pipefail
g="$RUNNER_TEMP/vp17"
p=evidence/vp14_result_20270101
e=evidence/vp15_algebra_20270101
cmp "$p/transport_generic.log" "$g/transport_generic.log"
cmp "$p/transport_pinned.log" "$g/transport_pinned.log"
cp "$e/VP15Omega.lean" "$e/VP15Algebra.lean" "$e/VP15PinnedAlgebra.lean" "$g/"
python3 "$e/check_vp15.py" --selftest | tee "$g/vp15_checker_controls.log"

) ; rc=$?
echo "=== END: Check previous VP14 exact dependency logs and VP15 controls rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP15 omega"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP15Omega.olean VP15Omega.lean' | tee "$RUNNER_TEMP/vp17/omega.log"
python3 evidence/vp15_algebra_20270101/check_vp15.py omega "$RUNNER_TEMP/vp17/omega.log"

) ; rc=$?
echo "=== END: Strict VP15 omega rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP15 algebra"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP15Algebra.olean VP15Algebra.lean' | tee "$RUNNER_TEMP/vp17/algebra.log"
python3 evidence/vp15_algebra_20270101/check_vp15.py algebra "$RUNNER_TEMP/vp17/algebra.log"

) ; rc=$?
echo "=== END: Strict VP15 algebra rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP15 pinned"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP15PinnedAlgebra.olean VP15PinnedAlgebra.lean' | tee "$RUNNER_TEMP/vp17/algebra_pinned.log"
python3 evidence/vp15_algebra_20270101/check_vp15.py pinned "$RUNNER_TEMP/vp17/algebra_pinned.log"

) ; rc=$?
echo "=== END: Strict VP15 pinned rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Check prior VP15 logs and regenerate exact VP16 record"; st=$(date +%s)
( set -euo pipefail
g="$RUNNER_TEMP/vp17"
e=evidence/vp16_record_20270101
p=evidence/vp15_result_20270101
for x in omega.log algebra.log algebra_pinned.log; do cmp "$p/$x" "$g/$x"; done
PYTHONHASHSEED=1 python3 "$e/generate_vp16_record.py" ../verification_program/runs/20261229_VP10/WITNESS.json "$g/SOURCE_DECODE_RESULT.json" "$g/VP16Record.lean"
cmp "$e/VP16Record.lean" "$g/VP16Record.lean"
PYTHONHASHSEED=123 python3 "$e/generate_vp16_record.py" ../verification_program/runs/20261229_VP10/WITNESS.json "$g/SOURCE_DECODE_RESULT.json" "$g/VP16Record.replay.lean"
cmp "$g/VP16Record.lean" "$g/VP16Record.replay.lean"
python3 "$e/check_vp16.py" --selftest | tee "$g/vp16_checker_controls.log"

) ; rc=$?
echo "=== END: Check prior VP15 logs and regenerate exact VP16 record rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP16 record and ambient relation decoding"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP16Record.olean VP16Record.lean' | tee "$RUNNER_TEMP/vp17/record.log"
python3 evidence/vp16_record_20270101/check_vp16.py record "$RUNNER_TEMP/vp17/record.log"

) ; rc=$?
echo "=== END: Strict VP16 record and ambient relation decoding rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Exact record mutation controls and stage candidate"; st=$(date +%s)
( set -euo pipefail
g="$RUNNER_TEMP/vp17"
e=evidence/vp16_assembly_20270101
PYTHONHASHSEED=1 python3 "$e/check_descriptor_controls.py" ../verification_program/runs/20261229_VP10/WITNESS.json "$g/SOURCE_DECODE_RESULT.json" > "$g/DESCRIPTOR_CONTROLS.json"
cmp "$e/DESCRIPTOR_CONTROLS.json" "$g/DESCRIPTOR_CONTROLS.json"
PYTHONHASHSEED=123 python3 "$e/check_descriptor_controls.py" ../verification_program/runs/20261229_VP10/WITNESS.json "$g/SOURCE_DECODE_RESULT.json" | cmp - "$g/DESCRIPTOR_CONTROLS.json"
cp "$e/VP16Core.lean" "$e/VP16Assembly.lean" "$e/VP16Typing.lean" "$e/VP16TypedJoint.lean" "$g/"
python3 "$e/check_vp16bc.py" --selftest | tee "$g/vp16bc_checker_controls.log"

) ; rc=$?
echo "=== END: Exact record mutation controls and stage candidate rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP16 core"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP16Core.olean VP16Core.lean' | tee "$RUNNER_TEMP/vp17/core.log"
python3 evidence/vp16_assembly_20270101/check_vp16bc.py core "$RUNNER_TEMP/vp17/core.log"

) ; rc=$?
echo "=== END: Strict VP16 core rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP16 assembly"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP16Assembly.olean VP16Assembly.lean' | tee "$RUNNER_TEMP/vp17/assembly.log"
python3 evidence/vp16_assembly_20270101/check_vp16bc.py assembly "$RUNNER_TEMP/vp17/assembly.log"

) ; rc=$?
echo "=== END: Strict VP16 assembly rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP16 typing"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP16Typing.olean VP16Typing.lean' | tee "$RUNNER_TEMP/vp17/typing.log"
python3 evidence/vp16_assembly_20270101/check_vp16bc.py typing "$RUNNER_TEMP/vp17/typing.log"

) ; rc=$?
echo "=== END: Strict VP16 typing rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Strict VP16 typed_joint"; st=$(date +%s)
( set -euo pipefail
/home/claude/lakeenv bash -c 'set -euo pipefail; g="$RUNNER_TEMP/vp17"; IFS=: read -ra xs <<< "$LEAN_PATH"; lp=""; for x in "${xs[@]}"; do lp="${lp:+$lp:}$(realpath -m "$x")"; done; export LEAN_PATH="$g:$lp"; cd "$g"; lean -DwarningAsError=true -o VP16TypedJoint.olean VP16TypedJoint.lean' | tee "$RUNNER_TEMP/vp17/typed_joint.log"
python3 evidence/vp16_assembly_20270101/check_vp16bc.py typed_joint "$RUNNER_TEMP/vp17/typed_joint.log"

) ; rc=$?
echo "=== END: Strict VP16 typed_joint rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
echo "=== STEP: Compare exact VP16 precursor output logs"; st=$(date +%s)
( set -euo pipefail
g="$RUNNER_TEMP/vp17"
p=evidence/vp16_result_20270101
for x in record.log core.log assembly.log typing.log typed_joint.log; do cmp "$p/$x" "$g/$x"; done

) ; rc=$?
echo "=== END: Compare exact VP16 precursor output logs rc=$rc secs=$(( $(date +%s)-st ))"; [ $rc -ne 0 ] && exit $rc
