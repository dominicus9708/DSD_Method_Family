#!/usr/bin/env python3
"""Strict declared-root checker and deliberately corrupted log controls."""
import re, sys
from pathlib import Path
ROOTS = {
    'material': ['DSDFormal.VP18Material.'+n for n in (
        'induced_relation_iff induced_annotation_eq retained_relation_iff retained_annotation_eq '
        'lift_tuple_chain exposed_boundary_inherited retained_relation_chain retained_annotation_chain '
        'anchor_graph_domain anchor_restriction_forces_subset restrict_graph_chain anchor_restriction_chain').split()],
    'size': ['DSDFormal.VP18Size.'+n for n in (
        'size_positive_of_nonzero zero_not_negligible negligible_positive_and_bounded statuses_disjoint').split()],
    'examples': ['DSDFormal.VP18Examples.'+n for n in (
        'nonvacuous_material retained_annotation_mutation_detected all_three_statuses_inhabited').split()]
}
ALLOWED={'propext','Classical.choice','Quot.sound'}
RX=re.compile(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")
def check(mode,log):
    names=[]
    for line in log.splitlines():
        m=RX.fullmatch(line)
        if not m:raise ValueError('unexpected log: '+line)
        name,deps=m.groups()
        if deps is not None:
            ds=deps.split(', ')
            if set(ds)-ALLOWED or len(ds)!=len(set(ds)):raise ValueError('forbidden dependency: '+line)
        names.append(name)
    if names!=ROOTS[mode]:raise ValueError('root order/identity/count mismatch')
    return len(names)
def selftest():
    count=0
    for mode,roots in ROOTS.items():
        lines=[f"'{n}' depends on axioms: [propext, Quot.sound]" for n in roots]
        assert check(mode,'\n'.join(lines))==len(roots)
        for bad in (lines[:-1],lines+lines[:1],list(reversed(lines)), ['warning: unexpected',*lines],
                    [lines[0].replace('propext','sorryAx'),*lines[1:]],
                    [lines[0].replace('propext','foreignAxiom'),*lines[1:]],
                    [lines[0].replace('propext, Quot.sound',''),*lines[1:]],
                    [lines[0].replace('propext','propext, propext'),*lines[1:]],
                    [lines[0].replace(roots[0],'wrong.root'),*lines[1:]]):
            try:check(mode,'\n'.join(bad))
            except ValueError:count+=1
            else:raise AssertionError('negative accepted')
    print('VP18 strict checker:',count,'negative controls rejected')
if __name__=='__main__':
    if sys.argv[1:]==['--selftest']:selftest()
    else:
        mode,log=sys.argv[1:]
        print(mode,check(mode,Path(log).read_text()),'ordered roots; standard Lean dependencies only')
