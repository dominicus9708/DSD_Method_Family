#!/usr/bin/env python3
"""VP12d: compact, split, auditable Lean evaluation proofs for the pinned VP11 clauses.
Local output is a generation/replay result, not proof success. CI checks the proofs.
"""
import argparse, json, re, sys
from pathlib import Path

OPS = {'and':'conj','or':'disj','imp':'impl','iff':'iff'}
INV = {v:k for k,v in OPS.items()}
PREFIX = 'DSDFormal.VP12Concrete.'
LIMIT = 8000

def emit_term(t):
    return 'd'+str(t[1]) if t[0]=='node' else '(Term.var '+str(t[1])+')'

def emit(p):
    op=p[0]
    if op=='bot': return 'Formula.bot'
    if op in ('eq','mem'):return '(Formula.'+op+' '+emit_term(p[1])+' '+emit_term(p[2])+')'
    if op in OPS:return '(Formula.'+OPS[op]+' '+emit(p[1])+' '+emit(p[2])+')'
    if op in ('ball','bex'):return '(Formula.'+op+' '+str(p[1])+' '+emit_term(p[2])+' '+emit(p[3])+')'
    raise ValueError(op)

def decode(s, prior):
    """Independent parser of the actual emitted compact expression, not of IR."""
    toks=re.findall(r'[A-Za-z_][A-Za-z_0-9.]*|[0-9]+|[()]',s)
    if ''.join(toks)!=re.sub(r'\s+','',s):raise ValueError('unmatched expression text')
    it=iter(toks)
    def pop(w=None):
        t=next(it)
        if w is not None and t!=w:raise ValueError((w,t))
        return t
    def nat(t):
        if not re.fullmatch(r'0|[1-9][0-9]*',t):raise ValueError(t)
        return int(t)
    def term():
        a=pop()
        if re.fullmatch(r'd(0|[1-9][0-9]*)',a):
            i=nat(a[1:])
            if i>=333:raise ValueError('node bound')
            return ('node',i)
        if a!='(':raise ValueError(a)
        pop('Term.var'); v=nat(pop());pop(')')
        return ('var',v)
    def formula():
        a=pop()
        if a=='Formula.bot':return ('bot',)
        if a in prior:return prior[a]
        if a!='(':raise ValueError(a)
        b=pop()
        if not b.startswith('Formula.'):raise ValueError(b)
        op=b[8:]
        if op in ('eq','mem'):r=(op,term(),term())
        elif op in INV:r=(INV[op],formula(),formula())
        elif op in ('ball','bex'):r=(op,nat(pop()),term(),formula())
        else:raise ValueError(op)
        pop(')')
        return r
    x=formula()
    if next(it,None) is not None:raise ValueError('trailing tokens')
    return x

def main():
    p=argparse.ArgumentParser()
    p.add_argument('packet',type=Path);p.add_argument('witness',type=Path)
    p.add_argument('intake_dir',type=Path);p.add_argument('out',type=Path)
    a=p.parse_args();sys.path.insert(0,str(a.intake_dir.resolve()))
    import compile_pinned_clauses as c
    ns,names,clauses,last=c.get_input(a.packet,a.witness)
    intake=json.loads((a.intake_dir/'INTAKE_RESULT.json').read_text())
    c.req(last==['forall','S_any',['iff',['forall','Y_any',['imp',['mem','Y_any','S_any'],['mem','Y_any','d171']]],['mem','S_any','d174']]],'unbounded AST mismatch')
    c.req(ns[0]==[] and ns[171]==[163] and ns[174]==[0,171],'singleton row mismatch')
    for i,row in enumerate(ns):c.req(all(type(k) is int and 0<=k<i for k in row),'reference range')
    a.out.mkdir(parents=True,exist_ok=True)
    def write(name,lines):
        dest=a.out/name;dest.write_text('\n'.join(lines)+'\n',encoding='utf-8');return dest
    head=['namespace DSDFormal.VP12Concrete','open DSDFormal.VP12Bounded','set_option maxRecDepth 100000','set_option maxHeartbeats 0','']
    L=['import VP12Bounded']+head
    for i in range(333):
        L += [f'def idx{i} : Fin 333 := ⟨{i}, by decide⟩',f'def d{i} : Term 333 := .node idx{i}']
    L+=['','def fastTable : Array (List (Fin 333)) := #[']
    L+=['  ['+', '.join('idx'+str(j) for j in r)+']'+(',' if i<332 else '') for i,r in enumerate(ns)]
    L+= [']','def fastKids (i : Fin 333) : List (Fin 333) := (fastTable[i.val]?).getD []',
         'def env0 : Nat → Fin 333 := fun _ => idx0','',
         'theorem eval_conj_true (a b : Formula 333)',
         '    (ha : evaluate fastKids env0 a = true) (hb : evaluate fastKids env0 b = true) :',
         '    evaluate fastKids env0 (.conj a b) = true := by',
         '  simp [evaluate, ha, hb]','',
         'end DSDFormal.VP12Concrete',
         '#print axioms DSDFormal.VP12Concrete.eval_conj_true']
    nodes=write('VP12Nodes.lean',L)
    # Parse actual serialized rows and named constants separately.
    src=nodes.read_text();idx=re.findall(r'^def idx(\d+) : Fin 333 := ⟨(\d+), by decide⟩$',src,re.M)
    c.req(idx==[(str(i),str(i)) for i in range(333)],'index definitions')
    rr=src.split('def fastTable : Array (List (Fin 333)) := #[\n',1)[1].split('\n]',1)[0].splitlines()
    c.req([[int(k) for k in re.findall(r'idx(\d+)',r)] for r in rr]==ns,'actual row serialization')
    terms=re.findall(r'^def d(\d+) : Term 333 := \.node idx(\d+)$',src,re.M)
    c.req(terms==idx,'term definitions')
    rows=[];mods=[];allnames=[]
    for i,(name,x,old) in enumerate(zip(names,clauses,intake['clauses'],strict=True)):
        ir=c.parse(x);c.req(c.back(ir)==x and c.ev(ir,ns),'input clause invalid '+name)
        c.req(old['name']==name and old['pure_ast_sha256']==c.sha(c.canon(x)) and old['ir_sha256']==c.sha(c.canon(ir)),'prior intake mismatch')
        mod=f'VP12Clause{i:02d}';mods.append(mod);root='clause_'+name;allnames.append(root)
        L=['import VP12Nodes']+head
        leaf_sizes=[]
        def build(q,label):
            if q[0]=='and' and len(c.canon(c.back(q)))>LIMIT:
                l=build(q[1],label+'_l');r=build(q[2],label+'_r')
                expr=f'(Formula.conj {l} {r})'
                proof=f'eval_conj_true {l} {r} eval_{l} eval_{r}'
            else:
                expr=emit(q);leaf_sizes.append(len(c.canon(c.back(q))));proof='rfl'
            L.extend([f'def {label} : Formula 333 :=',expr,'',
                f'theorem eval_{label} : evaluate fastKids env0 {label} = true :=',f'  {proof}',''])
            return label
        build(ir,root)
        L+=['end DSDFormal.VP12Concrete',f'#print axioms {PREFIX}eval_{root}']
        dest=write(mod+'.lean',L)
        # Reconstruct exact split tree from the text that is submitted to Lean.
        prior={}
        for label,expression in re.findall(r'^def (\w+) : Formula 333 :=\n([^\n]+)$',dest.read_text(),re.M):
            c.req(label not in prior,'duplicate generated definition')
            prior[label]=decode(expression,prior)
        c.req(root in prior and c.back(prior[root])==x,'rendered AST mismatch')
        rows.append({'module':mod,'name':name,'root_theorem':PREFIX+'eval_'+root,'source_sha256':c.sha(dest.read_bytes()),'source_bytes':dest.stat().st_size,'parts':len(leaf_sizes),'max_leaf_ast_bytes':max(leaf_sizes),'pure_ast_sha256':old['pure_ast_sha256'],'actual_source_roundtrip':True})
    # Independent malformed expression / mutation controls.
    bad=['(Formula.eq d333 d0)','(Formula.eq d0 d1) x','(Formula.eq d0 @d1)','(Formula.unknown d0 d1)']
    for x in bad:
        try:decode(x,{})
        except (ValueError,StopIteration):continue
        raise ValueError('invalid compact syntax accepted')
    c.req(decode('(Formula.eq d0 d1)',{})!=c.parse(['eq','d0','d0']),'node mutation missed')
    # Shared corollary that collects all 22 proof results.
    L=['import '+m for m in mods]+head
    L+=['def allClauses : List (Formula 333) := ['+', '.join(allnames)+']','',
        'theorem all_evaluate : allClauses.all (fun p => evaluate fastKids env0 p) = true := by',
        '  simp [allClauses, '+', '.join('eval_'+n for n in allnames)+']','',
        'theorem all_holds {U : Type*} (mem : U → U → Prop) (f : Fin 333 → U)',
        '    (hI : Function.Injective f)',
        '    (hD : ∀ i x, mem x (f i) ↔ ∃ k, k ∈ fastKids i ∧ x = f k) :',
        '    ∀ p ∈ allClauses, holds mem f (f ∘ env0) p := by',
        '  intro p hp',
        '  exact (evaluate_iff_holds mem fastKids f hI hD p env0).mp ((List.all_eq_true.mp all_evaluate) p hp)','',
        'end DSDFormal.VP12Concrete',
        f'#print axioms {PREFIX}all_evaluate',f'#print axioms {PREFIX}all_holds']
    agg=write('VP12AllClauses.lean',L)
    report={'status':'COMPACT_GENERATION_ROUNDTRIP_PASS_NOT_KERNEL','pins':c.PINS,'clauses':rows,'count':len(rows),'nodes':333,'references':sum(map(len,ns)),'split_limit_bytes':LIMIT,'compact_bytes':sum(r['source_bytes'] for r in rows)+nodes.stat().st_size+agg.stat().st_size,'nodes_sha256':c.sha(nodes.read_bytes()),'aggregate_sha256':c.sha(agg.read_bytes()),'negative_controls':5,'unbounded_clause_sha256':c.sha(c.canon(last))}
    write('GENERATION_RESULT.json',[json.dumps(report,sort_keys=True,indent=2)])
    print(report['status'], 'clauses',len(rows),'parts',sum(r['parts'] for r in rows),'bytes',report['compact_bytes'])
if __name__=='__main__':main()
