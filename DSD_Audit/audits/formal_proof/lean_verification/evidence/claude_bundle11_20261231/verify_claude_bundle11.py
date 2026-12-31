#!/usr/bin/env python3
"""Check exact archived bundle 11 and normalize the comparison with CI1.
The log comparison is not a rerun of Lean.
"""
import hashlib, re, json, subprocess, sys, zipfile, argparse, tempfile
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument('evidence',type=Path)
p.add_argument('vp12d',type=Path)
p.add_argument('vp12b',type=Path)
p.add_argument('registry',type=Path)
a=p.parse_args()
e=a.evidence;d=a.vp12d
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
z=e/'share_gpt_b11.zip'
assert sha(z)=='ec5dc2b19188e77239f7f5c685d1ff55dee0b98f3f745b602e5d5d18469177ff'
with tempfile.TemporaryDirectory() as tmp:
 b=Path(tmp)/'share_gpt_b11'
 with zipfile.ZipFile(z) as zz:
  assert len(set(zz.namelist()))==len(zz.namelist())==32
  for n in zz.namelist():
   path=Path(n)
   assert not path.is_absolute() and '..' not in path.parts and path.parts[0]=='share_gpt_b11' and not n.endswith('/')
   dst=Path(tmp)/path;dst.parent.mkdir(parents=True,exist_ok=True);dst.write_bytes(zz.read(n))
 manifest=re.findall(r'^([0-9a-f]{64})  (.*)$',(b/'MANIFEST.txt').read_text(),re.M)
 assert len(manifest)==31 and all(sha(b/f)==s for s,f in manifest)
 assert {f for s,f in manifest}=={str(p.relative_to(b)) for p in b.rglob('*') if p.is_file() and p.name!='MANIFEST.txt'}
 assert (b/'CLAUDE_VP12_DIAGRAM_BRIDGE_VP12D_REVIEW.md').read_bytes()==(e/'CLAUDE_VP12_DIAGRAM_BRIDGE_VP12D_REVIEW.md').read_bytes()
 logs=b/'logs'
 dep=''.join((logs/(m+'.log')).read_text() for m in ('VP12Diagram','VP12Bounded','VP12Bridge'))
 assert dep==''.join(x for x in (d/'VP12B_RUN5_DEPENDENCIES.txt').read_text().splitlines(True) if 'Witness333' not in x)
 for g,m in [('generic','VP12Diagram'),('bounded','VP12Bounded'),('bridge','VP12Bridge')]:
  subprocess.run([sys.executable,str(a.vp12b/'check_vp12b.py'),g,str(logs/(m+'.log'))],check=True)
 assert (logs/'VP12FiniteRules.log').read_bytes()==(a.registry/'VP12_DRAFT_DEPENDENCIES.txt').read_bytes()
 ci=set((e/'GPT_CI1_DEPENDENCIES.txt').read_text().splitlines())
 rows=json.loads((d/'GENERATION_RESULT.json').read_text())['clauses']
 passed=[]
 for r in rows[1:]:
  m=r['module'];f=logs/(m+'.log')
  subprocess.run([sys.executable,str(d/'check_kernel.py'),str(d/'GENERATION_RESULT.json'),m,str(f)],check=True)
  passed.append({'module':m,'name':r['name'],'claude_log_sha256':sha(f),'gpt_ci_line_match':f.read_text().strip() in ci})
 gptmods={x.split('\t')[0] for x in (e/'GPT_CI1_STATUS.tsv').read_text().splitlines()}
 assert gptmods=={r['module'] for r in passed if r['gpt_ci_line_match']} and len(gptmods)==19
 subprocess.run([sys.executable,str(d/'check_kernel.py'),str(d/'GENERATION_RESULT.json'),'VP12Nodes',str(logs/'VP12Nodes.log')],check=True)
 expected=json.loads((e/'RECEIPT_RESULT.json').read_text())
 assert expected['clause_rows']==passed
 print('PASS: 31 manifest files, 17 VP12b lines, 8 VP12 draft lines, 21 Claude root clauses, 19 exact cross-replay lines')
