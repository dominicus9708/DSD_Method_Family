"""Mechanically cross-check the Notion-sourced Claude A draft against the
actual B01 dependency report and Audit.lean. Not a source-fidelity proof."""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import re

def main():
    p = argparse.ArgumentParser()
    p.add_argument('--table', type=Path, required=True)
    p.add_argument('--report', type=Path, required=True)
    p.add_argument('--audit', type=Path, required=True)
    p.add_argument('--tex', type=Path, required=True)
    p.add_argument('--output', type=Path, required=True)
    a = p.parse_args()
    tbl = a.table.read_text(encoding='utf-8')
    rows = re.findall(r'^\| <code>([^<]+)</code> \| ([^\n]+?) \| (C|Cx|F|P|S|H) \| (—|p|pQ|pCQ) \|([^\n]*?)\|$', tbl, re.M)
    deps = {'—':set(),'p':{'propext'},'pQ':{'propext','Quot.sound'},
            'pCQ':{'propext','Classical.choice','Quot.sound'}}
    names = [r[0] for r in rows]
    reports = {}
    for line in a.report.read_text(encoding='utf-8').splitlines():
        m = re.fullmatch(r"'([^']+)' (?:depends on axioms: \[(.*)\]|does not depend on any axioms)", line)
        assert m, line
        name = m[1].removeprefix('DSDFormal.')
        assert name not in reports
        reports[name] = set(m[2].split(', ')) if m[2] else set()
    regs = [x.removeprefix('DSDFormal.') for x in re.findall(r'^#print axioms (\S+)$', a.audit.read_text(encoding='utf-8'), re.M)]
    missing = sorted(set(reports)-set(names))
    extra = sorted(set(names)-set(reports))
    mismatches = [(n,d,sorted(reports[n])) for n,_,_,d,_ in rows if n in reports and deps[d]!=reports[n]]
    duplicate = [x for x,c in collections.Counter(names).items() if c>1]
    reverse = tbl.split('## 원문 항목별 피복 (역방향)')[1].split('## Claude 판정')[0]
    rr = re.findall(r'^\| ([^|]+?) \| (\d+) \|', reverse, re.M)
    zero = [label for label,n in rr if n=='0']
    environments = re.findall(r'^\\begin\{(definition|theorem|proposition|corollary|lemma|countermodel|remark|axiom|closureclause)\}',a.tex.read_text(encoding='utf-8'),re.M)
    sha = lambda f: hashlib.sha256(f.read_bytes()).hexdigest()
    result = {'registered':len(regs),'reports':len(reports),'draft_rows':len(rows),
              'missing_names':missing,'extra_names':extra,'duplicate_rows':duplicate,
              'dependency_mismatch':mismatches,'ordered_registration_match':regs==list(reports)==names,
              'grade_counts':dict(collections.Counter(r[2] for r in rows)),
              'source_numbered_environments':len(environments),'source_environment_types':dict(collections.Counter(environments)),
              'reverse_rows':len(rr),'reverse_zero_rows':len(zero),'reverse_zero_labels':zero,
              'source_hashes':{'table_notion_snapshot':sha(a.table),'report':sha(a.report),'audit':sha(a.audit),'tex':sha(a.tex)},
              'scope':'identity, dependency and count audit only; draft locators and fidelity grades require human/AI source review'}
    assert len(regs)==len(reports)==len(rows)==182
    assert not (missing or extra or duplicate or mismatches)
    assert set(regs)==set(reports) and len(regs)==len(set(regs))
    assert len(environments)==76 and len(rr)==80 and len(zero)==21
    a.output.write_text(json.dumps(result,sort_keys=True,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')

if __name__ == '__main__':
    main()
