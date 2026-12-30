#!/usr/bin/env python3
"""Generate Lean witness table from pinned VP10 bytes; Lean validates conditions.
The generator is not a proof checker or a ZFC syntax translation."""
import argparse, hashlib, json
from pathlib import Path

PIN = 'e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a'

def make(raw: bytes) -> str:
    if hashlib.sha256(raw).hexdigest() != PIN:
        raise ValueError('Wrong VP10 witness')
    nodes = json.loads(raw)['nodes']
    if len(nodes) != 333:
        raise ValueError('Wrong node count')
    if any(type(k) is not int or not 0 <= k < i for i, row in enumerate(nodes) for k in row):
        raise ValueError('Invalid node reference')
    if any(row != sorted(set(row)) for row in nodes) or len({tuple(row) for row in nodes}) != len(nodes):
        raise ValueError('Noncanonical or duplicate nodes')
    lines = [
        'import VP12Diagram',
        '',
        'namespace DSDFormal.VP12Witness333',
        'open DSDFormal.VP12Diagram',
        '',
        '/- Generated from exact VP10 WITNESS.json: SHA256 '+PIN+' -/',
        'def table : Array (List Nat) := #[']
    lines += ['  ['+', '.join(map(str,row))+']'+(',' if i+1<len(nodes) else '') for i,row in enumerate(nodes)]
    lines += [
        ']',
        'def kids (i : Nat) : List Nat := (table[i]?).getD []',
        '',
        '/- Kernel reduction (decide), not native_decide or external oracle. -/',
        'set_option maxRecDepth 100000 in',
        'set_option maxHeartbeats 0 in',
        'theorem earlier333 : Earlier kids 333 :=',
        '  earlier_of_check (by decide)',
        '',
        'set_option maxRecDepth 100000 in',
        'set_option maxHeartbeats 0 in',
        'theorem separate333 : Separate kids 333 :=',
        '  separate_of_check (by decide)',
        '',
        'theorem witness333 {U : Type*} (mem : U → U → Prop)',
        '    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)',
        '    (adjoin : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ mem x a ∨ x = b) :',
        '    ∃ f : Nat → U, Exact mem kids 333 f ∧ InjectiveBelow 333 f :=',
        '  realize_diagram mem empty adjoin kids 333 earlier333 separate333',
        '',
        'end DSDFormal.VP12Witness333',
        '',
        '#print axioms DSDFormal.VP12Witness333.earlier333',
        '#print axioms DSDFormal.VP12Witness333.separate333',
        '#print axioms DSDFormal.VP12Witness333.witness333',
        '']
    return '\n'.join(lines)

if __name__ == '__main__':
    p=argparse.ArgumentParser();p.add_argument('witness',type=Path);p.add_argument('output',type=Path)
    a=p.parse_args();a.output.write_text(make(a.witness.read_bytes()),encoding='utf-8')
