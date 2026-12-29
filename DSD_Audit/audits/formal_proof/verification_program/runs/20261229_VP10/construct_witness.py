#!/usr/bin/env python3
"""Construct a finite pure-set witness for FAS V2 Thm7.1/Cor7.2.
Only frozensets of frozensets are mathematical objects; labels are von Neumann ordinals.
JSON is a topological extensional DAG, not the proof or a new mathematical axiom.
"""
import argparse
import hashlib
import json
from functools import lru_cache
from itertools import product, combinations
from pathlib import Path

SOURCE_SHA = '9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7'
FIELDS = '''field zero one add mul neg inv base support sig material material_rel material_ann expr config kinds roles value_spaces value_zero negligible_kinds sizes thresholds matdata active expr_anchors cfg_anchors expr_adm expr_des restriction realization cfg_adm coherent boundary assign_domains assign_maps role psi active_star desc cfg_class active_union assign_graphs local_domains local_graphs universe channel_pred channels W W_zero W_add W_neg scalar term families composite'''.split()


def S(*xs): return frozenset(xs)
@lru_cache(None)
def n(i): return S(*(n(j) for j in range(i)))
def pair(x,y): return S(S(x),S(x,y))  # Kuratowski

def tup(*xs):
    assert len(xs)>=2
    return pair(xs[0],xs[1] if len(xs)==2 else tup(*xs[1:]))

def graph(rows): return S(*(pair(x,y) for x,y in rows))

def build():
    z,o=n(0),n(1)
    F=S(z,o); fadd=graph((pair(n(i),n(j)),n((i+j)%2)) for i,j in product(range(2),repeat=2))
    fmul=graph((pair(n(i),n(j)),n(i*j)) for i,j in product(range(2),repeat=2))
    fneg=graph([(z,z),(o,o)]); finv=graph([(o,o)])
    s,a,h,p,k,r,v,w=(n(i) for i in range(2,10))
    support=S(s); M,E,P,K,R,V,W=map(S,(a,h,p,k,r,v,w))
    # Empty material signature, represented by five empty symbol/index/codomain maps.
    sig=graph((n(i),S()) for i in range(5))
    base=graph([(z,support)])
    matdata=graph([(h,M)]); active=graph([(p,M)])
    ea=graph([(h,graph([(a,s)]))]); ca=graph([(p,graph([(a,s)]))])
    eadm=edes=E; restr=S(pair(h,h)); realize=S(pair(h,p)); cadm=coh=bound=P
    Q=graph([(k,M)]); q=graph([(k,graph([(a,v)]))]); role=S(tup(p,a,k,r))
    # Actual derived data from the supplied primitive witness, not a preset test verdict.
    psi=S(*(pp for pp in P if any(pair(H,hh) in restr and hh in edes and pair(hh,pp) in realize
                                   and pp in cadm and pp in coh and pp in bound for H,hh in product(E,E))))
    active_lookup={p:M}; assignment_lookup={k:{a:v}}; Q_lookup={k:M}; value_lookup={k:V}
    astar=S(*(item for pp in psi for item in active_lookup[pp])); desc=psi; cfgclass=desc
    aunion=S(*(item for pp in cfgclass for item in active_lookup[pp]))
    qgraphs={kk:graph(assignment_lookup[kk].items()) for kk in K}
    localD={(pp,kk):Q_lookup[kk]&active_lookup[pp] for pp,kk in product(P,K)}
    localG={(pp,kk):graph((aa,assignment_lookup[kk][aa]) for aa in localD[(pp,kk)]) for pp,kk in product(P,K)}
    tuples=[(pp,aa,kk,vv,rr) for pp,aa,kk,rr in product(P,M,K,R) for vv in value_lookup[kk]]
    universe=S(*(tup(*c) for c in tuples))
    admitted=S(*(tup(pp,aa,kk,vv,rr) for pp,aa,kk,vv,rr in tuples
                 if pp in desc and pair(aa,vv) in localG[(pp,kk)] and tup(pp,aa,kk,rr) in role))
    wadd=graph([(pair(w,w),w)]); wneg=graph([(w,w)]); smul=graph((pair(f,w),w) for f in F)
    term=graph((c,w) for c in admitted)
    families=S(*(S(*ss) for i in range(len(admitted)+1) for ss in combinations(admitted,i)))
    composite=graph((family,w) for family in families)  # complete zero-space sum table
    vals=[F,z,o,fadd,fmul,fneg,finv,base,support,sig,M,S(),S(),E,P,K,R,graph([(k,V)]),graph([(k,v)]),
          S(),S(),S(),matdata,active,ea,ca,eadm,edes,restr,realize,cadm,coh,bound,Q,q,role,psi,astar,desc,cfgclass,
          aunion,graph(qgraphs.items()),graph((pair(pp,kk),vv) for (pp,kk),vv in localD.items()),
          graph((pair(pp,kk),vv) for (pp,kk),vv in localG.items()),universe,admitted,admitted,W,w,wadd,wneg,smul,
          term,families,composite]
    assert len(vals)==len(FIELDS)
    return graph((n(i),v) for i,v in enumerate(vals))


def encode(root):
    seen=set()
    def collect(x):
        assert isinstance(x,frozenset)
        if x in seen:return
        seen.add(x)
        for y in x:collect(y)
    collect(root)
    @lru_cache(None)
    def rank(x):return 0 if not x else 1+max(map(rank,x))
    ids={}; nodes=[]
    for k in range(rank(root)+1):
        level=[x for x in seen if rank(x)==k]
        for x in sorted(level,key=lambda x:tuple(sorted(ids[y] for y in x))):
            ids[x]=len(nodes);nodes.append(sorted(ids[y] for y in x))
    return {'schema':'DSD-HF-DAG-v1','source_sha256':SOURCE_SHA,'field_labels':FIELDS,'root':ids[root],'nodes':nodes}


def main():
    p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    if hashlib.sha256(a.source.read_bytes()).hexdigest()!=SOURCE_SHA:raise SystemExit('V2 source hash mismatch')
    a.output.write_text(json.dumps(encode(build()),indent=2,sort_keys=True)+'\n',encoding='utf-8')
if __name__=='__main__':main()
