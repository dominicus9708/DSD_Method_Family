#!/usr/bin/env python3
"""VP07: exact finite controls for B05.2, not a general proof.
Two expression, singleton material/config, two kinds with pointed fibres
of sizes 2 and 3, two roles, optional explicit size/threshold, terms over F3.
Enumerates all typed bijections and all 27 term functions before stage 7.
"""
from argparse import ArgumentParser
from itertools import permutations, product
from pathlib import Path
import hashlib, json

SOURCE_SHA = "863997c3c07e139bd5694e914d791a689eb98a0f76cf1c663ee2f2d8b86f8f54"
F = range(3)
E = K = R = range(2)
ZERO = (0,0,0)

def inv(p):
    return tuple(p.index(i) for i in range(len(p)))

def psi(m):
    return (any(d in m["des"] and d in m["real"] for _,d in m["res"])
            and m["admP"] and m["coherent"] and m["boundary"])

def channels(m):
    return {(k,v,r) for k,v in enumerate(m["q"]) if v is not None
            for r in R if psi(m) and (k,r) in m["roles"]}

def valid(m):
    assert m["des"] <= m["admE"]
    assert all((x,x) in m["res"] for x in m["admE"])
    assert all(d in m["admE"] and m["anchors"][e]==m["anchors"][d] for e,d in m["res"])
    assert all(m["anchors"][e]==m["cfgAnchor"] for e in m["real"])
    assert all(v is None or (v in range(m["dims"][k]) and psi(m)) for k,v in enumerate(m["q"]))
    for k,s in enumerate(m["size"]):
        if s is not None:
            assert len(s[0])==m["dims"][k] and s[0][0]==0 and all(x>0 for x in s[0][1:]) and s[1]>=0
    assert set(m["terms"])==channels(m)
    return m

def model(*, anchor=0, des=True, extra=False, boundary=True, q=(1,1),
          size=(( (0,1),1), ((0,1,2),1)), roles=None, terms=None):
    m={"dims":(2,3),"anchors":(anchor,anchor),"cfgAnchor":anchor,
       "admE":set(E),"des":set(E) if des else set(),"res":{(0,0),(1,1)},
       "real":set(E),"admP":True,"coherent":True,"boundary":boundary,
       "q":q,"size":size,"roles":set(product(K,R)) if roles is None else set(roles)}
    if extra: m["res"].add((0,1))
    m["terms"]={c:1 for c in channels(m)} if terms is None else dict(terms)
    return valid(m)

def linear(J):
    return (len(set(J))==3 and all(J[(x+y)%3]==(J[x]+J[y])%3 for x,y in product(F,repeat=2))
            and all(J[(a*x)%3]==a*J[x]%3 for a,x in product(F,repeat=2)))

def cmap(t,c):
    _,kp,vs,rp,_=t
    k,v,r=c
    return kp[k],vs[k][v],rp[r]

def tuples(l,m):
    for ep,kp,rp in product(permutations(E),permutations(K),permutations(R)):
        if any(l["dims"][k]!=m["dims"][kp[k]] for k in K): continue
        values=[[(0,)+p for p in permutations(range(1,l["dims"][k]))] for k in K]
        for vs,J in product(product(*values),product(F,repeat=3)):
            yield ep,kp,vs,rp,J

def sets(l,m):
    out=[set() for _ in range(8)]
    for t in tuples(l,m):
        ep,kp,vs,rp,J=t
        cond=[all(l["anchors"][e]==m["anchors"][ep[e]] for e in E) and l["cfgAnchor"]==m["cfgAnchor"],
              all((e in l["admE"])==(ep[e] in m["admE"]) and (e in l["des"])==(ep[e] in m["des"]) for e in E),
              all(((e,d) in l["res"])==((ep[e],ep[d]) in m["res"]) for e,d in product(E,repeat=2)),
              all((e in l["real"])==(ep[e] in m["real"]) for e in E) and all(l[x]==m[x] for x in ("admP","coherent","boundary")),
              psi(l)==psi(m)]
        s5=True
        for k in K:
            q,v=l["q"][k],m["q"][kp[k]]
            if (q is None)!=(v is None) or (q is not None and vs[k][q]!=v): s5=False
            a,b=l["size"][k],m["size"][kp[k]]
            if (a is None)!=(b is None): s5=False
            elif a is not None and (a[1]!=b[1] or any(a[0][i]!=b[0][vs[k][i]] for i in range(l["dims"][k]))): s5=False
        cond += [s5,all(((k,r) in l["roles"])==((kp[k],rp[r]) in m["roles"]) for k,r in product(K,R)),
                 linear(J) and {cmap(t,c) for c in channels(l)}==channels(m)
                 and all(J[x]==m["terms"].get(cmap(t,c)) for c,x in l["terms"].items())]
        for k,ok in enumerate(cond):
            if not ok: break
            out[k].add(t)
    assert out[3]==out[4]
    return out

def reverse(t,late):
    ep,kp,vs,rp,J=t; ki=inv(kp)
    return inv(ep),ki,tuple(inv(vs[ki[k]]) for k in K),inv(rp),inv(J) if late else ZERO

def compose(t,u):
    e,k,v,r,J=t; ee,kk,vv,rr,K0=u
    return tuple(ee[i] for i in e),tuple(kk[i] for i in k),tuple(tuple(vv[k[j]][i] for i in v[j]) for j in K),tuple(rr[i] for i in r),tuple(K0[i] for i in J)

def relabel(m):
    ep=kp=rp=(1,0); vs=tuple((0,)+tuple(reversed(range(1,n))) for n in m["dims"])
    t=ep,kp,vs,rp,(0,2,1); ki=inv(kp); ei=inv(ep)
    n=dict(m)
    n["dims"]=tuple(m["dims"][ki[k]] for k in K)
    n["anchors"]=tuple(m["anchors"][ei[e]] for e in E)
    for f in ("admE","des","real"): n[f]={ep[e] for e in m[f]}
    n["res"]={(ep[e],ep[d]) for e,d in m["res"]}
    n["q"]=tuple(None if m["q"][ki[k]] is None else vs[ki[k]][m["q"][ki[k]]] for k in K)
    ss=[]
    for k in K:
        i=ki[k]; s=m["size"][i]
        ss.append(None if s is None else (tuple(s[0][v] for v in inv(vs[i])),s[1]))
    n["size"]=tuple(ss)
    n["roles"]={(kp[k],rp[r]) for k,r in m["roles"]}
    n["terms"]={cmap(t,c):t[-1][x] for c,x in m["terms"].items()}
    return valid(n),t

def main():
    p=ArgumentParser();p.add_argument("--source",type=Path,required=True);p.add_argument("--output",type=Path,required=True);args=p.parse_args()
    sha=hashlib.sha256(args.source.read_bytes()).hexdigest();assert sha==SOURCE_SHA
    l=model()
    altered_terms=dict(l["terms"]);altered_terms[(1,1,1)]=2
    pairs={"stage0":(l,model(anchor=1),0),"stage1":(l,model(des=False,q=(None,None)),1),
           "stage2":(l,model(extra=True),2),"stage3":(l,model(boundary=False,q=(None,None)),3),
           "stage5_graph":(l,model(q=(0,1)),5),"stage5_presence":(l,model(size=(None,l["size"][1])),5),
           "stage5_size":(l,model(size=(l["size"][0],((0,3,4),1))),5),
           "stage5_threshold":(l,model(size=(l["size"][0],((0,1,2),2))),5),
           "stage6":(l,model(roles={(0,0),(1,0)}),6),
           "stage7":(l,model(terms=altered_terms),7),"strict":(l,model(),None)}
    results={}; checked_inv=checked_comp=0
    for name,(a,b,expected) in pairs.items():
        aa,ta=relabel(a);bb,tb=relabel(b)
        assert ta in sets(a,aa)[7] and tb in sets(b,bb)[7]
        left,right,co,co_rev=sets(a,b),sets(b,a),sets(aa,bb),sets(bb,aa)
        profiles=[[bool(s) for s in q] for q in (left,right,co,co_rev)]
        assert all(z==profiles[0] for z in profiles)
        branch=next((i for i,s in enumerate(left) if not s),None);assert branch==expected
        for x,y,u,v in ((left,right,ta,tb),(right,left,tb,ta)):
            target=co if x is left else co_rev
            for k in range(8):
                for t in x[k]:
                    assert reverse(t,k==7) in y[k];checked_inv+=1
                    # Endpoint strict inverse must keep its actual J even at early stages.
                    assert compose(compose(reverse(u,True),t),v) in target[k];checked_comp+=1
        results[name]={"branch":branch,"counts":[len(s) for s in left],"reverse_counts":[len(s) for s in right],
                       "conjugated_counts":[len(s) for s in co],"conjugated_reverse_counts":[len(s) for s in co_rev]}
    args.output.write_text(json.dumps({"obligation":"VP07 B052 finite transport","source_sha256":sha,"scope":"finite two-kind control, not general theorem",
        "arbitrary_F3_term_functions":27,"pairs":results,"actual_inverse_checks":checked_inv,"actual_strict_conjugate_checks":checked_comp},indent=2,sort_keys=True)+"\n")
    print("VP07 PASS",checked_inv,checked_comp)
if __name__=="__main__": main()
