#!/usr/bin/env python3
"""Generate pinned record/ambient graph and tuple exact proofs from fixed VP13 data."""
import json, hashlib, sys
from pathlib import Path
w=Path(sys.argv[1]); d=Path(sys.argv[2]); dest=Path(sys.argv[3])
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(w)=='e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a'
assert sha(d)=='1edec695f772f955561ff77d668e2387846200d6b59f5746add6fc3aef97a9d3'
W=json.loads(w.read_bytes()); D=json.loads(d.read_bytes())
ns=W['nodes']; fields=D['root_fields']; labels=D['field_label_ordinals']
def pair(k):
    row=ns[k]; s=next(i for i in row if len(ns[i])==1)
    a=ns[s][0]; t=next((i for i in row if i!=s),s)
    b=next((x for x in ns[t] if x!=a),a)
    return a,b,s,t
name=lambda n:'fld_'+n
idx=lambda n:'idx'+str(n)
def code(n): return 'f '+idx(n)
order=[next(n for n in labels if labels[n]==k) for _,k,_ in D['graphs']['record']['rows']]
assert len(order)==len(set(order))==55
assert all(fields[n]==v for n,(_,_,v) in zip(order,D['graphs']['record']['rows']))
lines=['import VP15PinnedAlgebra','','namespace DSDFormal.VP16Record',
'open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP13Pinned DSDFormal.VP14Pinned',
'set_option maxHeartbeats 0','set_option maxRecDepth 100000',
'variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}','',
'inductive Label where']+['  | '+name(n) for n in order]+['  deriving DecidableEq','']
for defn,values in [('labelCode',labels),('valueCode',fields),('rowCode',{n:r[0] for n,r in zip(order,D['graphs']['record']['rows'])})]:
    lines += [f'def {defn} : Label → Fin 333']+[f'  | .{name(n)} => {idx(values[n])}' for n in order]+['']
lines += ['def everyLabel : List Label := ['+', '.join('.'+name(n) for n in order)+']',
'','theorem every_label (l : Label) : l ∈ everyLabel := by','  cases l <;> decide','',
'def inverseLabel (i : Fin 333) : Label := match i.val with']+[f'  | {labels[n]} => .{name(n)}' for n in order]+['  | _ => .'+name(order[0]),'',
'theorem label_injective : Function.Injective labelCode := by',
'  have hl : ∀ l : Label, inverseLabel (labelCode l) = l := by','    intro l','    cases l <;> rfl',
'  exact Function.LeftInverse.injective hl','',
'theorem exact_rows : everyLabel.map (fun l => (rowCode l,labelCode l,valueCode l)) = rows_record := by','  decide','',
'theorem record_lookup (hD : Exact mem fastKids f) (x y : U) :',
'    GraphRel mem (f idx332) x y ↔ ∃ l : Label, x = f (labelCode l) ∧ y = f (valueCode l) := by',
'  rw [graph_record hD x y, ← exact_rows]','  constructor',
'  · rintro ⟨r,hr,hx,hy⟩','    obtain ⟨l,_,rfl⟩ := List.mem_map.mp hr','    exact ⟨l,hx,hy⟩',
'  · rintro ⟨l,hx,hy⟩','    exact ⟨_, List.mem_map.mpr ⟨l,every_label l,rfl⟩,hx,hy⟩','',
'theorem record_label_value (hD : Exact mem fastKids f) (hi : Function.Injective f) (l : Label) (y : U) :',
'    GraphRel mem (f idx332) (f (labelCode l)) y ↔ y = f (valueCode l) := by',
'  rw [record_lookup hD]','  constructor','  · rintro ⟨k,hk,hy⟩','    have he := label_injective (hi hk)','    subst k','    exact hy',
'  · intro hy','    exact ⟨l,rfl,hy⟩','',
'theorem graph_single_iff (g a b : U) (rows : List (Fin 333 × Fin 333 × Fin 333))',
'    (r : Fin 333 × Fin 333 × Fin 333) (hr : rows = [r])',
'    (h : ∀ x y, GraphRel mem g x y ↔ ∃ t ∈ rows, x = f t.2.1 ∧ y = f t.2.2)',
'    (ha : f r.2.1 = a) (hb : f r.2.2 = b) (x y : U) :',
'    GraphRel mem g x y ↔ x = a ∧ y = b := by',
'  rw [h x y, hr]','  constructor','  · rintro ⟨t,ht,hx,hy⟩','    have he := List.mem_singleton.mp ht','    subst t','    exact ⟨hx.trans ha,hy.trans hb⟩','  · rintro ⟨hx,hy⟩','    exact ⟨r,by simp,hx.trans ha.symm,hy.trans hb.symm⟩','']
roots=['every_label','label_injective','exact_rows','record_lookup','record_label_value','graph_single_iff']
# exact original graph singleton, including nested ones.
for n,g in D['graphs'].items():
    if len(g['rows'])!=1: continue
    r,a,b=g['rows'][0]; nm='exact_'+n
    lines += [f'theorem {nm} (hD : Exact mem fastKids f) (x y : U) :',
        f'    GraphRel mem ({code(g["node"])}) x y ↔ x = {code(a)} ∧ y = {code(b)} :=',
        f'  graph_single_iff _ _ _ rows_{n} ({idx(r)},{idx(a)},{idx(b)}) rfl (graph_{n} hD) rfl rfl x y','']
    roots.append(nm)
# Exact member sets (all singleton or empty fields; include value space and inner domain).
for n,v in fields.items():
    if len(ns[v])==1:
        a=ns[v][0]; nm='members_'+n
        lines += [f'theorem {nm} (hD : Exact mem fastKids f) (x : U) : mem x ({code(v)}) ↔ x = {code(a)} :=',
            f'  singleton_row hD {idx(v)} {idx(a)} rfl x','']
        roots.append(nm)
    elif not ns[v]:
        nm='members_'+n
        lines += [f'theorem {nm} (hD : Exact mem fastKids f) (x : U) : ¬ mem x ({code(v)}) :=',
                '  pinned_empty hD x','']
        roots.append(nm)
lines += ['theorem members_value_space (hD : Exact mem fastKids f) (x : U) : mem x (f idx90) ↔ x = f idx70 :=',
          '  singleton_row hD idx90 idx70 rfl x','']
roots.append('members_value_space')
# Exact role/tuple coordinate decoding for nested right-associated pairs:
# first construct the actual pairs, then use injectivity at every level.
need=set()
for n,r in D['tuple_paths'].items():
    q=r[0]['row']; c=r[0]['coordinates']
    for a in c[:-1]:
        need.add(q); aa,q,_,_=pair(q); assert a==aa
    assert q==c[-1]
need.add(75) # local (config,kind) key
def double(i,a,b):
    if a==b: return f'diagonal_row hD {idx(i)} {idx(a)} rfl'
    if ns[i]==[a,b]: return f'doubleton_row hD {idx(i)} {idx(a)} {idx(b)} rfl'
    assert ns[i]==[b,a]
    return f'(fun x => (doubleton_row hD {idx(i)} {idx(b)} {idx(a)} rfl x).trans or_comm)'
for q in sorted(need):
    a,b,s,t=pair(q)
    lines += [f'private theorem p{q} (hD : Exact mem fastKids f) : PairCode mem ({code(q)}) ({code(a)}) ({code(b)}) :=',
    f'  ⟨{code(s)}, {code(t)}, singleton_row hD {idx(s)} {idx(a)} rfl, {double(t,a,b)}, {double(q,s,t)}⟩','']
# Explicit fixed arity tuple code with arbitrary ambient coordinates.
for ar in (2,4,5):
    xs=[f'x{i}' for i in range(ar)]
    ts=[f't{i}' for i in range(ar-2)]
    if ar==2: body='PairCode mem r x0 x1'
    else:
        chain=[f'PairCode mem {a} {x} {b}' for a,x,b in zip(['r']+ts,xs,ts+[xs[-1]])]
        body='∃ '+' '.join(ts)+', '+' ∧ '.join(chain)
    lines += [f'def Tuple{ar} (mem : U → U → Prop) (r '+ ' '.join(xs)+' : U) : Prop :=', '  '+body,'']
# Fix general exact membership for each tuple relation. No assumption that
# tuple coordinates are already in the intended carrier.
for n,paths in D['tuple_paths'].items():
    path=paths[0]; q=path['row']; cs=path['coordinates']; ar=len(cs); xs=[f'x{i}' for i in range(ar)]
    qs=[q]; tails=[]
    for i in range(ar-2):
        _,tail,_,_=pair(qs[-1]); tails.append(tail); qs.append(tail)
    nm='tuple_'+n; g=fields[n]
    lines += [f'theorem {nm} (hD : Exact mem fastKids f) ('+' '.join(xs)+' : U) :',
      f'    (∃ r, mem r ({code(g)}) ∧ Tuple{ar} mem r '+' '.join(xs)+') ↔',
      '    '+' ∧ '.join(f'{x} = {code(c)}' for x,c in zip(xs,cs))+' := by',
      '  constructor',
      '  · rintro ⟨r,hr,ht⟩',
      f'    have he := (singleton_row hD {idx(g)} {idx(q)} rfl r).mp hr',
      '    subst r']
    if ar>2:
        lines += ['    rcases ht with ⟨'+','.join(f't{i}' for i in range(ar-2))+','+','.join(f'h{i}' for i in range(ar-1))+'⟩']
    else: lines += ['    have h0 := ht']
    for i,qi in enumerate(qs):
        lines += [f'    obtain ⟨e{i},e{i+1 if i==len(qs)-1 else "t"+str(i)}⟩ := pair_code_injective mem h{i} (p{qi} hD)']
        if i<len(qs)-1: lines += [f'    subst t{i}']
    lines += ['    exact ⟨'+','.join(f'e{i}' for i in range(ar))+'⟩',
      '  · rintro ⟨'+','.join('rfl' for _ in xs)+'⟩',
      f'    refine ⟨{code(q)},(singleton_row hD {idx(g)} {idx(q)} rfl _).mpr rfl,?_⟩']
    if ar==2: lines += [f'    exact p{q} hD','']
    else: lines += ['    exact ⟨'+','.join([code(t) for t in tails]+[f'p{qi} hD' for qi in qs])+'⟩','']
    roots.append(nm)
lines+=['theorem local_key_pair (hD : Exact mem fastKids f) : PairCode mem (f idx75) (f idx30) (f idx43) := p75 hD','']
roots.append('local_key_pair')
lines+=['end DSDFormal.VP16Record']+['#print axioms DSDFormal.VP16Record.'+n for n in roots]
dest.write_text('\n'.join(lines)+'\n')
print(len(roots), 'candidate roots')
