"""Independent V2 §7.3 boundary checker. No Claude attachment reconstruction.
Exact D2 finite projection; explicit support completion for all potential slots
and edge items, with supplied boundary marks as in V2."""
import argparse
from itertools import combinations, product
import json
from pathlib import Path

SOURCE_SHA = "9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7"
DIRECTIONS = ((-1,0),(1,0),(0,-1),(0,1))

def evaluate():
    sites = set(product(range(3), repeat=2))
    S = {(0,0),(1,0)}
    vertices = {("vertex",x) for x in sites}
    edges = {("edge",tuple(sorted((x,y)))) for x,y in combinations(sites,2)
             if sum(abs(i-j) for i,j in zip(x,y))==1}
    slots = {("slot",x,d) for x,d in product(sites,DIRECTIONS)}
    full = vertices|edges|slots
    rstar = ("edge",tuple(sorted(S)))
    exposed = {("slot",x,d) for x,d in product(S,DIRECTIONS)
               if tuple(i+j for i,j in zip(x,d)) not in S}
    retained = {("vertex",x) for x in S}|{rstar}|exposed
    # Records are supplied (the set of blocked sites is specified by V2).
    mark = {x:"blocked" if x in exposed else "transmissive" for x in slots}
    anchor = {x:("support",)+x for x in full}
    incidence = {(x,("vertex",y)) for x in edges for y in x[1]} | {
        (x,("vertex",x[1])) for x in slots}
    def induced(A):
        return ({k:v for k,v in anchor.items() if k in A},
                {pair for pair in incidence if set(pair)<=A},
                {k:v for k,v in mark.items() if k in A})
    expr = {"H":full,"h":retained}
    cfg = {"p":retained}
    adm_e = {"H","h"}
    des_e = {"h"}
    res = {("H","H"),("H","h"),("h","h")}
    real = {("h","p")}
    assert des_e<=adm_e
    for a,b in res:
        assert expr[b]<=expr[a] and b in adm_e
        aa,ai,am=induced(expr[a]);ba,bi,bm=induced(expr[b])
        assert ba=={k:v for k,v in aa.items() if k in expr[b]}
        assert bi=={pair for pair in ai if set(pair)<=expr[b]}
        assert bm=={k:v for k,v in am.items() if k in expr[b]}
    for a,p in real:
        assert cfg[p]<=expr[a]
        assert induced(cfg[p])==induced(expr[a])  # h and p coincide in V2 witness
    assert {(e,e) for e in adm_e}<=res
    def regime(allowed, assignment, roles):
        bc={p:all(v in allowed for v in induced(A)[2].values()) for p,A in cfg.items()}
        des={p for p in cfg if bc[p] and any(h in des_e and (h,p) in real for _,h in res)}
        active=set().union(*(cfg[p] for p in des))
        assert set(assignment)<=active  # V
        admitted={("p",a,"lambda_E",v,"rho_H") for a,v in assignment.items()
                  if "p" in des and a in cfg["p"] and ("p",a) in roles}
        terms={c:1 for c in admitted}
        sums=sorted(sum(terms[c] for c in f) for n in range(len(admitted)+1)
                    for f in combinations(admitted,n))
        # Cumulative actual shared record coordinates, no hard-coded True.
        records=[(full,{e:induced(A) for e,A in expr.items()},{p:induced(A) for p,A in cfg.items()}),
                 (adm_e,des_e),res,(real,set(cfg),set(cfg),bc), (des,active),
                 assignment,roles,(admitted,terms,sums)]
        return dict(bc=bc,des=des,active=active,assignment=assignment,
                    admitted=admitted,sums=sums,records=records)
    plus=regime({"blocked","transmissive"},{rstar:1},{("p",rstar)})
    minus=regime({"transmissive"},{},set())
    repaired=regime({"blocked","transmissive"},{},set())
    def identity_profile(l,r):
        return {f"I{k}":l["records"][:k+1]==r["records"][:k+1] for k in range(8)}
    def first_false(profile):
        return next(k for k in range(8) if not profile[f"I{k}"])
    profile=identity_profile(plus,minus)
    alt_profile=identity_profile(plus,repaired)
    assert len(cfg)==1 and plus["bc"]!=minus["bc"]  # any config bijection is id
    assert len(plus["assignment"])!=len(repaired["assignment"])  # any material/kind bijection fails
    assert first_false(profile)==3 and first_false(alt_profile)==5
    assert len(full)==57 and len(exposed)==6 and len(retained)==9
    assert len([m for m in mark.values() if m=="blocked"])==6
    result=dict(source_sha256=SOURCE_SHA,material_universe=len(full),grid_vertices=len(vertices),
                grid_nearest_neighbor_edges=len(edges),potential_boundary_slots=len(slots),
                retained_material_items=len(retained),exposed_boundary_slots=len(exposed),
                blocked_slots=sum(v=="blocked" for v in mark.values()),
                transmissive_slots=sum(v=="transmissive" for v in mark.values()),
                restriction_edges=len(res),realization_edges=len(real),
                plus_bc=plus["bc"]["p"],minus_bc=minus["bc"]["p"],
                plus_describable_configs=len(plus["des"]),minus_describable_configs=len(minus["des"]),
                plus_active_material=len(plus["active"]),minus_active_material=len(minus["active"]),
                plus_global_assignment_edges=len(plus["assignment"]),minus_global_assignment_edges=len(minus["assignment"]),
                plus_admitted_channels=len(plus["admitted"]),minus_admitted_channels=len(minus["admitted"]),
                plus_composite_values=plus["sums"],minus_composite_values=minus["sums"],
                stage_comparison_nonempty=profile,first_branch_index=first_false(profile),
                negative_bc_repaired_first_branch_index=first_false(alt_profile),
                invalid_minus_assignment_detected=not {rstar}<=minus["active"],
                note="Actual finite data, identity maps and singleton/cardinality obstruction; no general Lean proof.")
    return result

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--historical',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args()
    old=json.loads(a.historical.read_text(encoding='utf-8'))
    actual=evaluate()
    keys=sorted(set(old)&set(actual)-{'source_sha256'})
    mismatches={k:[old[k],actual[k]] for k in keys if old[k]!=actual[k]}
    assert not mismatches, mismatches
    actual['substantive_historical_fields_compared']=keys
    actual['substantive_historical_mismatches']=mismatches
    a.output.write_text(json.dumps(actual,sort_keys=True,indent=2)+'\n',encoding='utf-8')

if __name__=='__main__': main()
