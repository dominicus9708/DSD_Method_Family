#!/usr/bin/env python3
"""Finite raw Kuratowski graph / independently computed Option-core differential.
Single expression/config/material/kind/role, two distinct supports and values.
Additional two-material graph restriction cases and malformed relation rows.
Not a general proof, not the actual 333-node VP17 witness."""
import argparse,itertools,json
from pathlib import Path
from functools import lru_cache

def S(*xs):return frozenset(xs)
@lru_cache(None)
def n(i):return S(*(n(j) for j in range(i)))
def pair(a,b):return S(S(a),S(a,b))
def graph(rows):return S(*(pair(a,b) for a,b in rows))
@lru_cache(None)
def unpair(r):
    c={x for y in r for x in y}
    matches=[(a,b) for a in c for b in c if pair(a,b)==r]
    assert len(matches)<=1
    return matches[0] if matches else None
def rows(g):
    return {p for r in g if (p:=unpair(r)) is not None}
def tuple4(p,a,k,r):return pair(p,pair(a,pair(k,r)))
def decode4(row):
    p=unpair(row)
    if p is None:return None
    q=unpair(p[1])
    if q is None:return None
    t=unpair(q[1])
    return (p[0],q[0],*t) if t is not None else None
def member_map(g,i,a):
    return any(k==i and a in v for k,v in rows(g))
def nested(g,i,a,v):
    return any(k==i and (a,v) in rows(t) for k,t in rows(g))
def read_option(g,i,a):
    vs={v for k,t in rows(g) if k==i for x,v in rows(t) if x==a}
    assert len(vs)<=1
    return next(iter(vs)) if vs else None
def test():
    zero,e,p,a,k,r,s0,s1,v1=map(n,range(9))
    values=S(zero,v1)
    checked=core_pass=admitted_pass=undefined=defined_zero=0
    for bits in itertools.product((False,True),repeat=8):
        adm,des,res,real,ca,lc,bc,role=bits
        rst=graph([(e,e)] if res else [])
        rz=graph([(e,p)] if real else [])
        rg=S(tuple4(p,a,k,r)) if role else S()
        for ea,pa,q in itertools.product((None,s0,s1),(None,s0,s1),(None,zero,v1)):
            ed=graph([(e,S(a) if ea is not None else S())])
            pd=graph([(p,S(a) if pa is not None else S())])
            eg=graph([(e,graph([(a,ea)] if ea is not None else []))])
            pg=graph([(p,graph([(a,pa)] if pa is not None else []))])
            qd=graph([(k,S(a) if q is not None else S())])
            qg=graph([(k,graph([(a,q)] if q is not None else []))])
            # Raw interpretation acts on graph membership only.
            rawpsi=(e,e) in rows(rst) and des and (e,p) in rows(rz) and ca and lc and bc
            rawact=member_map(pd,p,a); rawstar=rawpsi and rawact
            rawII=((e,e) not in rows(rst) or
                (adm and all(not nested(eg,e,a,s) or nested(eg,e,a,s) for s in (s0,s1)))) and (not adm or (e,e) in rows(rst))
            rawIII=(e,p) not in rows(rz) or all(not nested(pg,p,a,s) or nested(eg,e,a,s) for s in (s0,s1))
            rawV=not member_map(qd,k,a) or rawstar
            rawcore=(not des or adm) and rawII and rawIII and rawV
            # Independent typed expectation on inputs, no row decoding.
            psi=res and des and real and ca and lc and bc
            active=pa is not None; star=psi and active
            II=(not res or adm) and (not adm or res)
            III=not real or pa is None or ea==pa
            V=q is None or star
            core=(not des or adm) and II and III and V
            assert (rawpsi,rawstar,rawcore)==(psi,star,core)
            assert read_option(eg,e,a)==ea and read_option(pg,p,a)==pa and read_option(qg,k,a)==q
            assert member_map(ed,e,a)==(ea is not None)
            assert member_map(pd,p,a)==(pa is not None)
            assert member_map(qd,k,a)==(q is not None)
            for v in values:
                rawadmit=rawpsi and rawact and nested(qg,k,a,v) and (p,a,k,r) in {decode4(x) for x in rg}
                typed_admit=psi and active and q is not None and q==v and role
                assert rawadmit==typed_admit
                admitted_pass+=rawadmit
            checked+=1;core_pass+=rawcore;undefined+=q is None;defined_zero+=q==zero
    # Two material items; arbitrary source and target partial anchor maps.
    b=n(9);cases=preserved=0
    for x,y,u,v in itertools.product((None,s0,s1),repeat=4):
        source={a:x,b:y};target={a:u,b:v}
        src=graph([(z,w) for z,w in source.items() if w is not None])
        tgt=graph([(z,w) for z,w in target.items() if w is not None])
        raw=rows(tgt)<=rows(src)
        typed=all(w is None or source[z]==w for z,w in target.items())
        assert raw==typed
        if raw:
            assert {z for z,w in rows(tgt)}<={z for z,w in rows(src)}
            assert rows(tgt)=={(z,w) for z,w in rows(src) if target[z] is not None}
        cases+=1;preserved+=raw
    good=tuple4(p,a,k,r);bad={'junk':S(),'truncated':pair(p,a),'wrong_config':tuple4(e,a,k,r),'wrong_material':tuple4(p,e,k,r),'wrong_kind':tuple4(p,a,e,r),'wrong_role':tuple4(p,a,k,e)}
    def role_exact(g):
        return all(decode4(t)==(p,a,k,r) for t in g)
    assert role_exact(S(good))
    assert all(not role_exact(S(good,v)) for v in bad.values())
    return {'status':'FINITE_DIFFERENTIAL_PASS_NOT_GENERAL_PROOF','operational_core_cases':checked,'core_pass_count':core_pass,'candidate_channel_comparisons':checked*len(values),'admitted_count':admitted_pass,'undefined_assignments':undefined,'defined_zero_assignments':defined_zero,'two_material_restriction_cases':cases,'preserved_cases':preserved,'role_row_mutations_rejected':sorted(bad),'scope':'Finite single E/P/M/K/R, two supports, two values including genuine empty-set code as zero; two-material anchor restriction; not an actual VP17 instantiation.'}
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('out',type=Path);a=p.parse_args()
    result=test();a.out.write_text(json.dumps(result,sort_keys=True,indent=2)+'\n');print(json.dumps(result,sort_keys=True))
