#!/usr/bin/env python3
"""VP01: exact finite checks for FAS Def 2.1/§3 and the b=2 witness.
No third-party dependencies. Predicate enumeration is not a proof over all models.
The typed witness uses the declared field Q and exact fractions; the same explicit
construction over R is treated in the accompanying set-theoretic argument.
"""
from fractions import Fraction
from itertools import product, permutations, combinations
import argparse, hashlib, json, platform
from pathlib import Path

def subsets(xs):
    xs=tuple(xs)
    return [frozenset(c) for k in range(len(xs)+1) for c in combinations(xs,k)]

def require(condition, label):
    if not condition:
        raise AssertionError(label)

def logic():
    rows=[]
    for n in (0,1,2):
        E=tuple(range(n))
        er=subsets(E); rr=subsets(product(E,E))
        counts=dict(total=0, i_id=0, i_id_fail=0, weak=0, weak_fail=0,
                    incoming=0, incoming_fail=0, no_incoming_fail=0,
                    incoming_not_diagonal=0, both_i_ii=0, both_i_ii_fail=0)
        # Uniform condition: for every possible Realize(-,p) and ConfAdm(p)
        # over one unconstrained p, equality iff all described h have an incoming edge.
        uniform_count=0
        for adm,des,res in product(er,er,rr):
            i=des<=adm
            ident=all((h,h) in res for h in adm)
            targets=all(h in adm for H,h in res)
            weak=all((h,h) in res for h in des)
            incoming=all(any((H,h) in res for H in E) for h in des)
            uniform=True
            for realize, flags in product(er,product((False,True),repeat=3)):
                conf=all(flags)
                original=conf and any(h in des and h in realize for H,h in res)
                simplified=conf and bool(des & realize)
                equal=original==simplified
                uniform &= equal
                counts["total"]+=1
                if i and ident:
                    counts["i_id"]+=1
                    counts["i_id_fail"]+=not equal
                if i and ident and targets:
                    counts["both_i_ii"]+=1
                    counts["both_i_ii_fail"]+=not equal
                if weak:
                    counts["weak"]+=1
                    counts["weak_fail"]+=not equal
                if incoming:
                    counts["incoming"]+=1
                    counts["incoming_fail"]+=not equal
                else:
                    counts["no_incoming_fail"]+=not equal
                if incoming and not weak:
                    counts["incoming_not_diagonal"]+=1
            require(uniform==incoming, f"uniform condition n={n} {adm,des,res}")
            uniform_count+=1
        require(counts["total"]==2**(3*n+n*n+3),f"enumeration count n={n}")
        for k in ("i_id_fail","weak_fail","incoming_fail","both_i_ii_fail"):
            require(counts[k]==0,f"{k} n={n}")
        require(uniform_count==2**(2*n+n*n),f"uniform groups n={n}")
        rows.append({"E_size":n,"P_size":1,"uniform_groups":uniform_count,**counts})
    require(sum(r["no_incoming_fail"] for r in rows)>0,"negative control nonempty")
    require(sum(r["incoming_not_diagonal"] for r in rows)>0,"strictly weaker incoming example")
    return rows

def model(E,mat,adm,des,res,real,q,roles):
    M=frozenset(("a","b")); P=frozenset(("p",)); anchors={"a":"sa","b":"sb"}
    act={"p":frozenset(("a",))}
    # Empty material signature; all induced records vacuously inherited.
    # The anchors here are maps restricted from one common M -> Supp(B).
    require(set(mat)==set(E) and all(A<=M for A in mat.values()),"mat typed")
    require(adm<=E and des<=E,"expr predicates typed")
    require(all(H in E and h in E for H,h in res),"Res typed")
    require(all(h in E and p in P for h,p in real),"Realize typed")
    require(set(q)<=M and all(isinstance(v,Fraction) for v in q.values()),"q typed")
    require(all(p in P and a in M and l=="lambda" and r=="rho" for p,a,l,r in roles),"roles typed")
    def anchor(A): return {a:anchors[a] for a in A}
    def restr(f,A): return {a:v for a,v in f.items() if a in A}
    A1=des<=adm
    A2_sound=all(mat[h]<=mat[H] and anchor(mat[h])==restr(anchor(mat[H]),mat[h]) and h in adm for H,h in res)
    A2_identity=all((h,h) in res for h in adm)
    A3=all(act[p]<=mat[h] and anchor(act[p])==restr(anchor(mat[h]),act[p]) for h,p in real)
    # Adm_cfg, LC, BC are all true for the sole p.
    traces={p:sorted((H,h) for H,h in res if h in des and (h,p) in real) for p in P}
    K=frozenset(p for p in P if traces[p])
    Ksimple=frozenset(p for p in P if any(h in des and (h,p) in real for h in E))
    active=frozenset(a for p in K for a in act[p])
    A5=set(q)<=active
    C=frozenset((p,a,l,str(q[a]),r) for p,a,l,r in roles if p in K and a in act[p] and a in q)
    # For this explicit construction F=Q, V=W=Q, zero=0, no negligible kinds.
    # Term map T(c)=assigned value, domain exactly C. Finite sum over all subsets.
    comps=[{"family":sorted(F),"sum":str(sum((Fraction(c[3]) for c in F),Fraction(0)))} for F in subsets(sorted(C))]
    channel_traces=[{"channel":c,"trace":[(H,h,*c) for H,h in traces[c[0]]]} for c in sorted(C)]
    return {"axioms":{"I":A1,"II_sound":A2_sound,"II_identity":A2_identity,"III":A3,"V":A5},
            "Res":sorted(res),"K":sorted(K),"K_simple":sorted(Ksimple),"A":sorted(active),
            "Q":sorted(q),"q":{a:str(v) for a,v in q.items()},"C":sorted(C),"Comp":comps,"Tr":channel_traces,
            "stage_VI_projection":{"Res":sorted(res),"K":sorted(K),"C":sorted(C)}}

def witnesses():
    E=frozenset(("H","h")); mat={"H":frozenset(("a","b")),"h":frozenset(("a",))}
    adm=E; des=frozenset(("h",)); ids=frozenset((x,x) for x in E)
    real=frozenset((("h","p"),)); q={"a":Fraction(1)}; roles=frozenset((("p","a","lambda","rho"),))
    L=model(E,mat,adm,des,ids|{("H","h")},real,q,roles)
    M=model(E,mat,adm,des,ids,real,q,roles)
    require(all(L["axioms"].values()) and all(M["axioms"].values()),"two full witnesses")
    for k in ("K","K_simple","A","Q","q","C","Comp"):
        require(L[k]==M[k],f"fixed downstream {k}")
    require(L["K"]==["p"] and len(L["C"])==1 and {r["sum"] for r in L["Comp"]}=={"0","1"},"nondegenerate")
    require([len(L["Tr"][0]["trace"]),len(M["Tr"][0]["trace"])]==[2,1],"trace split")
    require(L["stage_VI_projection"]!=M["stage_VI_projection"],"Stage VI differs")
    # E1/E2: identity maps for all carriers, value map and J; common mat/act/anchors.
    # Explicit E1/E2 for the identity on expression, material, config, kinds, roles.
    identity_expr={x:x for x in E}
    require(all(mat[x]==mat[identity_expr[x]] for x in E),"E1 identity expression")
    require(all((x in adm)==(identity_expr[x] in adm) and (x in des)==(identity_expr[x] in des) for x in E),"E2 identity")
    relchecks=[]
    for perm in permutations(sorted(E)):
        f=dict(zip(sorted(E),perm))
        image=sorted((f[H],f[h]) for H,h in L["Res"])
        relchecks.append({"expression_map":f,"preserve_reflect_Res":image==M["Res"]})
    require(not any(x["preserve_reflect_Res"] for x in relchecks),"I2 empty independent of other maps")
    # Remove I only; II target admission and identity vacuously true, III true, V empty.
    one=frozenset(("h",)); mt={"h":frozenset(("a",))}
    no_i=model(one,mt,frozenset(),one,frozenset(),real,{},frozenset())
    no_id=model(one,mt,one,one,frozenset(),real,{},frozenset())
    for m,which in ((no_i,"I"),(no_id,"II_identity")):
        require([k for k,v in m["axioms"].items() if not v]==[which],f"only {which} removed")
        require(m["K"]==[] and m["K_simple"]==["p"],f"equivalence fails without {which}")
    # Negative control: even when diagonal is absent, an incoming edge suffices.
    incoming_example=model(E,mat,adm,des,frozenset((("H","H"),("H","h"))),real,q,roles)
    require(incoming_example["K"]==incoming_example["K_simple"]==["p"],"incoming but no diagonal suffices")
    require(not incoming_example["axioms"]["II_identity"] and incoming_example["axioms"]["II_sound"],"incoming example only identity violates")
    return {"L":L,"M":M,"comparison":{"I0_identity_exists":True,"I1_identity_exists":True,
              "I2_expression_permutation_checks":relchecks,"branching_index":2,
              "scope":"I0/I1 mathematical identity witness; finite E bijections exhaust restriction possibility, not infinite value maps"},
            "missing_I":no_i,"missing_II_identity":no_id,"incoming_not_diagonal":incoming_example}

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--output",required=True,type=Path)
    args=parser.parse_args()
    rows=logic()
    result={"work_id":"VP01-20261226","status":"PASS_FINITE_CHECKS_ONLY",
            "source_sha256":"ce7cf295a1581154a4d5d2d125affbd6ffc1041f34c9687711fcebd5b8240bec",
            "python":platform.python_version(),"script_sha256":hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
            "input":"embedded declared exact finite fixtures; no external data or RNG",
            "predicate_rows":rows,"total_predicate_records":sum(r["total"] for r in rows),
            "total_uniform_groups":sum(r["uniform_groups"] for r in rows),
            "witnesses":witnesses(),
            "limits":["not a universal proof","no Lean kernel execution","not full semantic audit","empty material signature; finite formation carriers, rational assigned values/terms and real analogue in argument","no enumeration of infinite value/term maps","not a P53 adapter or physical validation"]}
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(json.dumps(result,indent=2,sort_keys=True)+"\n",encoding="utf-8")
    print(json.dumps({"status":result["status"],"total_predicate_records":result["total_predicate_records"],
                      "total_uniform_groups":result["total_uniform_groups"],
                      "branching_index":result["witnesses"]["comparison"]["branching_index"]},sort_keys=True))

if __name__=="__main__":
    main()
