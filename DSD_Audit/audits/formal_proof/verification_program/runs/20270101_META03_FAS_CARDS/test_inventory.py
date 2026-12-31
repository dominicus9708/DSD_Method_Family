#!/usr/bin/env python3
"""Hash guard controls, not a prose or formula semantic mutation checker."""
import json, tempfile, sys
from pathlib import Path
from build_inventory import build
en,kr,out=map(Path,sys.argv[1:])
baseline=build(en,kr)
assert baseline["count"]==76
assert sum(c["EN"]["proof"] is not None for c in baseline["cards"])==33
assert all(c["review_status"]=="OPEN_SOURCE_LOCATOR_ONLY" for c in baseline["cards"])
cases=[(en,kr,b'\\Longleftrightarrow',b'\\Longrightarrow'),
       (en,kr,b'\\begin{theorem}',b'\\begin{lemma}'),
       (kr,en,b'\\mathcal',b'\\mathbf')]
results=[]
with tempfile.TemporaryDirectory() as t:
    for src,other,old,new in cases:
        x=Path(t)/'mutated.tex'
        data=src.read_bytes()
        assert old in data
        x.write_bytes(data.replace(old,new,1))
        try:
            build(x,other) if src==en else build(other,x)
        except ValueError as e:
            assert 'hash mismatch' in str(e)
            results.append(dict(language='EN' if src==en else 'KR',old=old.decode(),new=new.decode(),outcome='REJECTED_BY_SOURCE_HASH'))
        else:
            raise AssertionError('mutation accepted')
out.write_text(json.dumps(dict(count=76,proofs=33,scope='source hash guard only, not semantic mutation detection',negative_controls=results),indent=2,sort_keys=True)+'\n')
print('76 locators; 33 attached proofs; 3/3 source hash mutations rejected')
