#!/usr/bin/env python3
"""Truth-table countercontrol for the prior candidate's operator scope."""
import itertools,json
rows=[]
for A,B,C in itertools.product([False,True],repeat=3):
    bad=((not A or B)==C)
    intended=(not A or B==C)
    rows.append({'candidate_config':A,'local_relation':B,'global_intersection':C,
                 'first_parse':bad,'intended_guard':intended,'different':bad!=intended})
assert sum(r['different'] for r in rows)==2
print(json.dumps({'scope':'propositional truth table only; demonstrates Axiom V guard parenthesization is a formula correction, not a tactic fix','rows':rows},indent=2,sort_keys=True))
