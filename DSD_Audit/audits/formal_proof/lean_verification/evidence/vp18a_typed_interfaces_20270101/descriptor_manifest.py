#!/usr/bin/env python3
"""Cross-check *coverage* of fixed labels against the decoded witness and source
hashes. Classification is an explicit human audit, not proof of source equivalence.
Run with the pinned sources (EN/KR V2, VP16Record, SOURCE_DECODE_RESULT)."""
import argparse,hashlib,json,re
from collections import Counter
from pathlib import Path
SHA_EN='9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7'
SHA_KR='0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3'
SHA_RECORD='6dfeeec3d2476baf328e40ae404482a54f3caad915b014d5aa33e576f9762088'
SHA_DECODE='1edec695f772f955561ff77d668e2387846200d6b59f5746add6fc3aef97a9d3'
# Fields are exactly those of the prior proof record; mathematical status is
# assigned narrowly. No row means proof of the general descriptor.
GROUPS=[
 ('field zero one add mul neg inv','SPECIALIZED','§2.2, §6.1','actual GF(2) bridge; arbitrary field not transported to raw encoding'),
 ('base','PARTIAL','§2.2, §6.1','exact singleton base graph; arbitrary supplied typed base and support relation not assembled'),
 ('support','SPECIALIZED','§2.2, §6.1','exact singleton membership/nonempty; general base-support extraction open'),
 ('sig','PARTIAL_EMPTY_SIGNATURE','§2.2, §6.1','five empty signature components in pinned coding; general dependent arities, codomains and symbol correspondence open'),
 ('material_rel material_ann','VACUOUS_EMPTY','§2.2; II, III; Prop 4.6(b)','empty record families; VP18A tests generic induced structures, raw encoding bridge remains open'),
 ('material expr config kinds roles','SPECIALIZED','§2.2, §6.1','exact singleton carriers; full arbitrary candidate carriers and dependent universe not assembled'),
 ('value_spaces value_zero','SPECIALIZED','§2.2, §6.1','pinned map, pointed singleton; arbitrary indexed pointed values and exact outer-map typing open'),
 ('negligible_kinds sizes thresholds','VACUOUS_EMPTY','§2.2, §5.1, §6.1','empty eligible kinds; arbitrary size/positive threshold interface not encoded; VP18A tests typed size'),
 ('matdata active expr_anchors cfg_anchors','SPECIALIZED','§2.2; II, III; Prop 4.6(a)','pinned total maps and restriction identities; arbitrary ambient graph interface open; VP18A tests typed anchor'),
 ('expr_adm expr_des cfg_adm coherent boundary','SPECIALIZED','§2.2; I, IV','typed singleton predicates; BC is not exposed boundary attributes'),
 ('restriction realization role','SPECIALIZED','§2.2; II, III, VI','exact tuples and local relations; material inheritance not established in nonempty record'),
 ('assign_domains assign_maps assign_graphs local_domains local_graphs','SPECIALIZED','V; §6.1','pinned global/inner graph and guarded local equivalences; general outer exactness, no junk and typing required'),
 ('psi active_star desc cfg_class active_union','SPECIALIZED','IV; §6.1','pinned definitional closure; psi/active_star auxiliary coordinates, no new primitive'),
 ('universe channel_pred channels','SPECIALIZED','VI; §6.1','singleton exact candidate/admitted channel relations; arbitrary dependent sum and no junk bridge open'),
 ('W W_zero W_add W_neg scalar','SPECIALIZED','VII; §6.1','zero module over GF(2) actual algebra bridge; arbitrary vector space not assembled'),
 ('term families composite','SPECIALIZED','VII; §6.1','zero-term/two finite families/sums subject to minimal omega; general finite sums not bridged')
]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def parse_block(s,name):
    m=re.search(r'def '+name+r' : Label → Fin 333\n(.*?)(?=\ndef |\ntheorem |\n/--)',s,re.S)
    if not m:raise ValueError(name)
    pairs=re.findall(r'\| \.fld_([A-Za-z0-9_]+) => idx([0-9]+)',m[1])
    d={n:int(v) for n,v in pairs}
    if len(d)!=len(pairs):raise ValueError('duplicate '+name)
    return d
def validate(rows,labels,values,decoded):
    names=[r['field'] for r in rows]
    if len(names)!=55 or len(set(names))!=55 or set(names)!=set(labels):raise ValueError('label coverage')
    for r in rows:
        n=r['field']
        if r['label_node']!=labels[n] or r['value_node']!=values[n] or values[n]!=decoded['root_fields'][n] or labels[n]!=decoded['field_label_ordinals'][n]:raise ValueError('node correspondence '+n)
        if r['status']=='VACUOUS_EMPTY' and values[n]!=0:raise ValueError('not empty '+n)
    if set(r['field'] for r in rows if r['status']=='VACUOUS_EMPTY')!={'material_rel','material_ann','negligible_kinds','sizes','thresholds'}:raise ValueError('empty-family classification')
def main():
    p=argparse.ArgumentParser()
    for x in ['en','kr','record','decode','out']:p.add_argument(x,type=Path)
    a=p.parse_args()
    for f,d in [(a.en,SHA_EN),(a.kr,SHA_KR),(a.record,SHA_RECORD),(a.decode,SHA_DECODE)]:
        if sha(f)!=d:raise ValueError('pinned hash mismatch '+str(f))
    s=a.record.read_text();labels=parse_block(s,'labelCode');values=parse_block(s,'valueCode');decoded=json.loads(a.decode.read_text())
    rows=[{'field':n,'label_node':labels[n],'value_node':values[n],'status':status,'source_section':section,'scope_and_gap':gap} for group,status,section,gap in GROUPS for n in group.split()]
    validate(rows,labels,values,decoded)
    import copy
    controls=[]
    for name,mutate in [
        ('drop',lambda r:r.pop()),('duplicate',lambda r:r.append(r[0])),
        ('wrong_label',lambda r:r[0].update(label_node=-1)),
        ('wrong_value',lambda r:r[0].update(value_node=999)),
        ('empty_promotion',lambda r:next(x for x in r if x['field']=='sizes').update(status='SPECIALIZED')),
        ('false_empty',lambda r:next(x for x in r if x['field']=='base').update(status='VACUOUS_EMPTY')),
    ]:
        candidate=copy.deepcopy(rows);mutate(candidate)
        try:validate(candidate,labels,values,decoded)
        except ValueError:controls.append(name)
        else:raise AssertionError('mutation accepted '+name)
    out={'status':'SOURCE_LABEL_COVERAGE_AUDIT_NOT_GENERAL_SEMANTIC_EQUIVALENCE','source_sha256':{'EN':SHA_EN,'KR':SHA_KR,'VP16Record':SHA_RECORD,'SOURCE_DECODE_RESULT':SHA_DECODE},'fields':rows,'counts':dict(Counter(r['status'] for r in rows)),'mutations_rejected':controls,'scope_note':'Classification manually assigned from V2 EN/KR and the fixed VP16 record. All 55 label/value identities checked; not 55 new proofs, no source claim promotion.'}
    a.out.write_text(json.dumps(out,indent=2,sort_keys=True)+'\n')
    print(out['counts'],len(controls),'mutations rejected')
if __name__=='__main__':main()
