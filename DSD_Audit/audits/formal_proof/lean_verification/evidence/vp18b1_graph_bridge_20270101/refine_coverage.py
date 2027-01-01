#!/usr/bin/env python3
"""Attach shape/degeneracy review tags to the 55-field pinned audit.
Manual classification, checked against frozen field identities; no new proof count."""
import argparse,json,hashlib
from pathlib import Path
from collections import Counter
GROUPS={
 'single_graph':'base matdata active value_spaces value_zero assign_domains thresholds term composite',
 'nested_graph':'expr_anchors cfg_anchors assign_maps assign_graphs local_graphs sizes material_ann',
 'paired_key_graph':'local_domains',
 'relational_rows':'material_rel restriction realization role universe channel_pred channels',
 'algebra_specialized':'add mul neg inv W_add W_neg scalar',
 'carrier_or_predicate_set':'field support material expr config kinds roles negligible_kinds expr_adm expr_des cfg_adm coherent boundary psi active_star desc cfg_class active_union W families',
 'distinguished_object':'zero one W_zero',
 'signature_record':'sig'
}
TAGS={
 'ZERO_MODULE':'W W_zero W_add W_neg scalar term composite',
 'SINGLETON_CARRIER':'support material expr config kinds roles W',
 'EMPTY_ELIGIBLE_OR_SYMBOL_FAMILY':'material_rel material_ann negligible_kinds sizes thresholds',
 'GF2_FIELD':'field zero one add mul neg inv',
 'SINGLETON_POINTED_VALUES':'value_spaces value_zero',
 'SINGLETON_CHANNEL':'universe channel_pred channels',
 'EMPTY_SIGNATURE_COMPONENTS':'sig',
 'TWO_FINITE_FAMILIES':'families',
 'SINGLETON_BASE_ENCODING':'base'
}
def main():
 p=argparse.ArgumentParser();p.add_argument('audit',type=Path);p.add_argument('out',type=Path);a=p.parse_args()
 d=json.loads(a.audit.read_text()); rows=d['fields']
 fields={r['field'] for r in rows}
 shape={n:g for g,lst in GROUPS.items() for n in lst.split()}
 assert len(shape)==sum(len(s.split()) for s in GROUPS.values())==55==len(fields)
 assert set(shape)==fields
 assert {n for lst in TAGS.values() for n in lst.split()}<=fields
 out=[]
 for r in rows:
   n=r['field']; tags=sorted(g for g,lst in TAGS.items() if n in lst.split())
   assert ('EMPTY_ELIGIBLE_OR_SYMBOL_FAMILY' in tags)==(r['status']=='VACUOUS_EMPTY')
   out.append({'field':n,'label_node':r['label_node'],'value_node':r['value_node'],
               'prior_status':r['status'],'review_shape':shape[n],
               'pinned_degeneracy_tags':tags})
 data={'status':'MANUAL_SHAPE_AND_DEGENERACY_REVIEW_NOT_PROOF','prior_audit_sha256':hashlib.sha256(a.audit.read_bytes()).hexdigest(),
       'prior_counts':d['counts'],'shape_counts':dict(Counter(r['review_shape'] for r in out)),
       'fields':out,'scope':'Tags nonexhaustive. No untagged field inferred nondegenerate. Shapes are prospective bridge obligations: e.g. empty material_ann/sizes families are not general graph encodings yet; local_graphs has paired (p,k) keys; algebra graphs require tuple domains and field/module laws. No automatic proof promotion.'}
 a.out.write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')
 print(data['shape_counts'])
if __name__=='__main__':main()
