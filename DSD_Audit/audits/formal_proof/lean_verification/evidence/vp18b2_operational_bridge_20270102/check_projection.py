#!/usr/bin/env python3
"""Source-shape audit for projection fields and right-associated tuple coding.
This is a textual correspondence gate, not the kernel-level VP16 instantiation."""
import argparse,hashlib,json,re
from pathlib import Path
EXPECTED='expr material config kinds roles support expr_adm expr_des restriction realization cfg_adm coherent boundary matdata active expr_anchors cfg_anchors value_spaces value_zero assign_domains assign_maps role'.split()
def compact(x):return re.sub(r'\s+','',x)
def main():
    p=argparse.ArgumentParser()
    for k in ('core','record','audit','out'):p.add_argument(k,type=Path)
    a=p.parse_args();s=a.core.read_text();r=a.record.read_text();x=json.loads(a.audit.read_text())
    block=s.split('structure CoreCodes (U : Type u) where\n',1)[1].split('\ndef InMapped',1)[0]
    fields=[f for ln in block.splitlines() if ln.strip() for f in ln.split(': U')[0].split()]
    assert fields==EXPECTED and len(set(fields))==22
    labels=re.findall(r'^  \| fld_(\w+)$',r,re.M)
    assert len(labels)==len(set(labels))==55
    audit={f['field']:f for f in x['fields']}
    assert set(labels)==set(audit) and set(fields)<=set(labels)
    def tuple_body(z):return compact(z.split('def Tuple4 ',1)[1].split('\n\n',1)[0])
    assert tuple_body(s)==tuple_body(r)
    data={'status':'TEXTUAL_PROJECTION_MATCH_NOT_KERNEL_INSTANTIATION','source_sha256':{k:hashlib.sha256(getattr(a,k).read_bytes()).hexdigest() for k in ('core','record','audit')},
          'projected_count':len(fields),'remaining_count':len(labels)-len(fields),'tuple4_textual_definition_match':True,
          'projected':[{'field':f,'label_node':audit[f]['label_node'],'value_node':audit[f]['value_node']} for f in fields],
          'remaining':[f for f in labels if f not in fields],'scope':'Only operational primitive projection; material signature/interpretation, eligible sizes, field algebra, derived raw closure labels, finite families, term space and actual VP17 specialization not discharged.'}
    a.out.write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')
    print(data['projected_count'],data['remaining_count'])
if __name__=='__main__':main()
