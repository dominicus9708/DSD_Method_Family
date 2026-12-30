#!/usr/bin/env python3
"""Deterministic prospective overlay for the 2026-12-31 Notion text report.
Does not claim receipt of bundle 8 or modify historical grade records.
"""
import argparse, copy, hashlib, json, pathlib
P=pathlib.Path
p=argparse.ArgumentParser();p.add_argument('--input',type=P,required=True);p.add_argument('--registry',type=P,required=True);p.add_argument('--out',type=P,required=True);a=p.parse_args()
d=json.loads(a.input.read_text());r=json.loads(a.registry.read_text());names={x['declaration']:x for x in r['rows']}
if len(names)!=535 or r['sha256']!='05519a980f890542d5e0074608724b67f2b93cc5f37793de172e1bf9c43b7360':raise ValueError('wrong registered inventory')
new=copy.deepcopy(d['delta'])
if len(new)!=21 or new['Corollary 7.2']['status']!='OPEN_NO_LEAN_LINK':raise ValueError('unexpected reverse registry')
original={k:list(v['representatives']) for k,v in new.items()}
if original['Definition 6.1']!=['B10D.descriptor_carriers','B10D.descriptor_components','B10D.descriptor_unique']:raise ValueError('unexpected Def 6.1 old representatives')
new['Definition 6.1']['representatives']=['B10D.descriptor_carriers','B103.descriptor_complete_projections','B10D.descriptor_unique','B10D.descriptor_desc_iff']
new['Definition 6.1']['scope']='Typed descriptor projection, retains all previous carrier information and adds explicit derived predicate. Not literal ZFC tuple.'
new['Theorem 6.20']['representatives']=['B08.static_closure_i','B12.static_closure_ii_full','B08.static_closure_iii','B102.stage_four_record_eq','B102.stage_six_record_eq','B102.stage_seven_record_eq','B081.static_closure_iv_full','B08.static_closure_v']
new['Theorem 6.20']['scope']='Representatives organized by clauses (i)–(v); old partial declaration remains P. Combined typed scope, not one complete ZFC theorem.'
for k,v in new.items():
    v['report_status']='OPEN_NO_LEAN_LINK' if k=='Corollary 7.2' else ('CLAUDE_REPORTED_ACCEPT_WITH_REPRESENTATIVE_CHANGE' if k in ['Definition 6.1','Theorem 6.20'] else 'CLAUDE_REPORTED_ACCEPT')
    v['source_original_status']=v.pop('status')
    v['previous_representatives']=original[k]
    # Separate receipt from reported acceptance, do not obscure old scope.
    v['receipt']='BUNDLE8_PENDING' if k!='Corollary 7.2' else 'NOT_APPLICABLE'
    v['before_scope']=d['delta'][k]['scope']
    if k not in ['Definition 6.1','Theorem 6.20','Corollary 7.2']:
        v['scope']=v['scope'].replace('Claude review OPEN.','Claude acceptance reported; raw bundle pending.').replace('Claude source review OPEN.','Claude acceptance reported; raw bundle pending.')
existing={'Theorem 6.17':{'existing_historical_representative':'L03.stage_three_psi_iff','add_representatives':['B10D.stage_four_determined','B10D.stage_six_determined','B10D.stage_seven_determined','B102.stage_four_record_eq','B102.stage_six_record_eq','B102.stage_seven_record_eq'],'scope':'Clause (i) enhancement; retains already linked locator and other clause evidence. Not counted as one of 21 delta rows.'}}
def resolve(ns):
    hits=[n for n in names if n.endswith('.'+ns)]
    if len(hits)!=1:raise ValueError('unknown/ambiguous name '+ns)
    return hits[0]
for v in new.values():
    v['registered_representatives']=[resolve(n) for n in v['representatives']]
for v in existing.values():
    v['registered_additions']=[resolve(n) for n in v['add_representatives']]
    resolve(v['existing_historical_representative'])
counts={g:r['by_module'][g] for g in ['B081','B09D2','B09Grid','B091','B11','B12','B13']}
expected={'B081':{'F':4,'H':1},'B09D2':{'C':23},'B09Grid':{'C':30,'H':2},'B091':{'C':10,'H':3},'B11':{'F':11,'H':12},'B12':{'F':5,'H':16},'B13':{'C':5,'H':2}}
if counts!=expected:raise ValueError('aggregate grade mismatch')
result={'status':'NOTION_REPORTED_AGREEMENT_REPRESENTATIVES_CHECKED_RAW_BUNDLE8_PENDING','notion_source':'https://app.notion.com/p/44281f51e7fa80a1aaa6f75592039e6a','title':'Claude — B081~B13 원문 충실성·등급 검토 완료 / 역방향 21행 판정 (2026-12-31)','previous_delta_sha256':hashlib.sha256(a.input.read_bytes()).hexdigest(),'registry_sha256':hashlib.sha256(a.registry.read_bytes()).hexdigest(),'delta':new,'existing_locator_enrichment':existing,'group_grade_reported_agreement':counts,'B11_B13_new_row_assignments':'Aggregate grades agree; the new 30 row-by-row assignments in current GPT registry were not explicitly independently reviewed by this report.','B08_individual_grade':'No new explicit disposition on earlier F/P two-declaration distinction; preserve historical GPT provisional grades.','counts':{'original_delta':21,'reported_accept_unchanged':18,'reported_accept_representative_change':2,'open_direct_lean_link':1,'existing_locator_enrichment_not_new':1,'proposed_or_reported_linked_if_final':79,'total_locators':80,'resolved_representative_refs_in_delta':sum(len(v['registered_representatives']) for v in new.values())},'scope':'Notion reply reports source/grade agreement in typed scopes, and no manuscript mathematical defect. Raw bundle 8 not yet delivered/verified. Does not declare ZFC formalization or final manuscript adoption.'}
a.out.write_text(json.dumps(result,indent=2,sort_keys=True,ensure_ascii=False)+'\n')
print(result['status'],result['counts'])
