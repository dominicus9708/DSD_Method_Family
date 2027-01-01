#!/usr/bin/env python3
"""Reject unexpected output, missing/reordered roots and nonstandard dependencies."""
import re,sys
from pathlib import Path
ROOTS=['DSDFormal.VP18BGraph.'+n for n in (
'decode_lookup graph_lookup_iff graph_domain_exact pair_object_unique rows_roundtrip raw_graph_ext '
'exact_of_function_rows nested_lookup_iff mapped_member_iff base_support_extraction').split()]
ALLOWED={'propext','Classical.choice','Quot.sound'}
RX=re.compile(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")
def check(log):
    names=[]
    for line in log.splitlines():
        m=RX.fullmatch(line)
        if not m:raise ValueError('unexpected log: '+line)
        name,deps=m.groups()
        if deps is not None:
            ds=deps.split(', ')
            if not set(ds)<=ALLOWED or len(ds)!=len(set(ds)):raise ValueError('forbidden dependency: '+line)
        names.append(name)
    if names!=ROOTS:raise ValueError('root order/identity/count mismatch')
    return len(names)
def selftest():
    lines=[f"'{n}' depends on axioms: [propext, Quot.sound]" for n in ROOTS]
    assert check('\n'.join(lines))==len(ROOTS)
    bads=[lines[:-1],lines+lines[:1],list(reversed(lines)),['warning: unexpected',*lines],
          [lines[0].replace('propext','sorryAx'),*lines[1:]],
          [lines[0].replace('propext','foreignAxiom'),*lines[1:]],
          [lines[0].replace('propext, Quot.sound',''),*lines[1:]],
          [lines[0].replace('propext','propext, propext'),*lines[1:]],
          [lines[0].replace(ROOTS[0],'wrong.root'),*lines[1:]],
          [*lines,''],[lines[0].replace('propext','Classical.choice, sorryAx'),*lines[1:]]]
    # splitlines treats terminal newline normally; create explicit blank interior line
    bads[9]=[lines[0],'',*lines[1:]]
    for bad in bads:
        try:check('\n'.join(bad))
        except ValueError:pass
        else:raise AssertionError('negative accepted')
    print('VP18B strict checker:',len(bads),'negative controls rejected')
if __name__=='__main__':
    if sys.argv[1:]==['--selftest']:selftest()
    else:print('VP18B graph',check(Path(sys.argv[1]).read_text()),'ordered roots; standard dependencies only')
