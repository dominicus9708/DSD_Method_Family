#!/usr/bin/env python3
"""Independent VP12 bounded-clause intake from the exact VP11 pure FOL AST.
No imports from VP10/VP11 proof producers. Round-trip each binary AST, evaluate
on the pinned finite diagram, and emit Lean syntax for later kernel checking.
This is translation/evaluation evidence, not a Lean run or a ZFC proof.
"""
import argparse, base64, hashlib, json, re, zlib
from pathlib import Path
PINS={'contract':'a79a2949fffbbf01deb3411397eb72822799b286fa02b6266fc0b91d4c6c4d7f',
      'sentence':'da4599635e1da1dfeb56df7d9f1ded59a22611ed0a50b148795014786ca97fa0',
      'witness':'e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a'}
N=333
def canon(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=True).encode('ascii')
def sha(x):return hashlib.sha256(x).hexdigest()
def req(test,msg):
    if not test:raise ValueError(msg)
def unpack_balanced(x,n):
    req(n>=1,'invalid leaf count')
    if n==1:return [x]
    req(isinstance(x,list) and len(x)==3 and x[0]=='and','matrix shape')
    k=n//2
    return unpack_balanced(x[1],k)+unpack_balanced(x[2],n-k)
def join(op,items):
    if not items:return ['bot'] if op=='or' else ['imp',['bot'],['bot']]
    if len(items)==1:return items[0]
    k=len(items)//2
    return [op,join(op,items[:k]),join(op,items[k:])]
def parse_term(t,scope):
    req(type(t) is str,'non-string term')
    if re.fullmatch(r'd(0|[1-9][0-9]*)',t):
        i=int(t[1:]);req(0<=i<N,'node range');return ('node',i)
    req(re.fullmatch(r'x(0|[1-9][0-9]*)',t) is not None and t in scope,'unbound variable')
    return ('var',int(t[1:]))
def parse(x,scope=frozenset()):
    req(isinstance(x,list) and len(x)>0 and type(x[0]) is str,'formula syntax')
    op=x[0]
    if op=='bot':
        req(len(x)==1,'bot arity');return ('bot',)
    if op in ('eq','mem'):
        req(len(x)==3,'atom arity');return (op,parse_term(x[1],scope),parse_term(x[2],scope))
    if op in ('and','or','imp','iff'):
        req(len(x)==3,'binary arity');return (op,parse(x[1],scope),parse(x[2],scope))
    if op in ('forall','exists'):
        req(len(x)==3 and type(x[1]) is str and re.fullmatch(r'x(0|[1-9][0-9]*)',x[1]) is not None,'binder syntax')
        v=x[1];req(v not in scope,'shadowed variable')
        b=x[2];expected='imp' if op=='forall' else 'and'
        req(isinstance(b,list) and len(b)==3 and b[0]==expected,'missing bounded connective')
        g=b[1];req(isinstance(g,list) and len(g)==3 and g[:2]==['mem',v],'invalid quantifier guard')
        return ('ball' if op=='forall' else 'bex',int(v[1:]),parse_term(g[2],scope),parse(b[2],scope|{v}))
    raise ValueError('unknown formula '+op)
def term_back(t):return ('d' if t[0]=='node' else 'x')+str(t[1])
def back(p):
    op=p[0]
    if op=='bot':return ['bot']
    if op in ('eq','mem'):return [op,term_back(p[1]),term_back(p[2])]
    if op in ('and','or','imp','iff'):return [op,back(p[1]),back(p[2])]
    if op in ('ball','bex'):
        v='x'+str(p[1]);q,c=('forall','imp') if op=='ball' else ('exists','and')
        return [q,v,[c,['mem',v,term_back(p[2])],back(p[3])]]
    raise ValueError(op)
def ev(p,nodes,e=None):
    e={} if e is None else e
    def t(a):return a[1] if a[0]=='node' else e[a[1]]
    op=p[0]
    if op=='bot':return False
    if op=='eq':return t(p[1])==t(p[2])
    if op=='mem':return t(p[1]) in nodes[t(p[2])]
    if op=='and':return ev(p[1],nodes,e) and ev(p[2],nodes,e)
    if op=='or':return ev(p[1],nodes,e) or ev(p[2],nodes,e)
    if op=='imp':return not ev(p[1],nodes,e) or ev(p[2],nodes,e)
    if op=='iff':return ev(p[1],nodes,e)==ev(p[2],nodes,e)
    if op in ('ball','bex'):
        values=(ev(p[3],nodes,{**e,p[1]:k}) for k in nodes[t(p[2])])
        return all(values) if op=='ball' else any(values)
    raise ValueError(op)
def lean_term(t):
    return '(Term.node ⟨'+str(t[1])+', by decide⟩)' if t[0]=='node' else '(Term.var '+str(t[1])+')'
def lean(p):
    op=p[0]
    if op=='bot':return 'Formula.bot'
    if op in ('eq','mem'):return '(Formula.'+op+' '+lean_term(p[1])+' '+lean_term(p[2])+')'
    if op in ('and','or','imp','iff'):return '(Formula.'+{'and':'conj','or':'disj','imp':'impl','iff':'iff'}[op]+' '+lean(p[1])+' '+lean(p[2])+')'
    if op in ('ball','bex'):return '(Formula.'+op+' '+str(p[1])+' '+lean_term(p[2])+' '+lean(p[3])+')'
    raise ValueError(op)
def get_input(packet,wpath):
    raw=zlib.decompress(base64.b64decode(packet.read_bytes()))
    c=json.loads(raw);req(sha(canon(c))==PINS['contract'],'contract hash')
    s=c['sentence'];req(sha(canon(s))==PINS['sentence'],'sentence hash')
    w=wpath.read_bytes();req(sha(w)==PINS['witness']==c['witness_sha256'],'witness hash')
    ns=json.loads(w)['nodes'];req(len(ns)==N,'node count')
    for i in range(N):
        req(isinstance(s,list) and len(s)==3 and s[:2]==['exists','d'+str(i)],'existential prefix')
        s=s[2]
    names=c['bounded_formula_names'];req(len(names)==22 and len(set(names))==22,'clause names')
    leaves=unpack_balanced(s,N+len(names)+1)
    for i,row in enumerate(ns):
        v='u'+str(i)
        expected=['forall',v,['iff',['mem',v,'d'+str(i)],join('or',[['eq',v,'d'+str(j)] for j in row])]]
        req(leaves[i]==expected,'diagram mismatch '+str(i))
    return ns,names,leaves[N:-1],leaves[-1]
def controls(nodes):
    rejected=[]
    mutations={
      'free_variable':['eq','x1','d0'],
      'node_out_of_range':['eq','d333','d0'],
      'unbounded_quantifier':['forall','x1',['eq','x1','d0']],
      'inverted_guard':['exists','x1',['and',['mem','d0','x1'],['eq','x1','d0']]],
      'self_bound_domain':['forall','x1',['imp',['mem','x1','x1'],['eq','x1','d0']]],
      'shadowing':['forall','x1',['imp',['mem','x1','d0'],['exists','x1',['and',['mem','x1','d0'],['eq','x1','d0']]]]],
      'invalid_arity':['eq','d0'],
      'noncanonical_node':['eq','d00','d0']}
    for name,x in mutations.items():
        try:parse(x)
        except ValueError as exc:rejected.append({'name':name,'reason':str(exc)})
        else:raise ValueError('bad mutation accepted: '+name)
    req(ev(parse(['eq','d0','d1']),nodes) is False,'false equality control')
    req(ev(parse(['mem','d1','d0']),nodes) is False,'empty membership control')
    req(ev(parse(['forall','x1',['imp',['mem','x1','d0'],['bot']]]),nodes) is True,'empty all control')
    req(ev(parse(['exists','x1',['and',['mem','x1','d0'],['eq','x1','x1']]]),nodes) is False,'empty exists control')
    return rejected
def main():
    a=argparse.ArgumentParser();a.add_argument('formula',type=Path);a.add_argument('witness',type=Path);a.add_argument('lean',type=Path);a.add_argument('report',type=Path);a=a.parse_args()
    ns,names,clauses,last=get_input(a.formula,a.witness)
    rows=[];lean_lines=['import VP12Bounded','namespace DSDFormal.VP12Clauses','open DSDFormal.VP12Bounded','set_option maxRecDepth 100000','set_option maxHeartbeats 0','']
    for name,x in zip(names,clauses):
        req(re.fullmatch(r'[A-Za-z_][A-Za-z_0-9]*',name) is not None,'Lean declaration name')
        p=parse(x);req(back(p)==x,'round trip '+name);req(ev(p,ns),'false clause '+name)
        lean_lines+=['def clause_'+name+' : Formula 333 :=',lean(p),'']
        rows.append({'name':name,'pure_ast_sha256':sha(canon(x)),'ir_sha256':sha(canon(p)),'roundtrip':True,'evaluation':True})
    lean_lines+=['end DSDFormal.VP12Clauses','']
    a.lean.write_text('\n'.join(lean_lines),encoding='utf-8')
    out={'status':'TRANSLATION_AND_FINITE_EVALUATION_PASS_NOT_KERNEL','pins':PINS,'prefix_nodes':N,'diagram_checks':N,'clauses':rows,'unbounded_clause_sha256':sha(canon(last)),'unbounded_clause_status':'EXCLUDED_FROM_BOUNDED_TRANSLATION','rejected_syntax_controls':controls(ns),'semantic_controls':4,'generated_lean_sha256':sha(a.lean.read_bytes())}
    a.report.write_text(json.dumps(out,indent=2,sort_keys=True)+'\n')
if __name__=='__main__':main()
