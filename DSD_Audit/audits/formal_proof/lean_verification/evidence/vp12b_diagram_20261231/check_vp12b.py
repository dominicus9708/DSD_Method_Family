#!/usr/bin/env python3
"""Gate independent VP12b declarations; no active registry changes."""
import re, pathlib, sys
groups = {
 'generic': ('DSDFormal.VP12Diagram.', 'atom_iff extend_diagram realize_diagram not_atom_iff eq_atom_iff earlier_of_check pair_of_check separate_of_check'),
 'bounded': ('DSDFormal.VP12Bounded.', 'term_lift bind_lift evaluate_iff_holds evaluate_false_iff_not_holds'),
 'bridge': ('DSDFormal.VP12Bridge.', 'adjunction_of_pair_union finKids_mem fin_exact fin_injective realize_fin_diagram'),
 'concrete': ('DSDFormal.VP12Witness333.', 'earlier333 separate333 witness333')
}
prefix,names=groups[sys.argv[1]]
expected={prefix+n for n in names.split()}
allowed={'propext','Classical.choice','Quot.sound'}
seen={}
for line in pathlib.Path(sys.argv[2]).read_text().splitlines():
    m=re.fullmatch(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", line)
    if not m: raise SystemExit('unexpected log: '+line)
    name,ds=m.groups()
    if name in seen: raise SystemExit('duplicate '+name)
    deps=set(ds.split(', ')) if ds else set()
    if deps-allowed: raise SystemExit('nonstandard dependencies: '+str(deps-allowed))
    seen[name]=deps
if set(seen)!=expected: raise SystemExit('declaration mismatch: '+str(set(seen)^expected))
print('VP12b '+sys.argv[1]+': '+str(len(seen))+' declarations; only standard Lean dependencies.')
