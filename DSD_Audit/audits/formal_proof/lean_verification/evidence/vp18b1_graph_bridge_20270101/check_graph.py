#!/usr/bin/env python3
"""Differential finite pure-set graph checks, independent of Lean.
Enumerate actual HF Kuratowski rows; match an independent function enumerator.
Not an exhaustive proof for arbitrary carriers."""
import argparse,itertools,json
from pathlib import Path
from functools import lru_cache

def S(*xs): return frozenset(xs)
@lru_cache(None)
def n(i): return S(*(n(j) for j in range(i)))
def pair(a,b): return S(S(a),S(a,b))
def graph(ps): return S(*(pair(a,b) for a,b in ps))
def powerset(xs):
    return (S(*ys) for k in range(len(xs)+1) for ys in itertools.combinations(xs,k))
@lru_cache(None)
def unpair(r):
    c={x for y in r for x in y}
    matches=[(a,b) for a in c for b in c if pair(a,b)==r]
    assert len(matches)<=1
    return matches[0] if matches else None
def relation(g):
    return {p for r in g if (p:=unpair(r)) is not None}
def raw_exact(g,D,R):
    p=relation(g)
    return all(unpair(r) is not None for r in g) and all(a in D and b in R[a] for a,b in p) and all(sum(x==a for x,y in p)==1 for a in D)
def functions(D,R):
    D=tuple(D)
    return {graph(zip(D,ys)) for ys in itertools.product(*(R[a] for a in D))}
def run():
    a,b,c,d,e,f=map(n,range(1,7)); junk=n(0)
    X=(a,b); Y=(a,b,c)
    rows=[pair(x,y) for x in X for y in Y]+[pair(d,a),junk]
    candidates=list(powerset(rows))
    cnt=accepted=0
    for D in powerset(X):
        for values in itertools.product(tuple(powerset(Y)),repeat=len(D)):
            R=dict(zip(D,values)); expected=functions(D,R)
            for g in candidates:
                actual=raw_exact(g,D,R); assert actual==(g in expected)
                cnt+=1; accepted+=actual
                if actual:
                    decoded=dict(relation(g))
                    assert set(decoded)==D and graph(decoded.items())==g
    # Dependent outer graph with distinct index-specific domains and ranges.
    I=S(d,e); Ds={d:S(a,b),e:S(c)}; Rs={d:{a:S(a,b),b:S(c)},e:{c:S(a)}}
    goodD=functions(Ds[d],Rs[d]); goodE=functions(Ds[e],Rs[e])
    good_outer={graph(((d,gd),(e,ge))) for gd,ge in itertools.product(goodD,goodE)}
    bad_inner=graph(((a,c),(b,c)))
    all_outer_rows=[pair(d,g) for g in goodD]+[pair(e,g) for g in goodE]+[pair(d,bad_inner),pair(f,next(iter(goodE))),junk]
    nested_count=nested_pass=0
    def nested(g,I,Ds,Rs):
        # Check full outer graph without filtering out unknown index or malformed rows.
        if any(unpair(r) is None for r in g):return False
        p=relation(g)
        return all(k in I and raw_exact(inner,Ds[k],Rs[k]) for k,inner in p) and all(sum(k==i for k,_ in p)==1 for i in I)
    for g in powerset(all_outer_rows):
        actual=nested(g,I,Ds,Rs);assert actual==(g in good_outer)
        nested_count+=1;nested_pass+=actual
        if actual:
            gmap=dict(relation(g))
            for k in I:
                assert graph(relation(gmap[k]))==gmap[k]
            assert graph(gmap.items())==g
    # A dependent range may be empty, a legitimate empty domain has one empty graph.
    assert raw_exact(S(),S(),{}) and not raw_exact(S(),S(a),{a:S()})
    assert nested(S(),S(),{},{}); empty_inner_outer=graph(((d,S()),))
    assert nested(empty_inner_outer,S(d),{d:S()},{d:{}})
    G=graph(((a,b),(b,c)))
    H=graph(((c,a),)); outer=graph(((d,G),(e,H)))
    assert nested(outer,I,Ds,Rs)
    mutation={
       'outer_junk':outer|S(junk),
       'outer_outside_index':outer|graph(((f,H),)),
       'outer_missing_index':graph(((d,G),)),
       'outer_duplicate_valid_index':outer|graph(((d,graph(((a,a),(b,c)))),)),
       'inner_junk':graph(((d,G|S(junk)),(e,H))),
       'inner_missing_input':graph(((d,graph(((a,b),))),(e,H))),
       'inner_extra_input':graph(((d,G|graph(((c,a),))),(e,H))),
       'inner_duplicate_output':graph(((d,G|graph(((a,a),))),(e,H))),
       'inner_wrong_dependent_range':graph(((d,graph(((a,c),(b,c)))),(e,H))),
       'inner_swapped_index':graph(((d,H),(e,G))),
    }
    assert all(not nested(g,I,Ds,Rs) for g in mutation.values())
    return {'status':'FINITE_DIFFERENTIAL_PASS_NOT_GENERAL_PROOF','single_graph_comparisons':cnt,'single_graph_accepted':accepted,
      'dependent_outer_comparisons':nested_count,'dependent_outer_accepted':nested_pass,
      'mutations_rejected':sorted(mutation),'empty_domain_and_index_boundary':True,'scope':'Actual HF pairs, domain size at most 2, range size at most 3, two differently typed nested indices; finite enumeration independent from Lean.'}
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('out',type=Path);a=p.parse_args()
    result=run();a.out.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n');print(json.dumps(result,sort_keys=True))
