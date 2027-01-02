#!/usr/bin/env python3
"""Finite differential checks of VP18A interface semantics. Not Lean proof.
Uses exhaustive relations, annotation tables, subsets, and typed anchor graphs.
Checks nullary tuples, proper restriction, domain exactness, data mutation,
external codomain, and exact inclusive negligible cutoff."""
from itertools import combinations,product
from fractions import Fraction as F
import json
from pathlib import Path
import argparse

def subsets(x):
    x=tuple(x)
    return [frozenset(s) for i in range(len(x)+1) for s in combinations(x,i)]
def req(v, msg):
    if not v:raise ValueError(msg)
def induced_rel(rows,A):
    return frozenset(t for t in rows if set(t)<=A)
def induced_ann(table,A):
    return {t:v for t,v in table.items() if set(t)<=A}
def check_relation(rows,A,n,local):
    # Independent tuple enumeration, not the restriction producer.
    domain=set(product(sorted(A),repeat=n))
    req(local<=domain,'relation junk tuple')
    req(all((t in local)==(t in rows) for t in domain),'relation mismatch')
def check_annotation(table,A,n,external,local):
    domain=set(product(sorted(A),repeat=n))
    req(set(local)==domain,'annotation domain mismatch')
    req(all(v in external for v in local.values()),'annotation codomain mismatch')
    req(all(local[t]==table[t] for t in domain),'annotation inheritance mismatch')
def check_size(table,zero,threshold):
    req(zero in table,'zero absent')
    req(threshold>0,'threshold not positive')
    req(all(v>=0 and ((v==0)==(k==zero)) for k,v in table.items()),'size conditions')
def statuses(D,q,table,zero,delta,a):
    return (a not in D,a in D and q[a]==zero,a in D and q[a]!=zero and table[q[a]]<=delta)

def main():
    p=argparse.ArgumentParser();p.add_argument('out',type=Path);a=p.parse_args()
    counters={}
    # Nullary and binary ternary test regimes kept deliberately small.
    for n,M in [(0,range(3)),(1,range(3)),(2,range(3)),(3,range(2))]:
        M=frozenset(M);sets=subsets(sorted(M));tuples=list(product(sorted(M),repeat=n))
        chains=[(A,B,C) for A in sets for B in sets for C in sets if C<=B<=A]
        rc=ac=0; ext={0,1}
        for rows in subsets(tuples):
            for A,B,C in chains:
                Arel=induced_rel(rows,A);Brel=induced_rel(Arel,B);Crel=induced_rel(Brel,C)
                check_relation(rows,C,n,Crel)
                req(Crel==induced_rel(rows,C),'relation chain')
                rc+=1
        for out in product(sorted(ext),repeat=len(tuples)):
            table=dict(zip(tuples,out))
            for A,B,C in chains:
                Aann=induced_ann(table,A);Bann=induced_ann(Aann,B);Cann=induced_ann(Bann,C)
                check_annotation(table,C,n,ext,Cann)
                req(Cann==induced_ann(table,C),'annotation chain')
                ac+=1
        counters['arity_'+str(n)]={'material_carrier_size':len(M),'chains':len(chains),'relation_chain_checks':rc,'annotation_chain_checks':ac}
    # Two independent descriptions of anchor identity: encoded graph restriction
    # vs actual domain inclusion and equality of the restricted maps.
    M=range(3);vals=(0,1)
    maps=[(A,dict(zip(sorted(A),ys))) for A in subsets(M) for ys in product(vals,repeat=len(A))]
    anchor_count=0
    for A,f in maps:
        for B,g in maps:
            eq=set(g.items())=={(x,y) for x,y in f.items() if x in B}
            semantic=B<=A and all(f[x]==g[x] for x in B)
            req(eq==semantic,'anchor iff')
            anchor_count+=1
    # Mutation controls: all are genuinely invalid for the declared source.
    R=frozenset({(0,0),(0,1)});A=frozenset({0});T={(0,):0,(1,):1}
    q={0:0,1:1,2:2};D=frozenset(q);tab={0:F(0),1:F(1,2),2:F(2)}
    check_size(tab,0,F(1,2))
    tests={
        'relation_deleted':lambda:check_relation(R,A,2,frozenset()),
        'relation_added':lambda:check_relation(frozenset(),A,2,frozenset({(0,0)})),
        'relation_junk':lambda:check_relation(R,A,2,frozenset({(0,0),(0,1)})),
        'annotation_missing':lambda:check_annotation(T,A,1,{0,1},{}),
        'annotation_mutated':lambda:check_annotation(T,A,1,{0,1},{(0,):1}),
        'annotation_wrong_codomain':lambda:check_annotation(T,A,1,{0,1},{(0,):2}),
        'annotation_junk':lambda:check_annotation(T,A,1,{0,1},T),
        'nullary_row_erased':lambda:check_relation(frozenset({()}),frozenset(),0,frozenset()),
        'nullary_annotation_erased':lambda:check_annotation({():1},frozenset(),0,{0,1},{}),
        'negative_size':lambda:check_size({0:F(0),1:F(-1)},0,F(1)),
        'zero_size_nonzero_value':lambda:check_size({0:F(0),1:F(0)},0,F(1)),
        'nonzero_size_zero_value':lambda:check_size({0:F(1),1:F(2)},0,F(1)),
        'zero_threshold':lambda:check_size(tab,0,F(0)),
        'negative_threshold':lambda:check_size(tab,0,F(-1)),
    }
    rejected=[]
    for name,test in tests.items():
        try:test()
        except ValueError:rejected.append(name)
        else:raise AssertionError('accepted invalid mutation '+name)
    expected=[(False,True,False),(False,False,True),(False,False,False),(True,False,False)]
    actual=[statuses(D,q,tab,0,F(1,2),x) for x in range(4)]
    req(actual==expected,'statuses including non-negligible and undefined')
    # Independent exhaustive small assignment statuses for any domain and q.
    status_cases=0
    for A in subsets(range(3)):
        for ys in product(range(3),repeat=len(A)):
            local=dict(zip(sorted(A),ys))
            for x in range(3):
                s=statuses(A,local,tab,0,F(1,2),x);req(sum(s)<=1,'status collision')
                status_cases+=1
    result={'status':'FINITE_DIFFERENTIAL_CONTROLS_PASS_NOT_KERNEL','arity_checks':counters,'anchor_graph_pairs_checked':anchor_count,'status_cases_checked':status_cases,'status_examples_in_order':['defined_zero','defined_negligible_exact_threshold','defined_non_negligible','undefined'],'status_examples':actual,'mutation_rejections':rejected,'scope':'finite independently enumerated semantics; not general proof and not manuscript/source equivalence'}
    a.out.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
    print('relation checks',sum(v['relation_chain_checks'] for v in counters.values()),'annotation checks',sum(v['annotation_chain_checks'] for v in counters.values()),'anchor pairs',anchor_count,'status cases',status_cases,'rejected',len(rejected))
if __name__=='__main__':main()
