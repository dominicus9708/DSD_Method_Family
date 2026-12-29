#!/usr/bin/env python3
"""VP11: explicit specialized source-witness contract. All bounded formula
terms are node references or variables; expansion has only pure first-order
=, ∈, logical connectives and unbounded quantifiers. No new set-theory symbols.
"""
import sys
from pathlib import Path
p=Path(__file__).resolve().parent
for q in (p.parent/'vp10_work',p.parent/'20261229_VP10'):
    if (q/'verify_bounded_formula.py').exists():sys.path.insert(0,str(q));break
from verify_bounded_formula import Formula,make_formulas
from verify_witness import DAG,SOURCE_SHA
import itertools

class B(Formula):
    def NOT(self,a):return ('imp',a,('or',))
    def over(self,doms,fn):return self.alls(doms,fn)
    def exists(self,doms,fn):return self.exs(doms,fn)
    def row_value(self,row,fn):return self.ex(row,lambda u:self.ex(u,fn))
    def typed_map(self,g,D,pred):
        return self.AND(self.all(D,lambda k:self.get(g,k,lambda v:self.AND(pred(k,v),
             self.all(g,lambda row:self.all(row,lambda u:self.all(u,lambda w:self.imp(self.pair(row,k,w),self.eq(v,w)))))))),
             self.all(g,lambda row:self.ex(D,lambda k:self.row_value(row,lambda v:self.AND(self.pair(row,k,v),pred(k,v))))))
    def typed_binary(self,g,X,Y,pred):
        def actual(row,x,y,fn):return self.row_value(row,lambda k:self.AND(self.pair(k,x,y),self.row_value(row,lambda v:self.AND(self.pair(row,k,v),fn(v)))))
        return self.AND(self.alls([X,Y],lambda x,y:self.get2(g,x,y,lambda v:self.AND(pred(x,y,v),
          self.all(g,lambda row:self.all(row,lambda a:self.all(a,lambda k:self.imp(self.pair(k,x,y),self.all(row,lambda b:self.all(b,lambda w:self.imp(self.pair(row,k,w),self.eq(v,w))))))))))),
          self.all(g,lambda row:self.exs([X,Y],lambda x,y:actual(row,x,y,lambda v:pred(x,y,v)))))
    def typed_relation(self,r,domains):return self.all(r,lambda t:self.exs(domains,lambda *xs:self.tuple(t,*xs)))
    def exact_sets(self,a,b):return self.AND(self.sub(a,b),self.sub(b,a))

# Algebraic terms: node/variable or ('operation', argument,...).
# Lookup formulas evaluate the graph, rather than comparing Python lookup values.
def algebra(b,f,left,right):
    def value(t,fn):
        if not isinstance(t,tuple):return fn(t)
        name,*args=t
        if len(args)==1:return value(args[0],lambda x:b.get(f[name],x,fn))
        if len(args)==2:return value(args[0],lambda x:value(args[1],lambda y:b.get2(f[name],x,y,fn)))
        raise ValueError('arity')
    return value(left,lambda x:value(right,lambda y:b.eq(x,y)))

def supplement(d,f):
    b=B();F=f['field'];z=f['zero'];o=f['one'];W=f['W'];w=f['W_zero'];M,E,P,K,R,S=(f[x] for x in ('material','expr','config','kinds','roles','support'));C=f['channels'];fam=f['families'];empty=d.index[frozenset()]
    out={};a=lambda x,y:('add',x,y);m=lambda x,y:('mul',x,y);vadd=lambda x,y:('W_add',x,y);sca=lambda x,y:('scalar',x,y)
    L=lambda x,y:algebra(b,f,x,y)
    out['field_types']=b.AND(b.mem(z,F),b.mem(o,F),b.NOT(b.eq(z,o)),b.typed_binary(f['add'],F,F,lambda x,y,v:b.mem(v,F)),
        b.typed_binary(f['mul'],F,F,lambda x,y,v:b.mem(v,F)),b.typed_map(f['neg'],F,lambda x,v:b.mem(v,F)),
        b.all(F,lambda x:b.imp(b.NOT(b.eq(x,z)),b.get(f['inv'],x,lambda v:b.AND(b.mem(v,F),b.NOT(b.eq(v,z)),
        b.all(f['inv'],lambda row:b.all(row,lambda u:b.all(u,lambda t:b.imp(b.pair(row,x,t),b.eq(t,v))))))))),
        b.all(f['inv'],lambda row:b.ex(F,lambda x:b.AND(b.NOT(b.eq(x,z)),b.ex(F,lambda v:b.AND(b.NOT(b.eq(v,z)),b.pair(row,x,v)))))))
    # Source's field and module equations, explicit 58/20 ground instances.
    field=[];module=[]
    for x in sorted(d.set(F)):
        field.extend((L(u,v) for u,v in [(a(z,x),x),(a(x,z),x),(a(x,('neg',x)),z),(a(('neg',x),x),z),(m(o,x),x),(m(x,o),x),(m(z,x),z),(m(x,z),z)]))
        if x!=z:field.extend([L(m(x,('inv',x)),o),L(m(('inv',x),x),o)])
    for x,y in itertools.product(sorted(d.set(F)),repeat=2):field.extend([L(a(x,y),a(y,x)),L(m(x,y),m(y,x))])
    for x,y,t in itertools.product(sorted(d.set(F)),repeat=3):field.extend([L(a(a(x,y),t),a(x,a(y,t))),L(m(m(x,y),t),m(x,m(y,t))),L(m(x,a(y,t)),a(m(x,y),m(x,t))),L(m(a(x,y),t),a(m(x,t),m(y,t)))])
    out['field_laws']=b.AND(*field)
    out['module_types']=b.AND(b.mem(w,W),b.typed_binary(f['W_add'],W,W,lambda x,y,v:b.mem(v,W)),b.typed_map(f['W_neg'],W,lambda x,v:b.mem(v,W)),b.typed_binary(f['scalar'],F,W,lambda x,y,v:b.mem(v,W)))
    for x in sorted(d.set(W)):module.extend(L(u,v) for u,v in [(vadd(w,x),x),(vadd(x,w),x),(vadd(x,('W_neg',x)),w),(vadd(('W_neg',x),x),w),(sca(o,x),x),(sca(z,x),w)])
    for x,y in itertools.product(sorted(d.set(W)),repeat=2):module.append(L(vadd(x,y),vadd(y,x)))
    for x,y,t in itertools.product(sorted(d.set(W)),repeat=3):module.append(L(vadd(vadd(x,y),t),vadd(x,vadd(y,t))))
    for c,x,y in itertools.product(sorted(d.set(F)),sorted(d.set(W)),sorted(d.set(W))):module.append(L(sca(c,vadd(x,y)),vadd(sca(c,x),sca(c,y))))
    for c,e,x in itertools.product(sorted(d.set(F)),sorted(d.set(F)),sorted(d.set(W))):module.extend([L(sca(a(c,e),x),vadd(sca(c,x),sca(e,x))),L(sca(m(c,e),x),sca(c,sca(e,x)))])
    for c in sorted(d.set(F)):module.append(L(sca(c,w),w))
    out['module_laws']=b.AND(*module)
    out['base_and_predicate_types']=b.AND(b.ex(S,lambda x:b.eq(x,x)),b.rel(f['base'],d.labels[0],S),b.all(f['base'],lambda row:b.pair(row,d.labels[0],S)),
        *(b.sub(f[n],E) for n in ('expr_adm','expr_des')),*(b.sub(f[n],P) for n in ('cfg_adm','coherent','boundary')),
        b.typed_relation(f['restriction'],[E,E]),b.typed_relation(f['realization'],[E,P]),b.typed_relation(f['role'],[P,M,K,R]))
    out['pointed_values']=b.AND(b.typed_map(f['value_spaces'],K,lambda k,V:b.get(f['value_zero'],k,lambda q:b.mem(q,V))),
        b.typed_map(f['value_zero'],K,lambda k,q:b.get(f['value_spaces'],k,lambda V:b.mem(q,V))))
    out['material_and_active_maps']=b.AND(b.typed_map(f['matdata'],E,lambda e,A:b.sub(A,M)),b.typed_map(f['active'],P,lambda p,A:b.sub(A,M)))
    out['anchor_maps']=b.AND(b.typed_map(f['expr_anchors'],E,lambda e,g:b.get(f['matdata'],e,lambda A:b.typed_map(g,A,lambda x,y:b.mem(y,S)))),
        b.typed_map(f['cfg_anchors'],P,lambda p,g:b.get(f['active'],p,lambda A:b.typed_map(g,A,lambda x,y:b.mem(y,S)))))
    out['assignment_map_types']=b.AND(b.typed_map(f['assign_domains'],K,lambda k,Q:b.sub(Q,M)),b.typed_map(f['assign_maps'],K,lambda k,g:b.get(f['assign_domains'],k,lambda Q:b.get(f['value_spaces'],k,lambda V:b.typed_map(g,Q,lambda x,y:b.mem(y,V))))),
        b.typed_map(f['assign_graphs'],K,lambda k,g:b.get(f['assign_maps'],k,lambda q:b.eq(g,q))))
    out['local_domain_graph_types']=b.AND(b.typed_binary(f['local_domains'],P,K,lambda p,k,D:b.get(f['assign_domains'],k,lambda Q:b.get(f['active'],p,lambda A:b.AND(b.sub(D,M),b.all(M,lambda x:b.iff(b.mem(x,D),b.AND(b.mem(x,Q),b.mem(x,A)))))))),
        b.typed_binary(f['local_graphs'],P,K,lambda p,k,g:b.get2(f['local_domains'],p,k,lambda D:b.get(f['value_spaces'],k,lambda V:b.typed_map(g,D,lambda x,y:b.mem(y,V))))))
    out['term_and_composite_types']=b.AND(b.typed_map(f['term'],C,lambda c,t:b.mem(t,W)),b.typed_map(f['composite'],fam,lambda A,t:b.mem(t,W)))
    # Ground equations cover whole carriers only after these exact cardinality and zero conditions.
    two=sorted(d.set(F));out['singleton_profile']=b.AND(b.doubleton(F,*two),b.NOT(b.eq(*two)),*(b.singleton(f[n],next(iter(d.set(f[n])))) for n in ('support','material','expr','config','kinds','roles','W','channels')),
        b.all(K,lambda k:b.get(f['value_spaces'],k,lambda V:b.get(f['value_zero'],k,lambda zz:b.singleton(V,zz)))),
        b.all(C,lambda c:b.rel(f['term'],c,w)),b.all(fam,lambda A:b.rel(f['composite'],A,w)))
    return out,{'field_equations':len(field),'module_equations':len(module)}

def all_formulas(d,f):
    orig=make_formulas(d,f);more,counts=supplement(d,f);return {**orig,**more},counts

# FOL syntax; all bound and diagram variables are named, all constants eliminated.
def connect(op,items):
    items=tuple(items)
    if not items:return ('bot',) if op=='or' else ('imp',('bot',),('bot',))
    if len(items)==1:return items[0]
    m=len(items)//2
    return (op,connect(op,items[:m]),connect(op,items[m:]))
def pure(ast):
    def T(x):return 'd'+str(x) if type(x) is int else x
    op=ast[0]
    if op in ('eq','mem'):return (op,T(ast[1]),T(ast[2]))
    if op in ('all','ex'):
        _,v,s,c=ast;guard=('mem',v,T(s))
        return ('forall',v,('imp',guard,pure(c))) if op=='all' else ('exists',v,('and',guard,pure(c)))
    if op in ('and','or'):return connect(op,(pure(x) for x in ast[1:]))
    if op in ('imp','iff'):return (op,*(pure(x) for x in ast[1:]))
    raise ValueError(op)
def diagram(nodes):
    return tuple(('forall','u'+str(i),('iff',('mem','u'+str(i),'d'+str(i)),connect('or',(('eq','u'+str(i),'d'+str(j)) for j in sorted(row))))) for i,row in enumerate(nodes))
def full_sentence(nodes,forms,unbounded):
    res=connect('and',(*diagram(nodes),*(pure(x) for x in forms.values()),unbounded))
    for i in reversed(range(len(nodes))):res=('exists','d'+str(i),res)
    return res
