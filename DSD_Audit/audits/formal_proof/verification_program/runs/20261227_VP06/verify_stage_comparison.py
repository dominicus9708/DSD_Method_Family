#!/usr/bin/env python3
"""VP06: independent finite field controls for V2 Def 6.15 and Thm 6.16.
Finite typed singleton/two-expression models, not a general proof.
All term functions F3 -> F3 enumerated, not just linear maps.
"""
from argparse import ArgumentParser
from itertools import permutations, product
from pathlib import Path
import hashlib
import json

SOURCE_SHA = "9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7"
FIELD = (0, 1, 2)
VALUES = (0, 1)
ROLES = (0, 1)
SUPPORT = ("s0", "s1")


def make_model(*, E=("h",), anchor="s0", des=True, extra_res=False, boundary=True,
               assignment=1, roles=ROLES, terms=(1, 1)):
    # Common base, empty material signature, one material a, one config p,
    # one kind, pointed V={0,1} with distinguished zero, no size declaration.
    assert anchor in SUPPORT
    M = {"E": E, "expr_anchor": {e: anchor for e in E},
         "cfg_anchor": anchor, "admE": set(E), "desE": set(E) if des else set(),
         "res": {(e,e) for e in E}, "real": set(E), "admP": True,
         "coherent": True, "boundary": boundary,
         "assignment": assignment, "roles": frozenset(roles), "terms": {}}
    if extra_res:
        M["res"].add((E[0],E[1]))
    assert primitive_core(M)
    C = admitted(M)
    assert len(terms) == len(C)
    M["terms"] = dict(zip(sorted(C), terms))
    return M


def psi(M):
    return (any(x in M["desE"] and x in M["real"] for H,x in M["res"])
            and M["admP"] and M["coherent"] and M["boundary"])


def primitive_core(M):
    # Anchor maps are defined exactly on the sole material, role predicates
    # reference only their typed carriers; empty signature inheritance vacuous.
    I = M["desE"] <= M["admE"]
    II = (all((e,e) in M["res"] for e in M["admE"]) and
          all(x in M["admE"] and M["expr_anchor"][H] == M["expr_anchor"][x]
              for H,x in M["res"]))
    III = all(M["cfg_anchor"] == M["expr_anchor"][e] for e in M["real"])
    V = M["assignment"] is None or (M["assignment"] in VALUES and psi(M))
    return I and II and III and V and set(M["roles"]) <= set(ROLES)


def admitted(M):
    # 5-coordinate candidates reduce to (value, role) with the other 3 singleton.
    return {(v,r) for v,r in product(VALUES,ROLES)
            if psi(M) and M["assignment"] == v and r in M["roles"]}


def linear_equiv(J):
    return (len(set(J)) == len(FIELD)
            and all(J[(x+y)%3] == (J[x]+J[y])%3 for x,y in product(FIELD,repeat=2))
            and all(J[(a*x)%3] == (a*J[x])%3 for a,x in product(FIELD,repeat=2)))


def compare(L,M):
    assert len(L["E"]) == len(M["E"])
    assert primitive_core(L) and primitive_core(M)
    # M/P/K are singleton; pointed V with two elements has exactly one
    # zero-preserving bijection. Enumerate E/role permutations and EVERY J.
    C, C2 = admitted(L), admitted(M)
    assert set(L["terms"]) == C and set(M["terms"]) == C2
    sets = [set() for _ in range(8)]
    for ep, rp, J in product(permutations(M["E"]),permutations(ROLES),
                              product(FIELD,repeat=len(FIELD))):
        fe = dict(zip(L["E"], ep))
        fr = dict(zip(ROLES,rp))
        token = (ep,rp,J)
        S0 = (all(L["expr_anchor"][e] == M["expr_anchor"][fe[e]] for e in L["E"])
              and L["cfg_anchor"] == M["cfg_anchor"])
        S1 = all((e in L["admE"]) == (fe[e] in M["admE"]) and
                 (e in L["desE"]) == (fe[e] in M["desE"]) for e in L["E"])
        S2 = all(((e,d) in L["res"]) == ((fe[e],fe[d]) in M["res"])
                 for e,d in product(L["E"],repeat=2))
        S3 = (all((e in L["real"]) == (fe[e] in M["real"]) for e in L["E"])
              and all(L[x] == M[x] for x in ("admP","coherent","boundary")))
        S4 = psi(L) == psi(M)  # class equality equivalent for singleton cfg
        S5 = ((L["assignment"] is None) == (M["assignment"] is None)
              and all((L["assignment"] == v) == (M["assignment"] == v) for v in VALUES))
        # Both size status sets explicitly empty.
        S6 = all((r in L["roles"]) == (fr[r] in M["roles"]) for r in ROLES)
        image = {(v,fr[r]) for v,r in C}
        S7 = (linear_equiv(J) and image == C2
              and all(J[L["terms"][v,r]] == M["terms"][v,fr[r]] for v,r in C))
        for k, condition in enumerate((S0,S1,S2,S3,S4,S5,S6,S7)):
            if not condition:
                break
            sets[k].add(token)
    assert all(sets[j+1] <= sets[j] for j in range(7))
    assert sets[3] == sets[4]
    # All or none of the 27 arbitrary J for each fixed earlier reindexing.
    for stage in sets[:7]:
        by_index = {(ep,rp) for ep,rp,_ in stage}
        assert len(stage) == len(by_index)*(len(FIELD)**len(FIELD))
    branch = next((k for k,s in enumerate(sets) if not s),None)
    return {"comparison_counts":[len(s) for s in sets],
            "branch":branch, "early_term_independence": all(
                len(s)==len({(ep,rp) for ep,rp,_ in s})*27 for s in sets[:7]),
            "I3_I4_equal": sets[3] == sets[4],
            "nested": all(sets[k+1] <= sets[k] for k in range(7)),
            "source_channels":len(C),"target_channels":len(C2)}


def main():
    p = ArgumentParser()
    p.add_argument("--source",type=Path,required=True)
    p.add_argument("--output",type=Path,required=True)
    args = p.parse_args()
    sha = hashlib.sha256(args.source.read_bytes()).hexdigest()
    assert sha == SOURCE_SHA
    L = make_model()
    pairs = {
        "stage0": (L,make_model(anchor="s1"),0),
        "stage1": (L,make_model(des=False,assignment=None,terms=()),1),
        "stage2": (make_model(E=("H","h")),make_model(E=("H","h"),extra_res=True),2),
        "stage3": (L,make_model(boundary=False,assignment=None,terms=()),3),
        "stage5": (L,make_model(assignment=0),5),
        "stage6": (L,make_model(roles=(0,),terms=(1,)),6),
        "stage7": (L,make_model(terms=(1,2)),7),
        "strict": (L,make_model(),None),
    }
    results = {}
    for name,(left,right,expected) in pairs.items():
        fwd,rev = compare(left,right),compare(right,left)
        assert fwd["branch"] == rev["branch"] == expected
        results[name] = {"forward":fwd,"reverse":rev}
    # Field F3 has 27 functions; exactly two linear automorphisms.
    nlinear = sum(linear_equiv(j) for j in product(FIELD,repeat=3))
    assert nlinear == 2
    result = {"obligation":"VP06 B05.1 staged finite controls",
              "source_sha256":sha,"field":"F3","arbitrary_term_functions":3**3,
              "linear_term_equivalences":nlinear,
              "scope":"finite typed controls, no general theorem or B03 Lean witness claim",
              "pairs":results}
    args.output.write_text(json.dumps(result,sort_keys=True,indent=2)+"\n",encoding="utf-8")
    print("VP06 finite staged comparisons PASS")
if __name__ == "__main__":
    main()
