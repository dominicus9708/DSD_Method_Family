#!/usr/bin/env python3
"""Independent exact diagram/record decoder. Emits proof obligations, not proof results."""
import argparse,hashlib,json,re
from pathlib import Path
WITNESS='e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a'
SOURCE='9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7'
def sha(b): return hashlib.sha256(b).hexdigest()
def req(h,m):
 if not h: raise ValueError(m)
def main():
 p=argparse.ArgumentParser();p.add_argument('witness',type=Path);p.add_argument('out',type=Path);a=p.parse_args()
 raw=a.witness.read_bytes();req(sha(raw)==WITNESS,'witness pin')
 w=json.loads(raw);ns=w['nodes'];req(w['source_sha256']==SOURCE and len(ns)==333 and w['root']==332,'source/root')
 req(all(r==sorted(set(r)) and all(type(k) is int and 0<=k<i for k in r) for i,r in enumerate(ns)),'DAG')
 ix={tuple(r):i for i,r in enumerate(ns)};req(len(ix)==333,'duplicate nodes')
 def pair(k):
  row=ns[k];req(len(row) in (1,2),'pair arity')
  ss=[i for i in row if len(ns[i])==1];req(len(ss)==1,'singleton component')
  s=ss[0];x=ns[s][0]
  if len(row)==1:t=s;y=x
  else:
   t=next(i for i in row if i!=s);req(len(ns[t])==2 and x in ns[t],'doubleton component')
   y=next(q for q in ns[t] if q!=x)
  req(ix[tuple(sorted(set([s,t]))) ]==k,'pair row')
  return x,y,s,t
 def graph(g):
  rows=[(k,*pair(k)[:2]) for k in ns[g]]
  req(len({r[1] for r in rows})==len(rows),'duplicate graph key')
  return rows
 labs=[]
 for _ in range(55):labs.append(ix[tuple(sorted(labs))])
 names=w['field_labels'];req(len(names)==len(set(names))==55,'labels')
 root=graph(332);rq={k:v for _,k,v in root};req(set(rq)==set(labs),'record domain')
 f={n:rq[k] for n,k in zip(names,labs)}
 graphnames='base sig add mul neg inv value_spaces value_zero matdata active expr_anchors cfg_anchors assign_domains assign_maps assign_graphs local_domains local_graphs W_add W_neg scalar term composite'.split()
 graphs={'record':332,**{n:f[n] for n in graphnames}}
 for n in ('expr_anchors','cfg_anchors','assign_maps','assign_graphs','local_graphs'):
  for j,(_,k,v) in enumerate(graph(f[n])):graphs[n+'_inner_'+str(j)]=v
 rmap={n:graph(i) for n,i in graphs.items()}
 # Verify the exact source singleton carriers and the GF(2) operation graphs, independently of VP10/11.
 req(ns[f['field']]==[0,1] and f['zero']==0 and f['one']==1,'field profile')
 req(ns[f['W']]==[f['W_zero']] and ns[f['channels']]==[163] and ns[171]==[163] and ns[174]==[0,171],'singleton profile')
 req(f['channels']==171 and f['families']==174 and f['W_zero']==83,'family indices')
 def binary(n):return {pair(k)[:2]:v for _,k,v in rmap[n]}
 req(binary('add')=={(x,y):(x+y)%2 for x in (0,1) for y in (0,1)},'addition')
 req(binary('mul')=={(x,y):x*y for x in (0,1) for y in (0,1)},'multiplication')
 req({k:v for _,k,v in rmap['neg']}=={0:0,1:1} and {k:v for _,k,v in rmap['inv']}=={1:1},'neg/inv')
 req(binary('W_add')=={(83,83):83} and binary('scalar')=={(0,83):83,(1,83):83},'module')
 req({k:v for _,k,v in rmap['W_neg']}=={83:83},'module neg')
 req({k:v for _,k,v in rmap['term']}=={163:83} and {k:v for _,k,v in rmap['composite']}=={0:83,171:83},'term/composite')
 # All row pairs, plus operation-key and tuple pairs explicitly known from the record.
 pairs=set(k for rs in rmap.values() for k,_,_ in rs)
 for n in ('add','mul','W_add','scalar','local_domains','local_graphs'):
  pairs.update(k for _,k,_ in rmap[n])
 # Source relations: right-nested tuple encoding for restriction, realization, role and channel.
 tuple_rows={}
 for n,arity in [('restriction',2),('realization',2),('role',4),('universe',5),('channel_pred',5),('channels',5)]:
  out=[]
  for r in ns[f[n]]:
   coords=[];tail=r
   for _ in range(arity-1):
    x,y,_,_=pair(tail);pairs.add(tail);coords.append(x);tail=y
   coords.append(tail);out.append({'row':r,'coordinates':coords})
  tuple_rows[n]=out
 lines=['import VP13Decode','import VP12Nodes','','open scoped BigOperators','','namespace DSDFormal.VP13Pinned','open DSDFormal.VP12Concrete DSDFormal.VP13Decode','set_option maxRecDepth 100000','set_option maxHeartbeats 0','',
 'variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}',
 '']
 decl=[]
 def idx(i):return 'idx'+str(i)
 def double(i,a,b):
  if a==b:return f'diagonal_row hD {idx(i)} {idx(a)} rfl'
  if ns[i]==[a,b]:return f'doubleton_row hD {idx(i)} {idx(a)} {idx(b)} rfl'
  req(ns[i]==[b,a],'double row')
  return f'(fun x => (doubleton_row hD {idx(i)} {idx(b)} {idx(a)} rfl x).trans or_comm)'
 for i in sorted(pairs):
  x,y,s,t=pair(i)
  lines += [f'private theorem pair_{i} (hD : Exact mem fastKids f) : PairCode mem (f {idx(i)}) (f {idx(x)}) (f {idx(y)}) :=',
   f'  ⟨f {idx(s)}, f {idx(t)}, singleton_row hD {idx(s)} {idx(x)} rfl, {double(t,x,y)}, {double(i,s,t)}⟩','']
 def tup(r):return '('+', '.join(idx(k) for k in r)+')'
 for name,i in graphs.items():
  rs=rmap[name];lst='['+', '.join(map(tup,rs))+']'
  lines += [f'def rows_{name} : List (Fin 333 × Fin 333 × Fin 333) := {lst}','',
   f'theorem graph_{name} (hD : Exact mem fastKids f) (x y : U) : GraphRel mem (f {idx(i)}) x y ↔',
   f'    ∃ r ∈ rows_{name}, x = f r.2.1 ∧ y = f r.2.2 := by',
   f'  apply graph_exact hD {idx(i)} rows_{name} rfl',
   '  intro r hr',
   f'  change r ∈ {lst} at hr']
  if not rs:lines+=['  simp at hr']
  else:
   for k,_,_ in rs[:-1]:
    lines+=['  rcases List.mem_cons.mp hr with h | hr','  · subst r',f'    exact pair_{k} hD']
   k=rs[-1][0];lines += [f'  have h : r = {tup(rs[-1])} := List.mem_singleton.mp hr','  subst r',f'  exact pair_{k} hD']
  lines+=[''];decl.append('graph_'+name)
 # Proof connecting all ambient finite subsets with exact family code.
 lines+=['theorem concrete_finite_family (hD : Exact mem fastKids f)',
   '    (hf : ∀ t : U, (∀ x, mem x t → mem x (f idx171)) ↔ mem t (f idx174))',
   '    (t : U) : mem t (f idx174) ↔',
   '      ((∀ x, mem x t → mem x (f idx171)) ∧ Set.Finite {x : U | mem x t}) :=',
   '  family_finite_iff (singleton_row hD idx171 idx163 rfl) hf t','',
   'theorem concrete_composite (hD : Exact mem fastKids f) (S y : U) : GraphRel mem (f idx189) S y ↔',
   '    mem S (f idx174) ∧ y = f idx83 := by',
   '  rw [graph_composite hD S y, doubleton_row hD idx174 idx0 idx171 rfl S]',
   '  constructor',
   '  · rintro ⟨r, hr, hx, hy⟩',
   '    change r ∈ ['+', '.join(map(tup,rmap['composite']))+'] at hr']
 rs=rmap['composite'];req(len(rs)==2,'composite row count')
 lines+=['    rcases List.mem_cons.mp hr with h | hr','    · subst r',
    f'      exact ⟨Or.{"inl" if rs[0][1]==0 else "inr"} hx,hy⟩',
    f'    · have h : r = {tup(rs[1])} := List.mem_singleton.mp hr',
    '      subst r',f'      exact ⟨Or.{"inl" if rs[1][1]==0 else "inr"} hx,hy⟩',
    '  · rintro ⟨hx,hy⟩','    rcases hx with hx | hx']
 for s in [0,171]:
  row=next(r for r in rs if r[1]==s)
  lines+= [f'    · exact ⟨{tup(row)}, by decide, hx,hy⟩']
 lines+=['','/-- Any finite sum in the decoded zero term space has the same code.',
  '    F is any selected finite enumeration of a family; the conclusion is',
  '    independent of that selection because W is a subsingleton. -/',
  'theorem concrete_composite_sum {C W : Type*} [AddCommMonoid W] [Subsingleton W]',
  '    (hD : Exact mem fastKids f)',
  '    (encode : W → U) (hzero : encode 0 = f idx83) (S : U)',
  '    (hS : mem S (f idx174)) (F : Finset C) (T : C → W) :',
  '    GraphRel mem (f idx189) S (encode (∑ c ∈ F, T c)) := by',
  '  apply (concrete_composite hD S _).mpr',
  '  exact ⟨hS,(congrArg encode (subsingleton_sum F T)).trans hzero⟩',
  '',
  'end DSDFormal.VP13Pinned','']
 decl+=['concrete_finite_family','concrete_composite','concrete_composite_sum']
 lines+=['#print axioms DSDFormal.VP13Pinned.'+n for n in decl]
 a.out.mkdir(parents=True,exist_ok=True)
 dest=a.out/'VP13PinnedDecode.lean';dest.write_text('\n'.join(lines)+'\n')
 # Independently re-read each emitted row list and compare to the canonical diagram.
 for n,rs in rmap.items():
  match=re.search(r'^def rows_'+re.escape(n)+r' : .* := (.*)$',dest.read_text(),re.M)
  req(match is not None,'missing emitted row')
  out=[tuple(map(int,m)) for m in re.findall(r'\(idx(\d+), idx(\d+), idx(\d+)\)',match[1])]
  req(out==rs,'emitted rows '+n)
 report={'status':'SOURCE_DECODE_GENERATED_NOT_KERNEL','witness_sha256':WITNESS,'source_sha256':SOURCE,'source_lean_sha256':sha(dest.read_bytes()),'root_fields':f,'field_label_ordinals':dict(zip(names,labs)),'graphs':{n:{'node':i,'rows':rmap[n]} for n,i in graphs.items()},'pair_nodes':sorted(pairs),'tuple_paths':tuple_rows,'generated_declarations':decl,'roundtrip_actual_rows':True,'field_GF2_tables_verified':True,'zero_module_tables_verified':True,'family_and_composite_tables_verified':True}
 (a.out/'SOURCE_DECODE_RESULT.json').write_text(json.dumps(report,sort_keys=True,indent=2)+'\n')
 print(report['status'],len(graphs),'graphs',len(pairs),'pair nodes',len(decl),'root declarations')
if __name__=='__main__':main()
