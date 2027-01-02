#!/usr/bin/env python3
"""Produce and separately check VP11's exact closed pure-set FOL witness
sentence and proof certificate. The checker never calls derive() on replay.
"""
import argparse,base64,copy,hashlib,json,zlib
from pathlib import Path
from collections import Counter
import sys
sys.setrecursionlimit(10000)
from fol_contract import DAG,SOURCE_SHA,all_formulas,diagram,full_sentence
from nd_kernel import adjacent_proof,singleton_proof,check,same,fv,ALL,EX,IFF,mem,eq,BOT,IMP,H,UI,II,Refl,EXT,ES,PAIR,EE,alpha
from finite_certificate import derive,verify_signed,intro_certificate,verify_diagram,req

def canonical(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=True).encode('ascii')
def sha(b):return hashlib.sha256(b).hexdigest()
def digest(x):return sha(canonical(x))
def packet(x):return base64.b64encode(zlib.compress(canonical(x),9)).decode('ascii')+'\n'
def unpack(p):return json.loads(zlib.decompress(base64.b64decode(p.read_text().strip(),validate=True)))
def nt(x):return tuple(nt(v) for v in x) if isinstance(x,list) else x

def prepare(a):
    req(sha(a.source.read_bytes())==SOURCE_SHA,'source SHA mismatch')
    raw=a.witness.read_bytes();doc=json.loads(raw);d=DAG(doc);f=d.root_fields();forms,eqcounts=all_formulas(d,f)
    e=d.index[frozenset()];cid=next(iter(d.set(f['channels'])));C=f['channels'];B=f['families']
    ds={'emptyD':'d'+str(e),'singleD':'d'+str(C),'familyD':'d'+str(B)}
    _,ub,ctx=singleton_proof('d'+str(e),'d'+str(cid),'d'+str(C),'d'+str(B))
    diags=diagram(d.nodes)
    for label,ref in ds.items():same(ctx[label],diags[int(ref[1:])])
    sentence=full_sentence(d.nodes,forms,ub);req(not fv(sentence),'existential sentence not closed')
    contract={'schema':'DSD-VP11-exact-pure-FOL-v1','source_sha256':SOURCE_SHA,'witness_sha256':sha(raw),'sentence':sentence,
              'bounded_formula_names':list(forms),'scope':'explicit specialized finite-model existential sentence; not a pre-existing pinned source syntax'}
    return doc,d,f,forms,eqcounts,ub,ctx,contract

def produce(a):
    doc,d,f,forms,eqcounts,ub,ctx,contract=prepare(a)
    adj,_=adjacent_proof();sp,_,_=singleton_proof('d'+str(d.index[frozenset()]),'d'+str(next(iter(d.set(f['channels'])))),'d'+str(f['channels']),'d'+str(f['families']))
    pr={}
    for name,ast in forms.items():
        true,p=derive(ast,d.nodes);req(true,'false source clause: '+name);pr[name]={'ast_sha256':digest(ast),'proof':p}
    cert={'schema':'DSD-VP11-derived-proof-v1','formula_sha256':digest(contract),'diagram':intro_certificate(d.nodes),'adjunction':adj,'singleton_powerset':sp,'bounded':pr}
    a.formula.write_text(packet(contract),encoding='ascii');a.certificate.write_text(packet(cert),encoding='ascii')


def rejects(name,fn,out):
    try:fn()
    except (ValueError,TypeError,KeyError,IndexError,AssertionError) as exc:out.append({'mutation':name,'rejected':str(exc)})
    else:raise ValueError('negative control accepted: '+name)


def replay(a):
    doc,d,f,forms,eqcounts,ub,ctx,contract=prepare(a);loaded=unpack(a.formula);cert=unpack(a.certificate)
    req(canonical(loaded)==canonical(contract),'exact existential formula mismatch')
    req(cert['schema']=='DSD-VP11-derived-proof-v1' and cert['formula_sha256']==digest(contract),'certificate target mismatch')
    nodes,stats=verify_diagram(doc['nodes'],cert['diagram'],nt(cert['adjunction']))
    proof_result,ndcounts=check(nt(cert['singleton_powerset']),ctx);same(proof_result,ub)
    req(set(cert['bounded'])==set(forms),'bounded contract coverage mismatch')
    counts={}
    for name,ast in forms.items():
        row=cert['bounded'][name];req(row['ast_sha256']==digest(ast),'formula hash mismatch: '+name)
        counts[name]=verify_signed(ast,True,row['proof'],nodes)
    # Rejection controls: certificate corruption, logic soundness and scope attacks.
    neg=[]
    # Missing and forged finite-diagram distinction evidence.
    broken=copy.deepcopy(cert['diagram']);broken['distinctions'][-1].pop()
    rejects('missing_distinction',lambda:verify_diagram(doc['nodes'],broken,nt(cert['adjunction'])),neg)
    broken2=copy.deepcopy(cert['diagram']);broken2['distinctions'][1][0]=len(nodes)
    rejects('forged_distinction',lambda:verify_diagram(doc['nodes'],broken2,nt(cert['adjunction'])),neg)
    raw=copy.deepcopy(doc['nodes']);raw[1]=[1]
    rejects('cyclic_diagram',lambda:verify_diagram(raw,cert['diagram'],nt(cert['adjunction'])),neg)
    # Invalid finite proofs with an apparently valid rule but missing/duplicated instances.
    vals=sorted(nodes[f['field']]);q=('all','u',f['field'],('eq','u','u'))
    rejects('missing_universal_instance',lambda:verify_signed(q,True,['forall_members',[[vals[0],['atom']]]],nodes),neg)
    rejects('duplicate_universal_instance',lambda:verify_signed(q,True,['forall_members',[[vals[0],['atom']],[vals[0],['atom']]]],nodes),neg)
    rejects('outside_existential_witness',lambda:verify_signed(('ex','u',f['field'],('eq','u','u')),True,['at',len(nodes)-1,['atom']],nodes),neg)
    rejects('false_atom_certificate',lambda:verify_signed(('eq',f['zero'],f['one']),True,['atom'],nodes),neg)
    rejects('unproved_false_implication',lambda:verify_signed(('imp',('eq',f['zero'],f['zero']),('eq',f['zero'],f['one'])),True,['left_false',['atom']],nodes),neg)
    rejects('unbound_formula_variable',lambda:verify_signed(('eq','unknown','unknown'),True,['atom'],nodes),neg)
    rejects('negative_quantifier_domain',lambda:verify_signed(('all','u',-1,('eq','u','u')),True,['forall_members',[]],nodes),neg)
    rejects('oversized_quantifier_domain',lambda:verify_signed(('all','u',len(nodes),('eq','u','u')),True,['forall_members',[]],nodes),neg)
    rejects('unexpected_formula_argument',lambda:verify_signed(('eq',0,0,1),True,['atom'],nodes),neg)
    broken3=copy.deepcopy(cert['diagram']);broken3['introductions'][1]=[False]
    rejects('boolean_node_alias',lambda:verify_diagram(doc['nodes'],broken3,nt(cert['adjunction'])),neg)
    # ND kernel rejects eigenvariable leaks, equality capture, unrelated extensionality premise.
    rejects('forall_eigenvariable_leak',lambda:check(UI('x',H('h')),{'h':mem('x','a')}),neg)
    rejects('exists_eigenvariable_leak',lambda:check(EE(PAIR('a','b','p','t'),'w','h',Refl('w'))),neg)
    rejects('equality_substitution_capture',lambda:check(ES(H('e'),'x',ALL('y',eq('x','y')),H('p')),{'e':eq('a','y'),'p':ALL('y',eq('a','y'))}),neg)
    rejects('extensionality_wrong_premise',lambda:check(EXT('a','b',UI('x',Refl('x')))),neg)
    # A false proof of singleton powerset cannot be supplied by a reflexivity node.
    rejects('singleton_wrong_conclusion',lambda:same(check(Refl('d0'),ctx)[0],ub),neg)
    # Exact source-contract changes must invalidate the pinned formula.
    rejects('sentence_changed',lambda:req(digest({**loaded,'sentence':['bot']})==cert['formula_sha256'],'certificate target mismatch'),neg)
    # Reuse correct proofs on independently mutated clauses; none survives.
    empty=d.index[frozenset()];h=next(iter(d.set(f['expr'])));empty_map=d.encode_graph({h:empty})
    muts=[('I',{'expr_adm':empty}),('II',{'restriction':empty}),('III',{'matdata':empty_map,'expr_anchors':empty_map}),('V',{'expr_des':empty}),('IV',{'psi':empty}),('VI',{'channel_pred':empty}),('VII_singleton_case',{'families':empty})]
    for name,change in muts:
        new=all_formulas(d,{**f,**change})[0][name]
        rejects('mutated_'+name,lambda new=new,name=name:verify_signed(new,True,cert['bounded'][name]['proof'],d.nodes),neg)
    allcounts=Counter()
    for row in counts.values():allcounts.update(row)
    result={'schema':'DSD-VP11-replay-v1','source_sha256':SOURCE_SHA,'witness_sha256':contract['witness_sha256'],'contract_sha256':digest(contract),'sentence_ast_sha256':digest(contract['sentence']),'formula_file_sha256':sha(a.formula.read_bytes()),'certificate_file_sha256':sha(a.certificate.read_bytes()),
        'closed_formula':True,'bounded_formulas':len(forms),'algebra_ground_equations':eqcounts,'bounded_proof_rules_total':sum(allcounts.values()),'bounded_proof_rules':dict(sorted(allcounts.items())),
        'diagram':stats,'singleton_powerset_nd_rules':ndcounts,'singleton_powerset_nd_steps':sum(ndcounts.values()),'negative_controls':neg,
        'status':'PROJECT_DERIVED_CALCULUS_REPLAY_PASS','scope':'exact specialized FOL witness, checked ND adjunction and singleton powerset; finite-diagram and signed bounded proof rules are derived macros with external soundness argument; not third-party/kernel-verified full ZFC formalization'}
    a.output.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n',encoding='utf8')

def main():
    pa=argparse.ArgumentParser();pa.add_argument('mode',choices=['produce','check']);pa.add_argument('--source',type=Path,required=True);pa.add_argument('--witness',type=Path,required=True);pa.add_argument('--formula',type=Path,required=True);pa.add_argument('--certificate',type=Path,required=True);pa.add_argument('--output',type=Path);a=pa.parse_args()
    if a.mode=='produce':produce(a)
    else:req(a.output is not None,'check output required');replay(a)
if __name__=='__main__':main()
