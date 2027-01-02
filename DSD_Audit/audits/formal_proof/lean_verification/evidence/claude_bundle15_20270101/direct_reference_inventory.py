#!/usr/bin/env python3
"""Count direct DSDFormal constants in frozen META03B theorem Expr types.
This is not the transitive closure, a constant-kind audit, or semantic proof.
"""
import hashlib,json,sys
from collections import defaultdict
from pathlib import Path

LOG_SHA="1cf45cc60e46820040a0595927144d5fc6ec750f32c511e2d2c5ad1955321eba"
def name(x):
    if x[0]=="anon": return ""
    if x[0] in ("str","num"): return (name(x[1])+"."+str(x[2])).lstrip(".")
    raise ValueError("unknown name encoding")
def constants(x):
    if isinstance(x,list):
        if x and x[0]=="const":
            yield name(x[1])
            return
        for item in x:
            yield from constants(item)
def run(path):
    raw=path.read_bytes()
    if hashlib.sha256(raw).hexdigest()!=LOG_SHA: raise ValueError("frozen log hash mismatch")
    rows=[json.loads(line.removeprefix("DSD_TYPE_ROW ")) for line in raw.decode().splitlines()]
    ts=[r for r in rows if r["kind"]=="theorem"]
    ds={r["name"] for r in rows if r["kind"]=="definition"}
    assert len(rows)==550 and len(ts)==535 and len(ds)==15
    refs=defaultdict(set)
    for r in ts:
        for c in constants(r["type"]):
            if c.startswith("DSDFormal."): refs[c].add(r["name"])
    return {"scope":"unique direct DSDFormal constant names in theorem types; does not classify by constant kind or traverse referenced declarations",
           "input_sha256":LOG_SHA,"theorem_types":len(ts),"definition_bodies_selected":len(ds),
           "direct_unique_constants":len(refs),"direct_selected_body_names":len(ds & refs.keys()),
           "direct_other_names":len(refs.keys()-ds),
           "direct_references":[{"name":n,"theorem_count":len(rs),"selected_definition_body":n in ds} for n,rs in sorted(refs.items())]}
if __name__=="__main__":
    log,out=map(Path,sys.argv[1:])
    result=run(log)
    out.write_text(json.dumps(result,indent=2,sort_keys=True)+"\n")
    print({k:v for k,v in result.items() if k!="direct_references"})
