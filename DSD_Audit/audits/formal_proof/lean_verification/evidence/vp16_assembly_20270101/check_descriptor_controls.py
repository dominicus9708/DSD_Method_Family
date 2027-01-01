#!/usr/bin/env python3
"""Independent finite-record checks, not kernel proof or arbitrary model test."""
import copy, hashlib, json, sys
from pathlib import Path
W=Path(sys.argv[1]); D=Path(sys.argv[2])
assert hashlib.sha256(W.read_bytes()).hexdigest()=='e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a'
w=json.loads(W.read_bytes()); d=json.loads(D.read_bytes())
nodes=[frozenset(x) for x in w['nodes']]; inverse={x:i for i,x in enumerate(nodes)}
def pair(a,b):
    return inverse[frozenset([inverse[frozenset([a])],inverse[frozenset([a,b])]])]
def decode(r):
    # exhaustive possible-coordinate projection of Kuratowski rows.
    n=nodes[r]; candidates={a for s in n for a in nodes[s]}
    result=[]
    for a in candidates:
        for b in candidates:
            try:
                if pair(a,b)==r: result.append((a,b))
            except KeyError: pass
    assert len(result)==1
    return result[0]
ordinal=[]
for _ in w['field_labels']: ordinal.append(inverse[frozenset(ordinal)])
record=[(r,*decode(r)) for r in sorted(nodes[w['root']])]
by_key={k:(r,v) for r,k,v in record}
assert len(by_key)==55
expected={name:(l,*by_key[l]) for name,l in zip(w['field_labels'],ordinal)}
# external input candidate read from actual VP13 data and verified against independent raw record.
spec={name:(d['field_label_ordinals'][name],by_key[d['field_label_ordinals'][name]][0],v)
      for name,v in d['root_fields'].items()}
graphs={n:[tuple(r) for r in g['rows']] for n,g in d['graphs'].items()}
def require(c,m):
    if not c: raise ValueError(m)
def validate(s,g):
    require(set(s)==set(expected),'field names incomplete')
    require(len({l for l,_,_ in s.values()})==55,'duplicate field label')
    require(s==expected,'name/ordinal/value correspondence')
    require(sorted((r,l,v) for l,r,v in s.values())==record,'exact root rows')
    for name,rows in g.items():
        require(name in d['graphs'], 'unknown graph')
        node=d['graphs'][name]['node']
        require(len(rows)==len(set(rows)),'duplicate graph row')
        require(set(rows)=={(r,*decode(r)) for r in nodes[node]},'actual graph mismatch '+name)
    require(set(g)==set(graphs),'missing graph')
validate(spec,graphs)
tests=[]
def add_spec(name, fn):
    x=copy.deepcopy(spec); fn(x); tests.append((name,x,graphs))
def add_graph(name, fn):
    x=copy.deepcopy(graphs); fn(x); tests.append((name,spec,x))
def swap(a,b):
    return lambda x: x.update({a:x[b],b:x[a]})
add_spec('missing_field',lambda x:x.pop('local_domains'))
add_spec('duplicate_ordinal',lambda x:x.update({'assign_maps':x['assign_graphs']}))
add_spec('equal_valued_label_swap',swap('assign_maps','assign_graphs'))
add_spec('different_type_label_swap',swap('expr','config'))
add_spec('wrong_value',lambda x:x.update({'support':(*x['support'][:2],x['material'][2])}))
add_spec('wrong_record_row',lambda x:x.update({'config':(x['config'][0],x['expr'][1],x['config'][2])}))
add_graph('outer_anchor_replaced',lambda x:x.update({'expr_anchors':x['cfg_anchors']}))
add_graph('inner_anchor_missing',lambda x:x.update({'expr_anchors_inner_0':[]}))
add_graph('local_graph_missing',lambda x:x.pop('local_graphs'))
add_graph('duplicate_term',lambda x:x['term'].extend(x['term']))
add_graph('composite_missing_family',lambda x:x['composite'].pop())
add_graph('inverse_extra_row',lambda x:x['inv'].append((3,0,0)))
rejected={}
for n,s,g in tests:
    try: validate(s,g)
    except ValueError as e: rejected[n]=str(e)
    else: raise AssertionError('accepted '+n)
print(json.dumps({'labels':len(spec),'distinct_value_nodes':len({v for _,_,v in spec.values()}),
                  'graph_tables':len(graphs),'graph_rows':sum(map(len,graphs.values())),
                  'controls_rejected':rejected,'scope':'fixed witness record and decoded graph mutations only'},indent=2,sort_keys=True))
