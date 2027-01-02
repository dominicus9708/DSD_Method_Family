from pathlib import Path
import hashlib,re,json,zipfile
w=Path('vp18_work'); b=w/'intake/share_gpt_b18'
h=lambda x:hashlib.sha256(x).hexdigest()
def req(v,msg):
    if not v: raise ValueError(msg)
manifest={}
for l in (b/'MANIFEST.txt').read_text().splitlines():
    m=re.fullmatch(r'([a-f0-9]{64})  (.+)',l)
    if m:
        sha,n=m.groups(); req(h((b/n).read_bytes())==sha,n); manifest[n]=sha
req(len(manifest)==74,'manifest')
req(set(manifest)=={str(f.relative_to(b)) for f in b.rglob('*') if f.is_file() and f.name!='MANIFEST.txt'},'manifest coverage')
direct=json.loads((w/'DIRECT_JOB_EXTRACTION.json').read_text())
pc={}
for l in direct['pcResults']:
    m=re.fullmatch(r'RESULT (\w+) exit=0 secs=(\d+) logsha=([a-f0-9]{64})',l)
    req(m is not None,l); n,secs,sha=m.groups(); req(n not in pc,n); req(h((b/'pc_logs'/f'{n}.log').read_bytes())==sha,n);pc[n]=sha
req(len(pc)==46,'module count')
req(len(list((b/'pc_logs').glob('*.log')))==46,'module files')
combined=b''.join((b/'pc_logs'/f'{n}.log').read_bytes() for n in pc)
req(combined==(b/'pc_logs/ALL_46_CONCAT.txt').read_bytes(),'all concat')
req(combined.decode().splitlines()==direct['roots'],'279 hosted roots')
req(len(direct['roots'])==279,'root count')
req('source mismatches: 0' in direct['pcMeta'],'PC source gate')
z=w/'vp17-realization.zip'
req(h(z.read_bytes())=='30c586f61e06b6e8b0a281868e884c7ee089b66304933cdde62ae576993965c3','hosted zip digest')
with zipfile.ZipFile(z) as f:
    req(f.testzip() is None,'zip CRC')
    host={i.filename:f.read(i.filename) for i in f.infolist() if not i.is_dir()}
mapping=dict(VP13Decode='generic', VP13PinnedDecode='pinned', VP14Transport='transport_generic',VP14PinnedTransport='transport_pinned',VP15Omega='omega',VP15Algebra='algebra',VP15PinnedAlgebra='algebra_pinned',VP16Record='record',VP16Core='core',VP16Assembly='assembly',VP16Typing='typing',VP16TypedJoint='typed_joint',VP17Ambient='ambient',VP17Realization='realization',VP17Concrete='concrete')
matches={}
for n,sha in pc.items():
    path=f'{mapping[n]}.log' if n in mapping else f'logs/{n}.log'
    req(h(host[path])==sha,n+' hosted bytes');matches[n]=path
local={}
for f in (b/'local_logs').rglob('*.log'):
    path=str(f.relative_to(b/'local_logs')).replace('kernel_logs/','logs/')
    req(f.read_bytes()==host[path],path+' local byte mismatch');local[path]=h(f.read_bytes())
req(len(local)==20,'local output count')
for n,p in [('GENERATION_RESULT.json','vp12d_work/GENERATION_RESULT.json'),('RECORD_LABELS_RESULT.json','vp12e_work/RECORD_LABELS_RESULT.json'),('SOURCE_DECODE_RESULT.json','vp16_work/result/SOURCE_DECODE_RESULT.json'),('DESCRIPTOR_CONTROLS.json','vp16_work/result/DESCRIPTOR_CONTROLS.json')]:
    req(host[n]==Path(p).read_bytes(),n)
old=(Path('vp12e_work/result/VP12E_DEPENDENCIES.txt')).read_bytes()
req(b''.join((b/'pc_logs'/f'{n}.log').read_bytes() for n in pc if n.startswith('VP12'))==old,'VP12e 31 concat')
req(h((b/'CLAUDE_VP17_REPLAY_REVIEW.md').read_bytes())==h(Path('upload/CLAUDE_VP17_REPLAY_REVIEW.md').read_bytes()),'review')
out=w/'hosted';out.mkdir(exist_ok=True)
for path,content in host.items():
    dest=out/path;dest.parent.mkdir(exist_ok=True,parents=True);dest.write_bytes(content)
receipt={'status':'VP17_STRICT_KERNEL_PASS_AND_INDEPENDENT_CROSS_REPLAY_MATCH','tested_commit':'38669f9e50a60a5c259b98255d8e0a0c815320c2','hosted_run_id':53107058217,'hosted_job_id':164452509123,'artifact_id':18388487974,'artifact_sha256':h(z.read_bytes()),'hosted_artifact_member_hashes':{n:h(c) for n,c in host.items()},'pc_run_id':53113210535,'pc_job_id':164471560924,'pc_runner':'Dominicus-PC-Scientific-Academic-Platform','pc_actual_job_result_sha256':pc,'pc_vs_hosted_artifact_exact_byte_matches':matches,'hosted_job_root_lines_exact_match':279,'pc_local_comparison_via_hosted':local,'vp12e_31_concat_sha256':h(old),'bundle_sha256':h(Path('upload/share_gpt_b18.zip').read_bytes()),'manifest_payloads':len(manifest),'review_attachment_identical':True,'pc_actual_job_metadata':direct['pcMeta'],'new_vp17_roots':8,'scope':'one pinned witness, 6 ambient premises plus concrete ZFSet inhabitation internal to Lean; not syntactic ZFC proof, not ZFC consistency, not general descriptor correspondence','official_counts_unchanged':True,'nonblind':True}
(w/'VP17_CROSS_REPLAY_RECEIPT.json').write_text(json.dumps(receipt,indent=2)+'\n')
print('verified',len(pc),'PC logs vs direct runner hashes and hosted artifact bytes;',len(local),'local logs vs hosted;',len(direct['roots']),'hosted ordered roots;',len(host),'artifact member hashes;',len(manifest),'bundle payloads')
