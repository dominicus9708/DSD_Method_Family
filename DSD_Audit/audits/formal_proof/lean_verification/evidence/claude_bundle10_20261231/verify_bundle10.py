#!/usr/bin/env python3
import argparse,hashlib,json,re
from pathlib import Path
def sha(b):return hashlib.sha256(b).hexdigest()
def main():
    p=argparse.ArgumentParser()
    for n in ('bundle','bounded-log','bounded-source','report','generated-lean','output'):
        p.add_argument('--'+n,type=Path,required=True)
    a=p.parse_args()
    pins={}
    for line in (a.bundle/'MANIFEST.txt').read_text().splitlines():
        m=re.fullmatch(r'([0-9a-f]{64})  ([^/]+)',line)
        if m:
            h,n=m.groups()
            if sha((a.bundle/n).read_bytes())!=h or n in pins:raise ValueError('manifest mismatch '+n)
            pins[n]=h
    expected={'CLAUDE_VP12_REVIEW.md','VP12Bounded_claude_strict.log','VP12Clauses_combined_strict_time.log','VP12c_INTAKE_claude_seed1.json','VP12c_INTAKE_claude_seed123.json','vp12c_name_alignment_check.py'}
    if set(pins)!=expected:raise ValueError('manifest coverage')
    if (a.bundle/'VP12Bounded_claude_strict.log').read_bytes()!=a.bounded_log.read_bytes():raise ValueError('bounded log mismatch')
    for seed in (1,123):
        if (a.bundle/f'VP12c_INTAKE_claude_seed{seed}.json').read_bytes()!=a.report.read_bytes():raise ValueError('intake mismatch')
    r=json.loads(a.report.read_bytes())
    if len(r['clauses'])!=22 or not all(x['roundtrip'] and x['evaluation'] for x in r['clauses']):raise ValueError('intake failure')
    if sha(a.generated_lean.read_bytes())!=r['generated_lean_sha256']:raise ValueError('generated source mismatch')
    b='\n'.join(l for l in a.bounded_source.read_text().splitlines() if not l.startswith('#print axioms'))
    c='\n'.join(l for l in a.generated_lean.read_text().splitlines() if l!='import VP12Bounded')
    combined=(b+'\n\n'+c+'\n').encode()
    ch=sha(combined)
    if ch!='8c57f39ccdec6429c08b68855bc5684a3d5e77f5f2c2aec82b920ee0e37aacb7':raise ValueError('combined source mismatch')
    out={'status':'RECEIPT_AND_REPLAY_MATCH','manifest':pins,'bounded_log_byte_match':True,'intake_report_byte_match_both_seeds':True,'generated_lean_sha256':r['generated_lean_sha256'],'combined_reconstructed_sha256':ch,'combined_reconstructed_bytes':len(combined),'scope':'Claude reported strict elaboration; reconstructed source matches reported hash prefix; elapsed-time log received, no full compiler exit transcript provided. Not kernel evaluation of 22 clauses.'}
    a.output.write_text(json.dumps(out,indent=2,sort_keys=True)+'\n')
if __name__=='__main__':main()
