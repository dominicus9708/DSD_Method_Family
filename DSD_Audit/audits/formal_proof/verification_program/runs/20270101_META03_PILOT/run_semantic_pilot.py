#!/usr/bin/env python3
"""Bounded semantic-differential pilot for FAS admitted and PAS soundness.
Not a full formation or property model; checks exactly the stated projection.
"""
import argparse, hashlib, itertools, json
from pathlib import Path
BASE=Path("DSD_Audit/audits/formal_proof/lean_verification/DSDFormal")
def req(c,msg):
    if not c: raise RuntimeError(msg)
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
PINS={"Formation.lean":"406e7dfc01277f4fbf599bacdf18fe69a48802c57a86733fec26a1b395f6162a","Property.lean":"28f2b9ee0f80afd67495549a06d9934027e312c56f9a921c9a3a21a05c6e7430"}
def run(repo):
    actual={k:sha(repo/BASE/k) for k in PINS}
    req(actual==PINS,"source pin changed")
    b=(False,True); assignments=(None,0,1)
    # Psi/active at two configurations; one material, quantity, role,
    # shared optional assignment, channel candidate value. Keep only soundV
    # in this projection: a defined assignment implies some active Psi config.
    fs=[]
    for p0,a0,p1,a1,role,v,c in itertools.product(b,b,b,b,b,assignments,(0,1)):
        if v is not None and not ((p0 and a0) or (p1 and a1)):continue
        fs.append(dict(psi0=p0,active0=a0,psi1=p1,active1=a1,role=role,assignment=v,channel_value=c))
    def original(x):
        return x["psi0"] and x["active0"] and x["assignment"]==x["channel_value"] and x["role"]
    fm={
        "omit_psi":lambda x:x["active0"] and x["assignment"]==x["channel_value"] and x["role"],
        "omit_active":lambda x:x["psi0"] and x["assignment"]==x["channel_value"] and x["role"],
        "omit_role":lambda x:x["psi0"] and x["active0"] and x["assignment"]==x["channel_value"],
        "replace_value_equality_by_definedness":lambda x:x["psi0"] and x["active0"] and x["assignment"] is not None and x["role"],
        "undefined_is_zero":lambda x:x["psi0"] and x["active0"] and (0 if x["assignment"] is None else x["assignment"])==x["channel_value"] and x["role"],
        "reject_defined_zero":lambda x:original(x) and x["channel_value"]!=0,
    }
    fas=[]
    for name,check in fm.items():
        differs=[x for x in fs if original(x)!=check(x)]
        req(bool(differs),name)
        w=differs[0];fas.append(dict(mutation=name,mismatches=len(differs),witness=w,reference=original(w),mutant=check(w)))
    ps=[dict(applicable=a,depSat=d,assignment=v) for a,d,v in itertools.product(b,b,assignments)
        if v is None or (a and d)]
    def defined(x):return x["assignment"] is not None
    def both(x):return x["applicable"] and x["depSat"]
    req(all(not defined(x) or both(x) for x in ps),"reference PAS implication")
    w=next(x for x in ps if both(x) and not defined(x))
    zero=next(x for x in ps if defined(x) and x["assignment"]==0)
    vacuous=[x for x in ps if defined(x) and x["assignment"] is None]
    nonvacuous=[x for x in ps if defined(x)]
    req(bool(nonvacuous) and not vacuous,"premise coverage")
    return {"status":"PASS_BOUNDED_DIFFERENTIAL_PILOT","source_sha256":actual,
      "FAS":{"soundV_projected_cases":len(fs),"admitted_cases":sum(original(x) for x in fs),"mutations":fas},
      "PAS":{"sound_projected_cases":len(ps),"reference_defined_premise_witnesses":len(nonvacuous),
        "converse_counterexample":w,
        "strengthened_premise_omits_defined_zero_witness":zero,
        "contradictory_premise_support":len(vacuous)},
      "scope":"Two configurations, abstract Psi, one material/kind/role and assignment carrier {0,1}; property single input and prerequisite truth. This is an exhaustive Boolean projection with soundV or application+dependency constraints, not a complete FAS/PAS model or generic proof. A strengthened or contradictory premise may still yield a true implication; record coverage loss, do not call it a counterexample to that weaker theorem."}
def main():
    p=argparse.ArgumentParser();p.add_argument("--repo",type=Path,required=True);p.add_argument("--out",type=Path,required=True);a=p.parse_args()
    r=run(a.repo);a.out.write_text(json.dumps(r,indent=2,sort_keys=True)+"\n");print(r["status"])
if __name__=="__main__":main()
