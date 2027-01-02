#!/usr/bin/env python3
"""Validate Claude bundles 8/9 against frozen GPT registry and VP11 evidence.
Does not certify the full ZFC proof or re-run Claude's environment.
"""
import argparse, base64, collections, hashlib, json, re, zlib
from pathlib import Path

def sha(b): return hashlib.sha256(b).hexdigest()
def canonical(x): return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=True).encode('ascii')
def read(p): return json.loads(p.read_bytes())
def manifest(folder):
    m=next(folder.glob('MANIFEST*.txt'))
    out={}
    for line in m.read_text().splitlines():
        match=re.fullmatch(r'([0-9a-f]{64})  (.+)', line)
        if match:
            h,n=match.groups()
            assert n not in out and Path(n).name==n
            assert sha((folder/n).read_bytes())==h, n
            out[n]=h
    return out
def packet(p):
    return sha(canonical(json.loads(zlib.decompress(base64.b64decode(p.read_bytes())))))
def main():
    a=argparse.ArgumentParser()
    for k in ('bundle8','bundle9','registry','vp10','vp11','gpt-recheck','output'):
        a.add_argument('--'+k,type=Path,required=True)
    a=a.parse_args()
    m8=manifest(a.bundle8);m9=manifest(a.bundle9)
    assert set(m8)=={'CLAUDE_SOURCE_GRADE_REVIEW_B081_B13.md'}
    assert set(m9)=={'CLAUDE_VP10_VP11_REVIEW.md','VP11_CLAUDE_RECHECK_seed1.json','VP11_CLAUDE_RECHECK_seed123_rebuilt.json'}
    orig=(a.vp11/'VP11_RESULT.json').read_bytes()
    one=(a.bundle9/'VP11_CLAUDE_RECHECK_seed1.json').read_bytes()
    assert orig==one==a.gpt_recheck.read_bytes()
    x=json.loads(orig);y=read(a.bundle9/'VP11_CLAUDE_RECHECK_seed123_rebuilt.json')
    diffs={k:{'committed':x[k],'claude_rebuilt':y[k]} for k in x if x[k]!=y[k]}
    assert set(x)==set(y) and set(diffs)=={'formula_file_sha256','certificate_file_sha256'}
    assert x['status']=='PROJECT_DERIVED_CALCULUS_REPLAY_PASS'
    pins={'formula':packet(a.vp11/'FORMULA.zlib.b64'),'certificate':packet(a.vp11/'CERTIFICATE.zlib.b64')}
    assert pins=={'formula':'a79a2949fffbbf01deb3411397eb72822799b286fa02b6266fc0b91d4c6c4d7f','certificate':'a22355a0e00a1c9c8cbaa90acc268ed45354483d09748f9ef342bf2c7319b6f9'}
    assert pins['formula']==x['contract_sha256']
    for k in ('formula','certificate'):
        p=a.vp11/(k.upper()+'.zlib.b64')
        assert sha(p.read_bytes())==x[k+'_file_sha256']
    vp10={n:sha((a.vp10/n).read_bytes()) for n in ('WITNESS.json','VP10_RESULT.json','BOUNDED_RESULT.json')}
    assert all(vp10[n].startswith(h) for n,h in [('WITNESS.json','e9c6a283'),('VP10_RESULT.json','da5b4e6c'),('BOUNDED_RESULT.json','c53a55fb')])
    registry=read(a.registry); rows=registry['rows']
    assert len(rows)==535 and [r['row'] for r in rows]==list(range(1,536))
    pending=[r for r in rows if r['grade_review']=='GPT_PROVISIONAL_CLAUDE_REVIEW_OPEN']
    explicit={*range(333,352),*range(425,448),*range(469,476)}
    group_expected={'B081':{'F':4,'H':1},'B09D2':{'C':23},'B09Grid':{'C':30,'H':2},'B091':{'C':10,'H':3},'B12':{'F':5,'H':16}}
    explicit_expected={'B08':{'C':8,'F':6,'P':4,'H':1},'B11':{'F':11,'H':12},'B13':{'C':5,'H':2}}
    def groups(rs):
        out=collections.defaultdict(collections.Counter)
        for r in rs: out[r['module_group']][r['grade']]+=1
        return dict(out)
    er=[r for r in pending if r['row'] in explicit]; gr=[r for r in pending if r['row'] not in explicit]
    assert len(er)==49 and len(gr)==94 and groups(er)==explicit_expected and groups(gr)==group_expected
    assert all(next(r['grade'] for r in er if r['row']==i)=='P' for i in (338,340,341,342))
    overlay=[{'row':r['row'],'declaration':r['declaration'],'grade':r['grade'],'review':'EXPLICIT_CLAUDE_GPT_ROW_AGREEMENT' if r['row'] in explicit else 'CLAUDE_GPT_MODULE_GRADE_AGREEMENT_ONLY','evidence':'bundle9 §5' if r['row'] in explicit else 'bundle8 verdicts and checks'} for r in pending]
    result={'status':'RECEIPTS_VERIFIED','manifest8':m8,'manifest9':m9,'vp10_committed_hashes':vp10,'vp11_seed1_byte_match_and_GPT_fresh_recheck':True,'vp11_seed123_report_differences':diffs,'canonical_committed_hashes':pins,'claude_rebuilt_decoded_equivalence':'REPORTED_BY_CLAUDE; rebuilt packets not attached','negative_controls_count':len(x['negative_controls']),'registry_input_sha256':sha(a.registry.read_bytes()),'registry_total':535,'grades_unchanged':registry['grade_totals'],'explicit_new_row_agreements':len(er),'module_only_agreements':len(gr),'group_totals':group_expected,'overlay':overlay,'corollary_7_2':'WITNESS_CHECKED + DERIVATION_ARGUMENT_REVIEWED; FORMAL_KERNEL_PROOF_OPEN','bundle8_reverse_links':'18 accepted as proposed, 2 representative changes, 1 OPEN; separate Thm6.17 enrichment. Locator counts are not proof coverage.'}
    a.output.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
if __name__=='__main__': main()
