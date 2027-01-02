#!/usr/bin/env python3
"""Generate strict Lean snapshot inventory; validate, hash and compare outputs.
First capture is an unapproved candidate. Only a separately reviewed baseline is a gate.
"""
import argparse
import copy
import hashlib
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
MANIFEST_SHA = 'c9bd79a069c444db4e1a392a957a33a022993eeaffa34dd0b4f1014021b96315'
MANIFEST = HERE.parent / '20270101_META02' / 'FROZEN_535.json'
AUDIT = 'DSD_Audit/audits/formal_proof/lean_verification/Audit.lean'
PREFIX = 'DSD_TYPE_ROW '
DEFS = tuple('DSDFormal.Formation.'+s for s in ('psi','activeUnion','soundI','soundV','admitted','trace','compose')) + tuple('DSDFormal.Property.'+s for s in ('defined','depSat','applicationSound','dependencySound','statusCase','derive','complete','reduce'))

class Reject(ValueError): pass

def require(ok, code):
    if not ok: raise Reject(code)

def digest(data): return hashlib.sha256(data).hexdigest()
def canonical(v): return (json.dumps(v, sort_keys=True, ensure_ascii=False, separators=(',', ':'))+'\n').encode()
def unique(pairs):
    result = {}
    for k,v in pairs:
        require(k not in result, 'duplicate JSON key')
        result[k]=v
    return result

def inventory(manifest):
    raw=manifest.read_bytes()
    require(digest(raw)==MANIFEST_SHA, 'manifest pin mismatch')
    rows=json.loads(raw, object_pairs_hook=unique)['ordered_reports']
    names=[r['name'] for r in rows]
    require(len(names)==len(set(names))==535, 'invalid theorem inventory')
    require(not set(names)&set(DEFS) and len(DEFS)==len(set(DEFS))==15, 'definition inventory overlap')
    require(all(re.fullmatch(r'DSDFormal(?:\.[A-Za-z_][A-Za-z0-9_\']*)+', n) for n in names+list(DEFS)), 'invalid name')
    return [('theorem',n) for n in names]+[('definition',n) for n in DEFS]

def generate(repo, manifest, template):
    inv=inventory(manifest)
    audit=(repo/AUDIT).read_text(encoding='utf-8')
    require(digest((repo/AUDIT).read_bytes())==json.loads(manifest.read_bytes())['source_sha256']['Audit.lean'], 'unfrozen Audit.lean imports')
    imports='\n'.join(l for l in audit.splitlines() if l.startswith('import '))
    emits='\n'.join(f'run_cmd emit `{n} '+('true' if k=='definition' else 'false') for k,n in inv)
    source=template.read_text(encoding='utf-8')
    require(source.count('__IMPORTS__')==source.count('__EMITS__')==1,'template placeholders')
    return source.replace('__IMPORTS__',imports).replace('__EMITS__',emits)

def parse_log(raw, inv):
    require(raw.endswith(b'\n') and b'\r' not in raw and b'\x00' not in raw, 'invalid log framing')
    lines=raw.decode('utf-8',errors='strict').splitlines()
    require(len(lines)==len(inv), 'wrong row count')
    rows=[]
    for line,(kind,name) in zip(lines,inv):
        require(line.startswith(PREFIX),'unexpected diagnostic or row prefix')
        r=json.loads(line[len(PREFIX):],object_pairs_hook=unique)
        require(isinstance(r,dict) and set(r)=={'kind','name','levels','type','body'},'wrong row fields')
        require((r['kind'],r['name'])==(kind,name),'inventory/reordering mismatch')
        require(isinstance(r['levels'],list),'invalid universe list')
        require(isinstance(r['type'],list) and len(r['type'])>0 and isinstance(r['type'][0],str),'invalid expression root')
        require((r['body'] is None if kind=='theorem' else isinstance(r['body'],list) and len(r['body'])>0),'invalid body policy')
        rows.append(r)
    return rows

def snapshot(rows):
    return {'schema':'dsd-meta03b-type-candidate-v1','manifest_sha256':MANIFEST_SHA,'theorem_types':535,'selected_definition_bodies':15,
      'rows':[{'name':r['name'],'kind':r['kind'],'type_sha256':digest(canonical({'levels':r['levels'],'type':r['type']})),
              'body_sha256':None if r['body'] is None else digest(canonical({'levels':r['levels'],'body':r['body']}))} for r in rows]}

def log(rows): return b''.join(PREFIX.encode()+canonical(r) for r in rows)

def compare(a,b): require(a==b,'snapshot fingerprint difference')

def controls(raw, inv):
    rows=parse_log(raw,inv); base=snapshot(rows)
    checks={}
    def rejection(label, value, by_compare=False):
        try:
            s=snapshot(parse_log(value,inv))
            if by_compare: compare(base,s)
        except (Reject,ValueError,UnicodeError) as e: checks[label]=str(e);return
        raise RuntimeError('negative control accepted: '+label)
    rejection('missing_row',log(rows[:-1]));rejection('duplicate_row',log(rows+[rows[-1]]))
    rejection('reordered_rows',log([rows[1],rows[0]]+rows[2:]))
    rejection('trailing_warning',raw+b'warning: injected\n')
    rejection('duplicate_key',raw.replace(b'{',b'{"name":"duplicate",',1))
    modified=copy.deepcopy(rows);modified[0]['type']=['sort',['succ',['zero']]] if modified[0]['type']==['sort',['zero']] else ['sort',['zero']];rejection('same_name_changed_type',log(modified),True)
    modified=copy.deepcopy(rows);modified[0]['levels']+=[['str',['anon'],'extra']];rejection('same_name_changed_universe',log(modified),True)
    modified=copy.deepcopy(rows);modified[-1]['body']=['bvar',0] if modified[-1]['body']==['const',['str',['anon'],'True'],[]] else ['const',['str',['anon'],'True'],[]];rejection('same_name_changed_definition_body',log(modified),True)
    return {'status':'PASS_SNAPSHOT_NEGATIVE_CONTROLS','count':len(checks),'checks':checks,'scope':'synthetic output mutations, not proof or external replay'}

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--manifest',type=Path,default=MANIFEST)
    sub=p.add_subparsers(dest='command',required=True)
    g=sub.add_parser('generate');g.add_argument('--repo',type=Path,required=True);g.add_argument('--template',type=Path,default=HERE/'TypeSnapshot.template.lean');g.add_argument('--out',type=Path,required=True)
    s=sub.add_parser('capture');s.add_argument('--log',type=Path,required=True);s.add_argument('--out',type=Path,required=True);s.add_argument('--compare',type=Path)
    t=sub.add_parser('controls');t.add_argument('--log',type=Path,required=True);t.add_argument('--out',type=Path,required=True)
    a=p.parse_args();inv=inventory(a.manifest)
    if a.command=='generate': a.out.write_text(generate(a.repo,a.manifest,a.template),encoding='utf-8');print(f'GENERATED_SNAPSHOT {len(inv)} declarations');return
    raw=a.log.read_bytes()
    if a.command=='controls': obj=controls(raw,inv)
    else:
        obj=snapshot(parse_log(raw,inv))
        if a.compare: compare(json.loads(a.compare.read_bytes(),object_pairs_hook=unique),obj)
    a.out.write_bytes(canonical(obj));print('PASS_SNAPSHOT_'+a.command.upper(),digest(a.out.read_bytes()))

if __name__=='__main__':
    try: main()
    except (Reject,ValueError,UnicodeError,OSError) as exc:
        print('REJECT:',exc,file=sys.stderr);sys.exit(1)
