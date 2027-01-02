#!/usr/bin/env python3
"""Finite pure-set counterexamples to strengthening a *relation-only* interface
into exact graph coding. Not a counterexample to FAS V2 nor to pinned VP17.
Uses actual Kuratowski pairs, including diagonal pairs, with independent decoding.
"""
from functools import lru_cache
from pathlib import Path
import json,argparse

def S(*items): return frozenset(items)
@lru_cache(None)
def n(i):return S(*(n(j) for j in range(i)))
def pair(a,b):return S(S(a),S(a,b))
def graph(rows):return S(*(pair(a,b) for a,b in rows))
def decode_pair(row):
    # Enumerate candidate coordinates from members of members. Empty rows have
    # no candidates; exact Kuratowski equality is mandatory.
    cs={x for y in row for x in y}
    candidates={(a,b) for a in cs for b in cs if pair(a,b)==row}
    if len(candidates)>1:raise ValueError('ambiguous Kuratowski row')
    return next(iter(candidates)) if candidates else None
def relation(g):
    return {p for r in g if (p:=decode_pair(r)) is not None}
def relation_total(D,R,g):
    rel=relation(g)
    return all(x in D and y in R for x,y in rel) and all(sum(x==a for x,y in rel)==1 for a in D)
def exact_graph_total(D,R,g):
    return all(decode_pair(r) is not None for r in g) and relation_total(D,R,g)
def known_index_inner_total(I,D,R,g):
    rel=relation(g)
    return all(any(k==i and relation_total(D,R,v) for k,v in rel) for i in I)
def exact_outer_inner(I,D,R,g):
    rel=relation(g)
    return (all(decode_pair(r) is not None for r in g) and
        all(k in I and exact_graph_total(D,R,v) for k,v in rel) and
        all(sum(k==i for k,v in rel)==1 for i in I))

def main():
    p=argparse.ArgumentParser();p.add_argument('out',type=Path);a=p.parse_args()
    x,y,z,k,l=map(n,range(1,6));D=S(x);R=S(y);I=S(k)
    good=graph([(x,y)]);junk=good|S(n(0));outside=graph([(k,good),(l,good)])
    duplicate_index=graph([(k,good),(k,graph([(x,z)]))])
    nonpair_outer=graph([(k,good)])|S(n(0))
    clean_outer=graph([(k,good)])
    assert relation(good)==relation(junk)=={(x,y)}
    assert relation_total(D,R,good) and relation_total(D,R,junk)
    assert exact_graph_total(D,R,good) and not exact_graph_total(D,R,junk)
    controls={}
    for name,g in [('outside_index',outside),('duplicate_valid_index',duplicate_index),('nonpair_outer',nonpair_outer)]:
        # The weak known-index existence intentionally models ONLY the
        # per-valid-index existential/inner-typing component. Not all of VP16.
        weak=known_index_inner_total(I,D,R,g);strict=exact_outer_inner(I,D,R,g)
        assert weak and not strict,name
        controls[name]={'weak_known_index_inner_total':weak,'exact_outer_inner':strict}
    assert exact_outer_inner(I,D,R,clean_outer)
    data={'status':'RAW_GRAPH_BOUNDARY_COUNTEREXAMPLES_CONFIRMED_FINITE_NOT_KERNEL',
        'relation_only_total_with_empty_junk_row':{'same_decoded_relation':True,'relation_total':True,'exact_graph_total':False},
        'outer_graph_controls':controls,
        'scope':'These are counterexamples to inferring raw set-graph exactness from individual relation-only or known-index typing predicates, NOT to the complete fixed VP16/VP17 conjunction or the manuscript. Fixed witness exact rows already checked.',
        'required_next':'For general raw-to-typed interface, require all rows genuine Kuratowski pairs, outer domain exactly declared index set, unique outer graph output and exact inner domain/codomain. Apply to all maps, not just positive lookups.'}
    a.out.write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')
    print('1 relation-only junk case + 3 weak outer-typing cases distinguish exact graph conditions')
if __name__=='__main__':main()
