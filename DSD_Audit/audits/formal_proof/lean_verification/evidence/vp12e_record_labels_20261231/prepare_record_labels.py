#!/usr/bin/env python3
"""Reconstruct VP12d, then replace one expensive universal/disjunction proof
with per-member checked witnesses and exact AST preservation.
The path selector is not trusted: each selected leaf is proved by rfl,
each disjunction introduction and the universal proof is Lean-checked.
"""
import argparse,json,re,sys,subprocess
from pathlib import Path

def main():
    p=argparse.ArgumentParser()
    p.add_argument('packet',type=Path);p.add_argument('witness',type=Path)
    p.add_argument('intake',type=Path);p.add_argument('vp12d',type=Path)
    p.add_argument('out',type=Path)
    a=p.parse_args()
    subprocess.run([sys.executable,str(a.vp12d/'generate_kernel_clauses.py'),str(a.packet),str(a.witness),str(a.intake),str(a.out)],check=True)
    assert (a.out/'GENERATION_RESULT.json').read_bytes()==(a.vp12d/'GENERATION_RESULT.json').read_bytes()
    sys.path[:0]=[str(a.vp12d.resolve()),str(a.intake.resolve())]
    import generate_kernel_clauses as g
    import compile_pinned_clauses as c
    ns,names,clauses,last=c.get_input(a.packet,a.witness)
    dest=a.out/'VP12Clause00.lean'; old=dest.read_text()
    pattern=r'^def (\w+) : Formula 333 :=\n([^\n]+)$'
    prior={}
    target='clause_record_labels_r_r_r_r_r_r'
    for label,expr in re.findall(pattern,old,re.M):
        prior[label]=g.decode(expr,prior)
    q=prior[target]
    c.req(q[0]=='ball' and q[1]==441 and q[2]==('node',332) and q[3][0]=='or','target shape')
    c.req(c.back(prior['clause_record_labels'])==clauses[0],'original clause')
    v=q[1]; domain=ns[332]
    c.req(len(domain)==55 and len(set(domain))==55,'record cardinality')
    helper=[
      'theorem record_or_left (e : Nat → Fin 333) (a b : Formula 333)',
      '    (ha : evaluate fastKids e a = true) :',
      '    evaluate fastKids e (.disj a b) = true := by',
      '  simp [evaluate, ha]',
      '',
      'theorem record_or_right (e : Nat → Fin 333) (a b : Formula 333)',
      '    (hb : evaluate fastKids e b = true) :',
      '    evaluate fastKids e (.disj a b) = true := by',
      '  simp [evaluate, hb]',
      '']
    lines=helper[:]; tree={}; decoded={}
    def build(f,label):
        if f[0]=='or':
            l=build(f[1],label+'_l');r=build(f[2],label+'_r')
            expr=f'(Formula.disj {l} {r})';tree[label]=(l,r)
        else:
            expr=g.emit(f);tree[label]=None
        lines.extend([f'def {label} : Formula 333 :=',expr,''])
        decoded[label]=f
        return label
    root=build(q[3],'record_body')
    choices=[]
    for k in domain:
        env={v:k};e=f'(bind env0 {v} idx{k})'
        path=[]
        def prove(label):
            t=tree[label]
            if t is None:
                c.req(c.ev(decoded[label],ns,env),'selected leaf false')
                leaf=f'record_leaf_{k}'
                lines.extend([f'theorem {leaf} : evaluate fastKids {e} {label} = true :=', '  rfl',''])
                return leaf,label
            l,r=t
            if c.ev(decoded[l],ns,env):
                path.append('L');pr,leaf=prove(l);return f'(record_or_left {e} {l} {r} {pr})',leaf
            c.req(c.ev(decoded[r],ns,env),'disjunction false')
            path.append('R');pr,leaf=prove(r);return f'(record_or_right {e} {l} {r} {pr})',leaf
        proof,leaf=prove(root)
        lines.extend([f'theorem record_case_{k} : evaluate fastKids {e} {root} = true :=',f'  {proof}',''])
        choices.append({'node':k,'selected_leaf':leaf,'path':''.join(path),'leaf_ast_sha256':c.sha(c.canon(c.back(decoded[leaf])))})
    lines.extend([f'def {target} : Formula 333 :=',f'(Formula.ball {v} d332 {root})','',
        f'theorem eval_{target} : evaluate fastKids env0 {target} = true := by',
        f'  change (fastKids idx332).all (fun k => evaluate fastKids (bind env0 {v} k) {root}) = true',
        '  apply List.all_eq_true.mpr',
        '  intro k hk',
        '  change k ∈ ['+', '.join('idx'+str(k) for k in domain)+'] at hk'])
    for k in domain[:-1]:
        lines.extend(['  rcases List.mem_cons.mp hk with h | hk','  · subst k',f'    exact record_case_{k}'])
    lines.extend([f'  have h : k = idx{domain[-1]} := List.mem_singleton.mp hk','  subst k',f'  exact record_case_{domain[-1]}'])
    # Exact single replacement of the old universal formula and rfl proof.
    needle=f'def {target} : Formula 333 :=\n'+g.emit(q)+'\n\n'+f'theorem eval_{target} : evaluate fastKids env0 {target} = true :=\n  rfl'
    c.req(old.count(needle)==1,'original block mismatch')
    new=old.replace(needle,'\n'.join(lines))
    dest.write_text(new)
    prior={}
    for label,expr in re.findall(pattern,dest.read_text(),re.M):
        c.req(label not in prior,'duplicate')
        prior[label]=g.decode(expr,prior)
    c.req(c.back(prior['clause_record_labels'])==clauses[0],'new clause AST')
    c.req(c.back(prior[target])==c.back(q),'universal AST')
    # Validate path in the original AST, independent of emitted proof selection.
    for ch in choices:
        f=q[3]
        for side in ch['path']:
            c.req(f[0]=='or','path non-disjunction')
            f=f[1 if side=='L' else 2]
        c.req(f==prior[ch['selected_leaf']] and c.ev(f,ns,{v:ch['node']}),'selected leaf mismatch')
    c.req(len(choices)==len(domain),'incomplete domain')
    report={'status':'RECORD_LABELS_PROOF_REFACTORED_NOT_KERNEL','original_source_sha256':c.sha(old.encode()),'patched_source_sha256':c.sha(dest.read_bytes()),'root_ast_sha256':c.sha(c.canon(clauses[0])),'original_universal_ast_sha256':c.sha(c.canon(c.back(q))),'actual_source_roundtrip':True,'domain_nodes':domain,'chosen_leaves':choices,'or_tree_nodes':len(tree),'original_other_module_hashes_unchanged':all(c.sha((a.out/(r['module']+'.lean')).read_bytes())==r['source_sha256'] for r in json.loads((a.out/'GENERATION_RESULT.json').read_text())['clauses'][1:])}
    c.req(report['original_other_module_hashes_unchanged'],'other clause modified')
    (a.out/'RECORD_LABELS_RESULT.json').write_text(json.dumps(report,indent=2,sort_keys=True)+'\n')
    print(report['status'],len(choices),'member cases',len(tree),'disjunction tree nodes')
if __name__=='__main__':main()
