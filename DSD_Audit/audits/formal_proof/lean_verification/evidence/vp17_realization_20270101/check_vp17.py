#!/usr/bin/env python3
"""Strict ordered root/dependency and positive/negative controls."""
import re, sys
from pathlib import Path
ROOTS = {
    'ambient': ['DSDFormal.VP17Ambient.' + x for x in ('zempty','zpair','zunion','zext','zinfinity','zseparation')],
    'realization': ['DSDFormal.VP17Realization.same_witness_semantic_realization'],
    'concrete': ['DSDFormal.VP17Concrete.zfset_realization'],
}
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}
PATTERN = re.compile(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")
def check(mode, log):
    roots = []
    for line in log.splitlines():
        match = PATTERN.fullmatch(line)
        if match is None: raise ValueError('unexpected log: ' + line)
        name, deps = match.groups()
        if deps is not None:
            ds = deps.split(', ')
            if set(ds)-ALLOWED or len(ds)!=len(set(ds)): raise ValueError('invalid dependencies: ' + line)
        roots.append(name)
    if roots != ROOTS[mode]: raise ValueError('wrong root identity/order/count')
    return len(roots)
def test():
    total = 0
    for m, roots in ROOTS.items():
        lines = [f"'{n}' depends on axioms: [propext, Classical.choice, Quot.sound]" for n in roots]
        assert check(m, '\n'.join(lines)) == len(roots)
        cases = [[], lines+lines[:1], [lines[0].replace('propext','sorryAx'),*lines[1:]], 
                 [lines[0].replace('propext','foreignAxiom'),*lines[1:]],
                 ['warning: simulated',*lines], [lines[0].replace(roots[0],'wrong.root'),*lines[1:]],
                 [lines[0].replace('propext, Classical.choice, Quot.sound',''),*lines[1:]],
                 [lines[0].replace('propext','propext, propext'),*lines[1:]]]
        if len(lines)>1: cases.extend([lines[:-1],list(reversed(lines))])
        for c in cases:
            try: check(m, '\n'.join(c))
            except ValueError: total+=1
            else: raise AssertionError('negative accepted')
    print('VP17 checker:',total,'negative controls rejected')
if __name__ == '__main__':
    if sys.argv[1:] == ['--selftest']: test()
    else:
        mode, path = sys.argv[1:]
        print(mode, check(mode, Path(path).read_text()),'exact ordered roots; only standard Lean axioms')
