#!/usr/bin/env python3
"""Strict ordered root checker with mutation tests."""
import re,sys
from pathlib import Path
ROOTS={
 'option':['DSDFormal.VP18BOption.'+n for n in (
 'option_some_iff option_none_iff option_domain_iff nested_ambient_iff nested_restriction_iff nested_preservation_domain').split()],
 'core':['DSDFormal.VP18BCore.'+n for n in (
 'tuple4_coords rel2_sound rel4_sound mapped_typed expr_material_iff psi_iff active_union_iff assignment_domain_iff '
 'assignment_graph_iff local_graph_iff admitted_iff raw_core_to_typed typed_core_to_raw raw_core_iff_typed '
 'raw_core_full_expansion raw_II_restriction raw_III_realization').split()]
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
            if not set(ds)<=ALLOWED or len(ds)!=len(set(ds)):raise ValueError('forbidden dependency: '+line)
        names.append(name)
    if names!=ROOTS[mode]:raise ValueError('root order/identity/count mismatch')
    return len(names)
def selftest():
    count=0
    for mode,root in ROOTS.items():
        lines=[f"'{n}' depends on axioms: [propext, Quot.sound]" for n in root]
        assert check(mode,'\n'.join(lines))==len(root)
        bads=[lines[:-1],lines+lines[:1],list(reversed(lines)),['warning: unexpected',*lines],
              [lines[0].replace('propext','sorryAx'),*lines[1:]], [lines[0].replace('propext','foreignAxiom'),*lines[1:]],
              [lines[0].replace('propext, Quot.sound',''),*lines[1:]], [lines[0].replace('propext','propext, propext'),*lines[1:]],
              [lines[0].replace(root[0],'wrong.root'),*lines[1:]], [lines[0],'',*lines[1:]],
              [lines[0].replace('propext','Classical.choice, sorryAx'),*lines[1:]]]
        for bad in bads:
            try:check(mode,'\n'.join(bad))
            except ValueError:count+=1
            else:raise AssertionError('negative accepted')
    print('VP18B2 strict checker:',count,'negative controls rejected')
if __name__=='__main__':
    if sys.argv[1:]==['--selftest']:selftest()
    else:print(sys.argv[1],check(sys.argv[1],Path(sys.argv[2]).read_text()),'ordered roots; standard dependencies only')
