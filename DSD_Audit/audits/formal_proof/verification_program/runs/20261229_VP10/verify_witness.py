#!/usr/bin/env python3
"""Independent verifier: interprets finite extensional DAGs by node membership.
Does not import the constructor or use its frozenset recursion or source-side lookups.
This checks one pure finite witness, not a ZFC proof calculus.
"""
import argparse
import copy
import hashlib
import itertools
import json
from pathlib import Path

SOURCE_SHA='9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7'
LABELS=('field zero one add mul neg inv base support sig material material_rel material_ann expr config kinds roles value_spaces value_zero negligible_kinds sizes thresholds matdata active expr_anchors cfg_anchors expr_adm expr_des restriction realization cfg_adm coherent boundary assign_domains assign_maps role psi active_star desc cfg_class active_union assign_graphs local_domains local_graphs universe channel_pred channels W W_zero W_add W_neg scalar term families composite').split()

class Rejected(ValueError): pass

def need(p,label):
    if not p:raise Rejected(label)

def powerset(xs):
    return {frozenset(t) for i in range(len(xs)+1) for t in itertools.combinations(sorted(xs),i)}

class DAG:
    def __init__(self,doc):
        need(doc['schema']=='DSD-HF-DAG-v1' and doc['source_sha256']==SOURCE_SHA,'schema/source')
        need(doc['field_labels']==LABELS,'field label schema')
        self.nodes=[];self.index={};self.rank=[]
        for i,row in enumerate(doc['nodes']):
            need(isinstance(row,list) and all(type(x) is int and 0<=x<i for x in row),'well-founded node references')
            need(row==sorted(set(row)),'canonical membership list')
            self.append(row,allow_existing=False)
        self.original_n=len(self.nodes);self.root=doc['root']
        need(type(self.root) is int and 0<=self.root<self.original_n,'valid root')
        reached=set(); todo=[self.root]
        while todo:
            i=todo.pop()
            if i not in reached:reached.add(i);todo.extend(self.nodes[i])
        need(len(reached)==self.original_n,'all nodes reachable')
        need(self.nodes[0]==frozenset(),'empty set')
        self.labels=[]
        for i in range(len(LABELS)):
            p=frozenset(self.labels)
            need(p in self.index,'ordinal label exists')
            self.labels.append(self.index[p])
    def append(self,row,allow_existing=True):
        s=frozenset(row)
        if s in self.index:
            need(allow_existing,'extensionality: duplicate sets')
            return self.index[s]
        i=len(self.nodes);self.nodes.append(s);self.index[s]=i
        self.rank.append(0 if not s else 1+max(self.rank[k] for k in s));return i
    def set(self,i):return self.nodes[i]
    def unpair(self,i):
        p=self.set(i)
        need(len(p) in (1,2),'Kuratowski pair arity')
        singles=[self.set(x) for x in p if len(self.set(x))==1]
        need(len(singles)==1,'Kuratowski singleton component')
        x=next(iter(singles[0]))
        if len(p)==1:return x,x
        doubles=[self.set(y) for y in p if len(self.set(y))==2]
        need(len(doubles)==1 and x in doubles[0],'Kuratowski doubleton component')
        return x,next(iter(doubles[0]-{x}))
    def untuple(self,i,n):
        x,y=self.unpair(i)
        return (x,y) if n==2 else (x,)+self.untuple(y,n-1)
    def graph(self,i):
        vals={}
        for p in self.set(i):
            k,v=self.unpair(p);need(k not in vals,'function graph is single-valued');vals[k]=v
        return vals
    def unpack(self,i,n):return {self.untuple(x,n) for x in self.set(i)}
    def root_fields(self):
        g=self.graph(self.root);need(set(g)==set(self.labels),'model record exact domain')
        return {name:g[k] for name,k in zip(LABELS,self.labels)}
    # Used only to synthesize negative controls, not for parsing the supplied model.
    def pair(self,x,y):return self.append([self.append([x]),self.append([x,y])])
    def encode_graph(self,d):return self.append([self.pair(x,y) for x,y in d.items()])


def verify(d,f):
    N=d.set; G=d.graph; R=d.unpack
    checks=[]; equations={'field':0,'module':0}
    def ok(p,label):need(p,label);checks.append(label)
    def eq(a,b,section):need(a==b,section+' law');equations[section]+=1
    def mp(i,domain,codomain,label):
        g=G(i);need(set(g)==set(domain) and set(g.values())<=set(codomain),label);return g
    def rel(i,arity,allowed,label):
        v=R(i,arity);need(v<=allowed,label);return v
    def binary(i,X,Y,Z,label):
        raw=G(i);g={d.unpair(k):v for k,v in raw.items()}
        need(len(g)==len(raw) and set(g)==set(itertools.product(X,Y)) and set(g.values())<=set(Z),label);return g
    F=N(f['field']);z=f['zero'];o=f['one'];ok(z in F and o in F and z!=o,'field distinguished elements')
    A=binary(f['add'],F,F,F,'field addition type');B=binary(f['mul'],F,F,F,'field multiplication type')
    neg=mp(f['neg'],F,F,'field negation type');inv=mp(f['inv'],F-{z},F-{z},'field inverse type')
    for x in F:
        for u,v in [(A[z,x],x),(A[x,z],x),(A[x,neg[x]],z),(A[neg[x],x],z),(B[o,x],x),(B[x,o],x),(B[z,x],z),(B[x,z],z)]:eq(u,v,'field')
        if x!=z:eq(B[x,inv[x]],o,'field');eq(B[inv[x],x],o,'field')
    for x,y in itertools.product(F,repeat=2):eq(A[x,y],A[y,x],'field');eq(B[x,y],B[y,x],'field')
    for x,y,t in itertools.product(F,repeat=3):
        eq(A[A[x,y],t],A[x,A[y,t]],'field');eq(B[B[x,y],t],B[x,B[y,t]],'field')
        eq(B[x,A[y,t]],A[B[x,y],B[x,t]],'field');eq(B[A[x,y],t],A[B[x,t],B[y,t]],'field')
    checks.append('field laws')
    support=N(f['support']);ok(bool(support) and G(f['base'])=={d.labels[0]:f['support']},'set-sized base/nonempty support')
    empty=d.index[frozenset()]
    ok(G(f['sig'])=={d.labels[i]:empty for i in range(5)} and not N(f['material_rel']) and not N(f['material_ann']),'empty material signature/interpretation')
    M,E,P,K,Roles=map(lambda name:N(f[name]),('material','expr','config','kinds','roles'))
    vm=G(f['value_spaces']);vz=G(f['value_zero']);ok(set(vm)==set(vz)==set(K) and all(vz[k] in N(vm[k]) for k in K),'typed pointed value spaces')
    V={k:N(vm[k]) for k in K};ok(not N(f['negligible_kinds']) and not N(f['sizes']) and not N(f['thresholds']),'disabled negligible classification')
    def set_map(name,keys,codomain):
        g=G(f[name]);need(set(g)==set(keys) and all(N(x)<=codomain for x in g.values()),name+' type');return {k:N(x) for k,x in g.items()}
    mat=set_map('matdata',E,M);act=set_map('active',P,M)
    def anchors(name,dom):
        g=G(f[name]);need(set(g)==set(dom),name+' indices');return {x:mp(g[x],dom[x],support,name+' exact domain/support') for x in dom}
    ea=anchors('expr_anchors',mat);ca=anchors('cfg_anchors',act)
    adm,des=N(f['expr_adm']),N(f['expr_des']);p_adm,coh,bound=map(lambda k:N(f[k]),('cfg_adm','coherent','boundary'))
    ok(adm<=E and des<=E and p_adm<=P and coh<=P and bound<=P,'predicate types')
    restr=rel(f['restriction'],2,set(itertools.product(E,E)),'restriction type')
    realize=rel(f['realization'],2,set(itertools.product(E,P)),'realization type')
    role=rel(f['role'],4,set(itertools.product(P,M,K,Roles)),'role type')
    Q=set_map('assign_domains',K,M);qg=G(f['assign_maps']);ok(set(qg)==set(K),'assignment map indices')
    q={k:mp(qg[k],Q[k],V[k],'assignment typed partial graph') for k in K}
    ok(des<=adm,'I expression prerequisite')
    ok(all(mat[h]<=mat[H] and ea[h]=={a:ea[H][a] for a in mat[h]} and h in adm for H,h in restr)
       and all((h,h) in restr for h in adm),'II restriction/identity/inheritance')
    ok(all(act[p]<=mat[h] and ca[p]=={a:ea[h][a] for a in act[p]} for h,p in realize),'III realization/inheritance')
    # Inheritance of all material-internal relations and annotations is vacuous for empty signature.
    psi={p for p in P if p in p_adm & coh & bound and any((H,h) in restr and h in des and (h,p) in realize for H,h in itertools.product(E,E))}
    astar=set().union(*(act[p] for p in psi));ok(all(Q[k]<=astar for k in K),'V global assignment domain')
    ok(N(f['psi'])==psi and N(f['active_star'])==astar and N(f['desc'])==psi and N(f['cfg_class'])==psi and N(f['active_union'])==astar,'IV configuration closure')
    graphs=G(f['assign_graphs']);ok(set(graphs)==set(K) and all(G(graphs[k])==q[k] for k in K),'assignment graph construction')
    targets=set(itertools.product(P,K))
    lod={d.unpair(x):N(y) for x,y in G(f['local_domains']).items()};log={d.unpair(x):G(y) for x,y in G(f['local_graphs']).items()}
    ok(set(lod)==set(log)==targets and all(lod[p,k]==Q[k]&act[p] and log[p,k]=={a:q[k][a] for a in Q[k]&act[p]} for p,k in targets),'local domain/graph restriction')
    universe={(p,a,k,v,r) for p,a,k,r in itertools.product(P,M,K,Roles) for v in V[k]}
    ok(R(f['universe'],5)==universe,'candidate universe exact')
    admitted={(p,a,k,v,r) for p,a,k,v,r in universe if p in psi and a in log[p,k] and log[p,k][a]==v and (p,a,k,r) in role}
    ok(R(f['channel_pred'],5)==admitted and R(f['channels'],5)==admitted,'VI admitted channel closure')
    W=N(f['W']);w=f['W_zero'];ok(w in W,'term-space zero')
    add=binary(f['W_add'],W,W,W,'term addition type');minus=mp(f['W_neg'],W,W,'term negation type');sc=binary(f['scalar'],F,W,W,'scalar action type')
    for x in W:
        for u,v in [(add[w,x],x),(add[x,w],x),(add[x,minus[x]],w),(add[minus[x],x],w),(sc[o,x],x),(sc[z,x],w)]:eq(u,v,'module')
    for x,y in itertools.product(W,repeat=2):eq(add[x,y],add[y,x],'module')
    for x,y,t in itertools.product(W,repeat=3):eq(add[add[x,y],t],add[x,add[y,t]],'module')
    for c,x,y in itertools.product(F,W,W):eq(sc[c,add[x,y]],add[sc[c,x],sc[c,y]],'module')
    for c,e,x in itertools.product(F,F,W):eq(sc[A[c,e],x],add[sc[c,x],sc[e,x]],'module');eq(sc[B[c,e],x],sc[c,sc[e,x]],'module')
    for c in F:eq(sc[c,w],w,'module')
    checks.append('vector space laws')
    C=N(f['channels']);T=mp(f['term'],C,W,'term map exact admitted domain')
    families=N(f['families']);ok({N(x) for x in families}==powerset(C),'VII finite-family domain')
    comp=mp(f['composite'],families,W,'finite composite map type')
    for family in families:
        total=w
        for c in sorted(N(family)):total=add[total,T[c]]
        need(comp[family]==total,'VII finite sum')
    checks.append('VII finite sum')
    ok(len(F)==2 and len(support)==len(M)==len(E)==len(P)==len(K)==len(Roles)==len(W)==len(C)==1
       and len(families)==2 and all(len(x)==1 for x in V.values())
       and all(v==vz[k] for _,_,k,v,_ in admitted) and all(v==w for v in comp.values()),'Thm7.1 singleton witness profile')
    return {'checks':checks,'equation_instances':equations,'field_size':len(F),'support_size':len(support),'material_size':len(M),'expression_size':len(E),'configuration_size':len(P),'kind_size':len(K),'role_size':len(Roles),'candidate_channels':len(universe),'admitted_channels':len(admitted),'families':len(families),'term_space_size':len(W),'zero_value_channel':all(v==vz[k] for _,_,k,v,_ in admitted),'family_sizes':sorted(len(N(x)) for x in families),'composite_all_zero':all(v==w for v in comp.values())}


def negative_controls(d,f):
    empty=d.index[frozenset()];h=next(iter(d.set(f['expr'])));bad_mat=d.encode_graph({h:empty});bad_ea=d.encode_graph({h:empty})
    mutations=[('field_one_equals_zero',{'one':f['zero']},'field distinguished elements'),('I_describable_not_admitted',{'expr_adm':empty},'I expression prerequisite'),('II_remove_identity',{'restriction':empty},'II restriction/identity/inheritance'),('III_missing_expression_material',{'matdata':bad_mat,'expr_anchors':bad_ea},'III realization/inheritance'),('V_assignment_outside_active',{'expr_des':empty},'V global assignment domain'),('IV_wrong_Psi',{'psi':empty},'IV configuration closure'),('VI_remove_admitted',{'channel_pred':empty},'VI admitted channel closure'),('VII_remove_families',{'families':empty},'VII finite-family domain'),('term_undefined_for_admitted',{'term':empty},'term map exact admitted domain'),('VII_missing_composite_map',{'composite':empty},'finite composite map type')]
    out=[]
    for name,changes,expected in mutations:
        try:verify(d,{**f,**changes})
        except Rejected as e:need(str(e)==expected,'unexpected negative-control rejection '+name+': '+str(e));out.append({'mutation':name,'rejected_at':str(e)})
        else:raise Rejected('negative control accepted: '+name)
    return out

def malformed_dag_controls(doc):
    # Mutations to the actual encoded witness, before any semantic parsing.
    variants=[]
    a=copy.deepcopy(doc);a['nodes'][1]=[1];variants.append(('self_reference',a,'well-founded node references'))
    a=copy.deepcopy(doc);a['nodes'].append([]);variants.append(('duplicate_extensional_node',a,'extensionality: duplicate sets'))
    a=copy.deepcopy(doc);a['nodes'].append([a['root']]);variants.append(('unreachable_node',a,'all nodes reachable'))
    a=copy.deepcopy(doc);a['field_labels'][0]='different';variants.append(('incorrect_labels',a,'field label schema'))
    a=copy.deepcopy(doc);a['source_sha256']='0'*64;variants.append(('source_mismatch',a,'schema/source'))
    out=[]
    for name,changed,expected in variants:
        try:DAG(changed)
        except Rejected as e:need(str(e)==expected,'unexpected malformed DAG rejection '+name+': '+str(e));out.append({'mutation':name,'rejected_at':str(e)})
        else:raise Rejected('malformed DAG accepted: '+name)
    return out

def main():
    p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--input',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    need(hashlib.sha256(a.source.read_bytes()).hexdigest()==SOURCE_SHA,'source hash');raw=a.input.read_bytes();doc=json.loads(raw);d=DAG(doc);f=d.root_fields();r=verify(d,f)
    r.update({'schema':'DSD-HF-verification-v1','source_sha256':SOURCE_SHA,'input_sha256':hashlib.sha256(raw).hexdigest(),'pure_set_nodes':d.original_n,'root_rank':d.rank[d.root],'record_fields':len(f),'negative_controls':negative_controls(d,f),'malformed_dag_controls':malformed_dag_controls(doc),'scope':'finite pure-set witness; not a machine-checked ZFC derivation'})
    a.output.write_text(json.dumps(r,indent=2,sort_keys=True)+'\n',encoding='utf-8')
if __name__=='__main__':main()
