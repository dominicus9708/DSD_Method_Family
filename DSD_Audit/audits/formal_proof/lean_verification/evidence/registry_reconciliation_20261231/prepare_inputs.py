#!/usr/bin/env python3
"""Recover exact audit inputs from historical commits in a local Git clone."""
import argparse, hashlib, json, pathlib, subprocess
P=pathlib.Path
p=argparse.ArgumentParser();p.add_argument('--repo',type=P,required=True);p.add_argument('--out',type=P,required=True);a=p.parse_args()
a.out.mkdir(parents=True,exist_ok=True)
manifest=P(__file__).with_name('INPUT_MANIFEST.json')
for item in json.loads(manifest.read_text()):
    raw=subprocess.check_output(['git','-C',str(a.repo),'show',item['ref']+':'+item['path']])
    if hashlib.sha256(raw).hexdigest()!=item['sha256']:raise SystemExit('hash mismatch: '+item['name'])
    path=a.out/item['name'];path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(raw)
(a.out/'INPUT_MANIFEST.json').write_bytes(manifest.read_bytes())
print('All 20 historical files recovered from pinned commits' if len(json.loads(manifest.read_text()))==20 else 'All historical files recovered from pinned commits')
