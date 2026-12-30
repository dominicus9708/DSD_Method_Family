#!/usr/bin/env python3
"""Run concrete corruptions against the bounded bilingual check and pinned inventory."""
import argparse, copy, json, pathlib, shutil, tempfile
from check_bilingual import compare, run
from compile_registry import compile_registry
P=pathlib.Path
p=argparse.ArgumentParser();p.add_argument('--registry',type=P,required=True);p.add_argument('--inputs',type=P,required=True);p.add_argument('--decision',type=P,required=True);p.add_argument('--out',type=P,required=True);a=p.parse_args()
old={x:(a.inputs/f'FAS_{x}_EDITORIAL_V2.tex').read_text() for x in ('EN','KR')};new={x:(a.inputs/f'FAS_{x}_R01_PROP63_CANDIDATE.tex').read_text() for x in ('EN','KR')};decision=a.decision.read_text()
result={}
def rejects(name,fn):
    try:fn()
    except (ValueError,KeyError,IndexError) as e:result[name]={"rejected":True,"detail":str(e)[:450]}
    else:raise AssertionError('negative accepted: '+name)
def change_once(s,old,new):
    assert old in s, old
    return s.replace(old,new,1)
def source_case(name,find,replace):
    bad=change_once(old['KR'],find,replace);rejects(name,lambda:compare(old['EN'],bad))
assert compile_registry(a.registry)['number_of_reports']==535
assert run(old,new,decision)['status'].startswith('PASS')
source_case('changed_implication',r'\Longrightarrow',r'\Longleftrightarrow')
source_case('changed_existence_quantifier',r'\exists h',r'\forall h')
source_case('changed_source_operator',r'\subseteq',r'\supseteq')
source_case('changed_label',r'\label{sec:axioms}',r'\label{sec:axbad}')
source_case('changed_citation',r'\cite{TarskiLogic}',r'\cite{NoSuchReference}')
source_case('changed_inline_exception_prose','지수 0은','지수 1은')
source_case('removed_basis_vector_name',r'\(e_c\)라 하여','이름을 붙여')
source_case('missing_proof_environment',r'\begin{proof}',r'\begin{remark}')
bad=dict(new);bad['KR']=change_once(new['KR'],'Kwon Dominicus','Other Author')
rejects('candidate_nonproof_change_unpinned',lambda:run(old,bad,decision,pin=False))
bad2=dict(new);bad2['EN']=change_once(new['EN'],r'\Comp_M(\widehat\Phi[F])',r'\Comp_M(F)')
rejects('candidate_changed_formula',lambda:run(old,bad2,decision,pin=False))
# Duplicate/corrupted original report or review evidence must fail before use.
with tempfile.TemporaryDirectory() as tmp:
    dst=P(tmp)/'inputs';dst.mkdir()
    m=json.loads((a.registry/'INPUT_MANIFEST.json').read_text())
    shutil.copy(a.registry/'INPUT_MANIFEST.json',dst/'INPUT_MANIFEST.json')
    for item in m:
        target=dst/item['name'];target.parent.mkdir(parents=True,exist_ok=True);shutil.copy(a.registry/item['name'],target)
    def mutate(name,rel,fn):
        q=dst/rel;b=q.read_bytes();q.write_bytes(fn(b))
        try:rejects(name,lambda:compile_registry(dst))
        finally:q.write_bytes(b)
    mutate('claude_changed_row','B103_535_claude_replay_audit.log',lambda b:b.replace(b'closureIV_unique',b'closureIV_other',1))
    mutate('gpt_duplicate_report','B103_d4baedbf_dependencies.txt',lambda b:b+b.splitlines(keepends=True)[0])
    mutate('changed_review','reviews/A_ADDENDUM_B103_GPT_REVIEW.md',lambda b:b+b'\n')
    mutate('changed_reverse_map','A_REVERSE_DELTA.json',lambda b:b+b'\n')
assert len(result)==14,len(result)
a.out.write_text(json.dumps({"status":"PASS_ALL_NEGATIVE_CONTROLS_REJECTED","count":len(result),"controls":result},sort_keys=True,indent=2,ensure_ascii=False)+'\n')
print('PASS: ',len(result),'negative controls rejected')
