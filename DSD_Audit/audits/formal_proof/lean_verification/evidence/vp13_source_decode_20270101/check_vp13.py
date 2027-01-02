#!/usr/bin/env python3
import json,re,sys
from pathlib import Path
mode,report,log=sys.argv[1:]
if mode=='generic':
 expected={'DSDFormal.VP13Decode.'+n for n in 'singleton_guard_iff doubleton_guard_iff bounded_pair_iff bounded_lookup_iff pair_code_injective singleton_row doubleton_row diagonal_row graph_exact finite_named_members singleton_subset_finite family_finite_iff subsingleton_sum'.split()}
elif mode=='pinned':
 expected={'DSDFormal.VP13Pinned.'+n for n in json.loads(Path(report).read_text())['generated_declarations']}
else:raise SystemExit('bad mode')
seen=set()
for line in Path(log).read_text().splitlines():
 m=re.fullmatch(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line)
 if not m:raise SystemExit('unexpected strict log: '+line)
 name,ds=m.groups()
 if name in seen or set(ds.split(', ') if ds else [])-{'propext','Classical.choice','Quot.sound'}:raise SystemExit('dependency failure: '+line)
 seen.add(name)
if expected!=seen:raise SystemExit('declaration mismatch: '+str(expected^seen))
print(mode, len(seen),'declarations; standard Lean dependencies only')
