#!/usr/bin/env python3
"""Finite graph-table checks against exact witness, not Lean theorem proof."""
import copy, hashlib, json, sys
from pathlib import Path
WITNESS = 'e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a'

def require(ok, message):
    if not ok:
        raise ValueError(message)

def main():
    raw = Path(sys.argv[1]).read_bytes()
    require(hashlib.sha256(raw).hexdigest() == WITNESS, 'witness SHA')
    witness = json.loads(raw)
    ns = [frozenset(row) for row in witness['nodes']]
    ix = {row:i for i,row in enumerate(ns)}
    require(len(ns) == len(ix) == 333, 'DAG')
    def pair(a,b):
        return ix[frozenset((ix[frozenset((a,))], ix[frozenset((a,b))]))]
    # Decode the record graph by constructing possible pairs, independent of
    # singleton-first decoder in the source generator.
    coord = {}
    for a in range(len(ns)):
        for b in range(len(ns)):
            try:
                p = pair(a,b)
            except KeyError:
                continue
            require(p not in coord, 'ambiguous pair')
            coord[p] = (a,b)
    def graph(n):
        return [(k,*coord[k]) for k in sorted(ns[n])]
    labels=[]
    for name in witness['field_labels']:
        labels.append(ix[frozenset(labels)])
    record = {k:v for _,k,v in graph(witness['root'])}
    fields = dict(zip(witness['field_labels'],(record[k] for k in labels)))
    names = ('add','mul','neg','inv','W_add','W_neg','scalar','term','composite')
    tables = {name:graph(fields[name]) for name in names}
    base = dict(fields)
    def validate(f, t):
        z,o,w = f['zero'],f['one'],f['W_zero']
        require(ns[f['field']] == frozenset((z,o)) and z != o, 'field carrier')
        require(ns[f['W']] == frozenset((w,)), 'module carrier')
        E = (z,o)
        expect = {
            'add': {(pair(E[a],E[b]), E[(a+b)%2]) for a in (0,1) for b in (0,1)},
            'mul': {(pair(E[a],E[b]), E[a*b]) for a in (0,1) for b in (0,1)},
            'neg': {(E[a],E[-a%2]) for a in (0,1)},
            'inv': {(o,o)},
            'W_add': {(pair(w,w),w)},
            'W_neg': {(w,w)},
            'scalar': {(pair(a,w),w) for a in E},
            'term': {(c,w) for c in ns[f['channels']]},
            'composite': {(family,w) for family in ns[f['families']]},
        }
        for name in names:
            rows = t[name]
            require(len({k for _,k,_ in rows})==len(rows), name+' duplicate key')
            require({(k,v) for _,k,v in rows}==expect[name], name+' typed table mismatch')
            require(all(coord.get(r)==(k,v) for r,k,v in rows), name+' row encoding mismatch')
    validate(base,tables)
    def replace(name,index,*,key=None,val=None,row=None):
        t=copy.deepcopy(tables); r,k,v=t[name][index]
        t[name][index]=(r if row is None else row,k if key is None else key,v if val is None else val)
        return t
    def drop(name):
        t=copy.deepcopy(tables); t[name].pop(); return t
    def add(name,row):
        t=copy.deepcopy(tables); t[name].append(row); return t
    z,o=base['zero'],base['one']
    swapped = dict(base,zero=o,one=z)
    cases = [
        ('swap_zero_one',swapped,tables),
        ('flip_nontrivial_add',base,replace('add',1,val=o)),
        ('flip_nontrivial_mul',base,replace('mul',-1,val=z)),
        ('wrong_pair_key',base,replace('add',1,key=pair(z,o))),
        ('missing_row',base,drop('add')),
        ('duplicate_row',base,add('add',tables['add'][0])),
        ('junk_key',base,add('mul',(0,base['W_zero'],z))),
        ('inverse_zero_added',base,add('inv',(pair(z,z),z,z))),
        ('scalar_missing',base,drop('scalar')),
        ('wrong_term_row_encoding',base,replace('term',0,row=0)),
    ]
    result={}
    for name,f,t in cases:
        try:
            validate(f,t)
        except (ValueError,KeyError) as e:
            result[name]=str(e)
        else:
            raise AssertionError('accepted '+name)
    print(json.dumps({'scope':'decoded table mutation, not modified ZFC model or Lean proof',
                      'actual_rows':{n:len(tables[n]) for n in names},
                      'controls_rejected':result}, sort_keys=True,indent=2))
if __name__ == '__main__':
    main()
