#!/usr/bin/env python3
"""Check exact proof declaration set and standard-only dependency reports."""
import argparse,json,re
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument('report',type=Path);p.add_argument('module');p.add_argument('log',type=Path)
a=p.parse_args()
prefix='DSDFormal.VP12Concrete.'
fixed={'VP12Nodes':['eval_conj_true'],'VP12AllClauses':['all_evaluate','all_holds'],
       'VP12FamilyBridge':['fastKids_eq','singleton_family','realize_fast'],
       'VP12SemanticSentence':['semantic_sentence']}
if a.module in fixed:expected={prefix+n for n in fixed[a.module]}
else:
    rows=json.loads(a.report.read_text())['clauses']
    expected={r['root_theorem'] for r in rows if r['module']==a.module}
    if len(expected)!=1:raise SystemExit('unknown/ambiguous module '+a.module)
seen=set()
for line in a.log.read_text().splitlines():
    m=re.fullmatch(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line)
    if not m:raise SystemExit('unexpected strict log '+line)
    name,ds=m.groups()
    if name in seen:raise SystemExit('duplicate '+name)
    if set(ds.split(', ') if ds else [])-{'propext','Classical.choice','Quot.sound'}:
        raise SystemExit('nonstandard dependency '+line)
    seen.add(name)
if seen!=expected:raise SystemExit('declaration mismatch '+str(seen^expected))
print(a.module+': '+str(len(seen))+' strict declarations, standard dependencies only')
