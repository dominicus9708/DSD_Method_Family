#!/usr/bin/env python3
"""VP09: independent finite check of V2 section 7.3/7.4 encoding.
Checks actual site subsets, typed assignment/channel records and full families.
No Lean proof or general formation claim is implied.
"""
import argparse
import hashlib
import itertools
import json
from pathlib import Path

V2_EN_SHA256 = "9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7"
SITES = tuple(itertools.product(range(3), repeat=2))
ROLES = ("H", "V", "D")
DIRS = {"N": (-1, 0), "E": (0, 1), "S": (1, 0), "W": (0, -1)}


def encode(subset):
    return sum(2 ** (3 * r + c) for r, c in subset)


def decode(index):
    return frozenset((r, c) for r, c in SITES if (index >> (3 * r + c)) & 1)


def d2():
    sites = set(SITES)
    edges = {tuple(sorted((u, v))) for u, v in itertools.combinations(sites, 2)
             if sum(abs(a-b) for a,b in zip(u,v)) == 1}
    slots = {(r,c,d) for r,c in sites for d in DIRS}
    selected = {(0,0),(1,0)}
    exposed = {(r,c,d) for r,c in selected for d,(dr,dc) in DIRS.items()
               if (r+dr,c+dc) not in selected}
    retained = ({("vertex", x) for x in selected} |
                {("edge", tuple(sorted(selected)))} |
                {("slot", x) for x in exposed})
    universe = ({("vertex", x) for x in sites} |
                {("edge", e) for e in edges} |
                {("slot", s) for s in slots})
    flags = {s: s in exposed for s in slots}
    assert retained <= universe
    assert (len(sites),len(edges),len(slots),len(universe),len(retained)) == (9,12,36,57,9)
    assert sum(flags.values()) == 6
    bc = [all(isinstance(flags[s], bool) for s in exposed),
          all(not flags[s] for s in exposed)]
    expr_adm = {"H","h"}
    expr_des = {"h"}
    restrict = {("H","H"),("h","h"),("H","h")}
    realize = {("h","p")}
    assert expr_des <= expr_adm
    psi = [bool(any(h in expr_des and (h,"p") in realize for H,h in restrict) and b)
           for b in bc]
    assert psi == [True,False]
    return {"material":len(universe),"exposed":len(exposed),"retained":len(retained),
            "blocked":sum(flags.values()),"transmissive":sum(not x for x in flags.values()),
            "describable_configuration_counts":[int(x) for x in psi],
            "boundary_obstruction_single_configuration":bc[0] != bc[1]}


def grid():
    subsets = [frozenset(s) for k in range(10) for s in itertools.combinations(SITES,k)]
    by_index = {encode(s):s for s in subsets}
    assert len(subsets)==len(by_index)==512
    assert set(by_index)==set(range(512))
    assert all(decode(i)==s for i,s in by_index.items())
    material = {("site",s) for s in SITES} | {("carrier",i,r) for i in by_index for r in ROLES}
    active = {i:{("site",s) for s in subset} |
                 {("carrier",i,r) for r in ROLES} for i,subset in by_index.items()}
    assert len(material)==1545 and set.union(*active.values())==material
    # Independent interval form as stated in V2; distinguish role declarations from q.
    declared = {(i,("carrier",i,r),r) for i in by_index for r in ROLES}
    def q(g):
        data={}
        for i in sorted(by_index):
            roles = (ROLES if g or i<125 else ("V",) if i<187
                     else ("H",) if i<506 else ("H","V"))
            for r in roles:
                data[("carrier",i,r)] = (dict(H=1,V=1,D=-2)[r] if g or i<125
                                          else int(i>=252))
        return data
    out={}
    for name,g in (("H",False),("G",True)):
        assigned=q(g)
        channels={(i,a,assigned[a],r) for i,a,r in declared if a in active[i] and a in assigned}
        families={i:{c for c in channels if c[0]==i} for i in by_index}
        local={i:{c[3] for c in fam} for i,fam in families.items()}
        comps={i:sum(c[2] for c in fam) for i,fam in families.items()}
        split={r:sum(c[3]==r for c in channels) for r in ROLES}
        out[name]=(assigned,channels,local,comps,split)
    H,G=out["H"],out["G"]
    mismatch={i for i in by_index if H[2][i]!=G[2][i]}
    vertical={i for i in by_index if "V" in H[2][i] and "H" not in H[2][i]}
    coincidence={i for i in mismatch if H[3][i]==G[3][i]}
    assert all(v==0 for v in G[3].values())
    assert H[4]=={"H":450,"V":193,"D":125}
    assert (len(H[0]),len(G[0]),len(H[1]),len(G[1]))==(768,1536,768,1536)
    assert (len(mismatch),len(vertical),len(coincidence))==(387,62,127)
    assert mismatch==set(range(125,512)) and vertical==set(range(125,187))
    assert coincidence==set(range(125,252))
    return {"subsets":len(subsets),"distinct_indices":len(by_index),"roundtrip_pass":512,
            "material":len(material),"configurations":len(by_index),
            "assignment_domain":{"H":len(H[0]),"G":len(G[0])},
            "admitted_count":{"H":len(H[1]),"G":len(G[1])},
            "role_count":{"H":H[4],"G":G[4]},"mismatch":len(mismatch),
            "vertical_only":len(vertical),"mismatch_composite_coincidence":len(coincidence),
            "domain_cardinality_obstruction":len(H[0])!=len(G[0])}


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--output", required=True, type=Path)
    args=parser.parse_args()
    result={"v2_en_sha256":V2_EN_SHA256, "scope":"finite independent encoding replay; not Lean or general proof",
            "script_sha256":hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
            "d2":d2(),"grid":grid(),"status":"PASS"}
    args.output.write_text(json.dumps(result,indent=2,sort_keys=True)+"\n",encoding="utf-8")


if __name__=="__main__":
    main()
