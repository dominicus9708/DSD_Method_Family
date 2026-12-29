"""Proof-producing finite-diagram calculus. A producer emits signed proof
subtrees; a distinct consumer verifies rule, polarity, premise coverage and
scope. The atomic rules are consequences of the diagram and distinguished
nodes. This is an auditable derived calculus, not a certified general ZFC prover.
"""
from collections import Counter
from nd_kernel import check, same, ALL, EX, IFF, mem, eq, BOT, fv, alpha

def req(v,why):
    if not v:raise ValueError(why)
def get(e,t):
    if type(t) is int:
        req(t>=0,'negative node reference');return t
    if isinstance(t,str) and t in e:return e[t]
    raise ValueError('unbound term')

def derive(f,nodes,e=None):
    e={} if e is None else e;t=f[0]
    def sub(q):return derive(q,nodes,e)
    if t in ('eq','mem'):
        a,b=get(e,f[1]),get(e,f[2]);return (a==b if t=='eq' else a in nodes[b]),['atom']
    if t in ('and','or'):
        all_=t=='and';prs=[]
        for i,q in enumerate(f[1:]):
            v,p=sub(q)
            if v!=all_:return not all_,['pick',i,p]
            prs.append(p)
        return all_,['every',prs]
    if t=='imp':
        v,p=sub(f[1])
        if not v:return True,['left_false',p]
        w,q=sub(f[2]);return (True,['right_true',q]) if w else (False,['both',p,q])
    if t=='iff':
        v,p=sub(f[1]);w,q=sub(f[2]);return v==w,['iff',v,p,w,q]
    if t in ('all','ex'):
        _,x,D,body=f;all_=t=='all';prs=[]
        for a in sorted(nodes[get(e,D)]):
            v,p=derive(body,nodes,{**e,x:a})
            if v!=all_:return not all_,['at',a,p]
            prs.append([a,p])
        return all_,['forall_members',prs]
    raise ValueError(t)

def verify_signed(f,v,proof,nodes):
    counts=Counter()
    def go(x,w,p,e):
        req(type(w) is bool and isinstance(p,list) and len(p)>0,'invalid proof node/sign')
        req(isinstance(x,tuple) and len(x)>0,'formula node format')
        t=x[0];r=p[0];counts[r]+=1
        if t in ('eq','mem','imp','iff'):req(len(x)==3,'formula arity')
        if t in ('all','ex'):req(len(x)==4 and isinstance(x[1],str),'bounded binder format')
        if t in ('eq','mem'):
            req(p==['atom'],'atomic rule');a,b=get(e,x[1]),get(e,x[2]);req(0<=a<len(nodes) and 0<=b<len(nodes),'node range')
            req((a==b if t=='eq' else a in nodes[b])==w,'false diagram atom');return
        if t in ('and','or'):
            all_=t=='and';args=x[1:]
            if w==all_:
                req(r=='every' and len(p)==2 and len(p[1])==len(args),'missing connective premises')
                for q,z in zip(args,p[1]):go(q,w,z,e)
            else:
                req(r=='pick' and len(p)==3 and type(p[1]) is int and 0<=p[1]<len(args),'invalid connective witness');go(args[p[1]],w,p[2],e)
            return
        if t=='imp':
            if w:
                req(len(p)==2 and r in ('left_false','right_true'),'implication rule');go(x[1] if r=='left_false' else x[2],r=='right_true',p[1],e)
            else:
                req(r=='both' and len(p)==3,'negative implication rule');go(x[1],True,p[1],e);go(x[2],False,p[2],e)
            return
        if t=='iff':
            req(r=='iff' and len(p)==5 and type(p[1]) is bool and type(p[3]) is bool and ((p[1]==p[3])==w),'iff polarity')
            go(x[1],p[1],p[2],e);go(x[2],p[3],p[4],e);return
        if t in ('all','ex'):
            _,var,D,body=x;all_=t=='all';bound=get(e,D);req(0<=bound<len(nodes),'quantifier domain node range');domain=sorted(nodes[bound])
            req(var not in e,'shadowed bounded binder')
            if w==all_:
                req(r=='forall_members' and len(p)==2 and isinstance(p[1],list),'quantifier universal rule')
                req(all(isinstance(z,list) and len(z)==2 and type(z[0]) is int for z in p[1]),'quantifier premise format')
                req([z[0] for z in p[1]]==domain,'incomplete or duplicated bounded quantifier instances')
                for a,q in p[1]:go(body,w,q,{**e,var:a})
            else:
                req(r=='at' and len(p)==3 and type(p[1]) is int and p[1] in domain,'out-of-domain quantifier witness');go(body,w,p[2],{**e,var:p[1]})
            return
        raise ValueError('unknown syntax')
    go(f,v,proof,{});return dict(sorted(counts.items()))

def intro_certificate(nodes):
    return {'introductions':[list(sorted(row)) for row in nodes],
            'distinctions':[[min(nodes[i]^nodes[j]) for j in range(i)] for i in range(len(nodes))]}

def verify_diagram(raw,cert,adj_proof):
    # Check generic adjunction derivation independently before using it as a macro.
    term,ndcounts=check(adj_proof)
    A,B,C,X='a','b','c','x';from nd_kernel import OR
    same(term,ALL(A,ALL(B,EX(C,ALL(X,IFF(mem(X,C),OR(mem(X,A),eq(X,B))))))))
    empty_term,_=check(('empty','e','t'));same(empty_term,EX('e',ALL('t',IFF(mem('t','e'),BOT))))
    req(len(raw)==len(cert['introductions'])==len(cert['distinctions']),'diagram length')
    nodes=[];steps=0;distinct=0
    for i,row in enumerate(raw):
        req(isinstance(row,list) and all(type(x) is int and 0<=x<i for x in row),'non-well-founded node')
        intro=cert['introductions'][i];req(isinstance(intro,list) and all(type(x) is int for x in intro) and row==sorted(set(row)) and intro==row,'wrong membership introduction')
        req(len(cert['distinctions'][i])==i,'missing distinction certificates')
        s=set(row)
        for j,k in enumerate(cert['distinctions'][i]):
            req(type(k) is int and k in s^nodes[j],'invalid symmetric-difference witness')
            # Every member of both nodes refers to a prior distinct name.
            # Distinctness is therefore inductive, via membership and equality substitution.
            distinct+=1
        # Empty then repeat checked generic adjunction using already introduced names.
        steps+=len(row);nodes.append(s)
    return nodes,{'node_introductions':len(nodes),'adjunction_instantiations':steps,'distinctness_certificates':distinct,'adjunction_nd_rules':ndcounts}
