#!/usr/bin/env python3
"""Replay source-clause formula schemata using only =, membership, Boolean
connectives and bounded quantifiers on the explicit finite set diagram.
Pair/tuple/function-graph access are expanded into those primitives.
The DAG reader is shared; no semantic checks from verify_witness are imported.
This is not an unbounded ZFC sequent or Hilbert proof checker.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
from verify_witness import DAG, SOURCE_SHA

class Formula:
    def __init__(self):self.serial=0
    def fresh(self):self.serial+=1;return 'x'+str(self.serial)
    def all(self,s,fn):x=self.fresh();return ('all',x,s,fn(x))
    def ex(self,s,fn):x=self.fresh();return ('ex',x,s,fn(x))
    def eq(self,a,b):return ('eq',a,b)
    def mem(self,a,b):return ('mem',a,b)
    def AND(self,*args):return ('and',*args)
    def OR(self,*args):return ('or',*args)
    def imp(self,a,b):return ('imp',a,b)
    def iff(self,a,b):return ('iff',a,b)
    def sub(self,a,b):return self.all(a,lambda x:self.mem(x,b))
    def singleton(self,s,x):return self.AND(self.mem(x,s),self.all(s,lambda y:self.eq(x,y)))
    def doubleton(self,s,x,y):return self.AND(self.mem(x,s),self.mem(y,s),self.all(s,lambda z:self.OR(self.eq(z,x),self.eq(z,y))))
    def pair(self,s,x,y):
        return self.AND(self.ex(s,lambda u:self.singleton(u,x)),self.ex(s,lambda u:self.doubleton(u,x,y)),
            self.all(s,lambda u:self.OR(self.singleton(u,x),self.doubleton(u,x,y))))
    def tuple(self,s,*xs):
        if len(xs)==2:return self.pair(s,*xs)
        return self.ex(s,lambda u:self.ex(u,lambda tail:self.AND(self.pair(s,xs[0],tail),self.tuple(tail,*xs[1:]))))
    def rel(self,s,*xs):return self.ex(s,lambda z:self.tuple(z,*xs))
    def get(self,g,k,fn):
        return self.ex(g,lambda row:self.ex(row,lambda u:self.ex(u,lambda val:self.AND(self.pair(row,k,val),fn(val)))))
    def get2(self,g,k,l,fn):
        return self.ex(g,lambda row:self.ex(row,lambda a:self.ex(a,lambda key:self.AND(self.pair(key,k,l),
            self.ex(row,lambda b:self.ex(b,lambda val:self.AND(self.pair(row,key,val),fn(val))))))))
    def alls(self,domains,fn):
        if not domains:return fn()
        return self.all(domains[0],lambda x:self.alls(domains[1:],lambda *ys:fn(x,*ys)))
    def exs(self,domains,fn):
        if not domains:return fn()
        return self.ex(domains[0],lambda x:self.exs(domains[1:],lambda *ys:fn(x,*ys)))


def make_formulas(d,f):
    b=Formula();M,E,P,K,R,S=(f[x] for x in ('material','expr','config','kinds','roles','support'));U,C=f['universe'],f['channels'];empty=d.index[frozenset()];W=f['W'];w=f['W_zero']
    def psi(p):
        return b.AND(b.mem(p,f['cfg_adm']),b.mem(p,f['coherent']),b.mem(p,f['boundary']),
                     b.exs([E,E],lambda H,h:b.AND(b.rel(f['restriction'],H,h),b.mem(h,f['expr_des']),b.rel(f['realization'],h,p))))
    def active_star(a):return b.ex(P,lambda p:b.AND(psi(p),b.get(f['active'],p,lambda A:b.mem(a,A))))
    def anchor_restrict(src,dst,domain):
        return b.alls([M,S],lambda a,s:b.iff(b.rel(dst,a,s),b.AND(b.mem(a,domain),b.rel(src,a,s))))
    def restriction(H,h):
        return b.get(f['matdata'],H,lambda MH:b.get(f['matdata'],h,lambda mh:b.AND(b.sub(mh,MH),b.mem(h,f['expr_adm']),
            b.get(f['expr_anchors'],H,lambda ah:b.get(f['expr_anchors'],h,lambda al:anchor_restrict(ah,al,mh))))))
    def realization(h,p):
        return b.get(f['matdata'],h,lambda mh:b.get(f['active'],p,lambda A:b.AND(b.sub(A,mh),
            b.get(f['expr_anchors'],h,lambda ah:b.get(f['cfg_anchors'],p,lambda ap:anchor_restrict(ah,ap,A))))))
    def local(p,a,k,v):
        return b.get2(f['local_graphs'],p,k,lambda g:b.rel(g,a,v))
    def assignment(p,a,k,v):
        return b.AND(b.get(f['active'],p,lambda A:b.mem(a,A)),b.get(f['assign_maps'],k,lambda q:b.rel(q,a,v)))
    def admit(p,a,k,v,r):return b.AND(psi(p),local(p,a,k,v),b.rel(f['role'],p,a,k,r))
    def over_channels(fn):
        return b.alls([P,M,K],lambda p,a,k:b.get(f['value_spaces'],k,lambda V:b.alls([V,R],lambda v,r:fn(p,a,k,v,r))))
    def typed_candidate(c):
        return b.exs([P,M,K],lambda p,a,k:b.get(f['value_spaces'],k,lambda V:b.exs([V,R],lambda v,r:b.tuple(c,p,a,k,v,r))))
    families=f['families'];T=f['term'];Comp=f['composite']
    forms={}
    forms['record_labels']=b.AND(*(b.rel(d.root,k,f[name]) for k,name in zip(d.labels, f)),
        b.all(d.root,lambda row:b.OR(*(b.pair(row,k,f[name]) for k,name in zip(d.labels,f)))))
    forms['empty_signature_and_negligible']=b.AND(*(b.eq(f[n],empty) for n in ['material_rel','material_ann','negligible_kinds','sizes','thresholds']),
        *(b.rel(f['sig'],k,empty) for k in d.labels[:5]),b.all(f['sig'],lambda row:b.OR(*(b.pair(row,k,empty) for k in d.labels[:5]))))
    forms['I']=b.all(E,lambda e:b.imp(b.mem(e,f['expr_des']),b.mem(e,f['expr_adm'])))
    forms['II']=b.AND(b.alls([E,E],lambda H,h:b.imp(b.rel(f['restriction'],H,h),restriction(H,h))),
                       b.all(E,lambda h:b.imp(b.mem(h,f['expr_adm']),b.rel(f['restriction'],h,h))))
    forms['III']=b.alls([E,P],lambda h,p:b.imp(b.rel(f['realization'],h,p),realization(h,p)))
    forms['V']=b.all(K,lambda k:b.get(f['assign_domains'],k,lambda Q:b.all(Q,lambda a:active_star(a))))
    forms['IV']=b.AND(*(b.sub(f[n],P) for n in ['psi','desc','cfg_class']),*(b.sub(f[n],M) for n in ['active_star','active_union']),
                      b.all(P,lambda p:b.AND(*(b.iff(b.mem(p,f[n]),psi(p)) for n in ['psi','desc','cfg_class']))),
                      b.all(M,lambda a:b.AND(*(b.iff(b.mem(a,f[n]),active_star(a)) for n in ['active_star','active_union']))))
    forms['local_graph_restriction']=b.alls([P,M,K],lambda p,a,k:b.get(f['value_spaces'],k,lambda V:b.all(V,lambda v:b.iff(local(p,a,k,v),assignment(p,a,k,v)))))
    forms['VI']=b.AND(b.all(U,typed_candidate),b.sub(C,U),b.sub(f['channel_pred'],U),over_channels(lambda p,a,k,v,r:b.AND(
                 b.rel(U,p,a,k,v,r),b.iff(b.rel(C,p,a,k,v,r),admit(p,a,k,v,r)),b.iff(b.rel(f['channel_pred'],p,a,k,v,r),admit(p,a,k,v,r)))))
    # Source's unbounded powerset-completeness step is handled by the explicit singleton lemma in the proof note.
    # This checks the singleton precondition, enumerated family domain, zero-valued term and composite formulas.
    forms['VII_singleton_case']=b.AND(b.ex(C,lambda c:b.singleton(C,c)),b.singleton(W,w),b.mem(empty,families),
        b.all(C,lambda c:b.AND(b.ex(families,lambda A:b.singleton(A,c)),b.rel(T,c,w))),
        b.all(families,lambda A:b.AND(b.OR(b.eq(A,empty),b.ex(C,lambda c:b.singleton(A,c))),b.rel(Comp,A,w))))
    return forms


def evaluate(ast,nodes):
    counts=Counter();env={}
    def term(t):return env[t] if isinstance(t,str) else t
    def go(x):
        op=x[0];counts[op]+=1
        if op=='eq':return term(x[1])==term(x[2])
        if op=='mem':return term(x[1]) in nodes[term(x[2])]
        if op=='and':return all(go(y) for y in x[1:])
        if op=='or':return any(go(y) for y in x[1:])
        if op=='imp':return not go(x[1]) or go(x[2])
        if op=='iff':return go(x[1])==go(x[2])
        if op in ('all','ex'):
            name=x[1];domain=sorted(nodes[term(x[2])]);need_all=op=='all'
            counts['quantifier_domain_elements']+=len(domain)
            for a in domain:
                env[name]=a;v=go(x[3]);del env[name]
                if v!=need_all:return not need_all
            return need_all
        raise ValueError('unknown logic operator: '+str(op))
    v=go(ast)
    if env:raise ValueError('unbound evaluation state')
    return v,dict(sorted(counts.items()))


def main():
    p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--input',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    if hashlib.sha256(a.source.read_bytes()).hexdigest()!=SOURCE_SHA:raise ValueError('source mismatch')
    raw=a.input.read_bytes();d=DAG(json.loads(raw));f=d.root_fields();forms=make_formulas(d,f)
    rows={}
    for name,ast in forms.items():
        val,counts=evaluate(ast,d.nodes)
        if not val:raise ValueError('bounded clause failed: '+name)
        rows[name]={'true':val,'formula_sha256':hashlib.sha256(json.dumps(ast,separators=(',',':')).encode()).hexdigest(),'logic_evaluation_counts':counts}
    # Mutations of bounded-formula AST, not mutation of ad hoc checker predicates.
    b=Formula();empty=d.index[frozenset()];controls={'false_nonempty_is_empty':b.eq(f['material'],empty),
       'false_every_expression_in_empty':b.all(f['expr'],lambda e:b.mem(e,empty)),
       'false_empty_family_absent':b.iff(b.mem(empty,f['families']),b.eq(f['material'],empty))}
    for name,ast in controls.items():
        val,_=evaluate(ast,d.nodes)
        if val:raise ValueError('false formula accepted: '+name)
    h=next(iter(d.set(f['expr'])));empty_map=d.encode_graph({h:empty})
    mutations=[('I',{'expr_adm':empty}),('II',{'restriction':empty}),('III',{'matdata':empty_map,'expr_anchors':empty_map}),
        ('V',{'expr_des':empty}),('IV',{'psi':empty}),('VI',{'channel_pred':empty}),('VII_singleton_case',{'families':empty})]
    rejects=[]
    for clause,changes in mutations:
        changed=make_formulas(d,{**f,**changes})[clause]
        val,_=evaluate(changed,d.nodes)
        if val:raise ValueError('mutated source-clause formula accepted: '+clause)
        rejects.append(clause)
    result={'schema':'DSD-finite-bounded-clause-evaluation-v1','source_sha256':SOURCE_SHA,'witness_sha256':hashlib.sha256(raw).hexdigest(),
       'formula_count':len(rows),'rows':rows,'false_formula_controls':sorted(controls),'mutated_clause_controls':rejects,'scope':'specialized bounded membership formulas; typing, full field/module equations and extensional DAG validation separately checked by verify_witness; singleton powerset completeness and ZFC derivation external proof obligations'}
    a.output.write_text(json.dumps(result,sort_keys=True,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
