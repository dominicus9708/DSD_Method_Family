#!/usr/bin/env python3
"""Frozen-V2 source locator inventory only, not semantic equivalence certification."""
import hashlib, json, re, sys
from pathlib import Path
PIN={"EN":"9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7",
     "KR":"0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3"}
ENVS="axiom|closureclause|theorem|proposition|lemma|corollary|definition|model|countermodel|example|remark"
PAT=re.compile(r"(?m)^\\begin\{("+ENVS+r")\}(?:\[([^\n]*?)\])?.*?^\\end\{\1\}",re.S)
SEC=re.compile(r"(?m)^\\section\{([^\n]*?)\}")
PROOF=re.compile(r"\s*\\begin\{proof\}.*?^\\end\{proof\}",re.S|re.M)
ROMAN=["I","II","III","IV","V","VI","VII"]
def sha(b):return hashlib.sha256(b).hexdigest()
def check(cond,msg):
    if not cond:raise ValueError(msg)
def scan(path,lang):
    raw=path.read_bytes()
    check(sha(raw)==PIN[lang],lang+" hash mismatch")
    s=raw.decode()
    start=s.index("\\begin{document}")
    end=s.index("\\appendix")
    body=s[start:end]
    check("theorem}{Theorem}[section]" in s or "[section]" in s,"counter scheme missing")
    no=0
    per_sec={}
    all_results=[]
    for m in PAT.finditer(body):
        sec=list(SEC.finditer(body,0,m.start()))
        check(bool(sec),"missing section")
        sn=len(sec)
        env=m.group(1)
        if env in ("axiom","closureclause"):
            no+=1
            number=ROMAN[no-1]
        else:
            per_sec[sn]=per_sec.get(sn,0)+1
            number=f"{sn}.{per_sec[sn]}"
        first=start+m.start()
        last=start+m.end()
        proof=PROOF.match(s,last)
        pr=None
        if proof:
            p=last+proof.group().index("\\begin{proof}")
            pr=dict(start_line=s.count("\n",0,p)+1,end_line=s.count("\n",0,proof.end())+1,sha256=sha(s[p:proof.end()].encode()))
        all_results.append(dict(environment=env,number=number,title=m.group(2),section=sn,section_title=sec[-1].group(1),
          start_line=s.count("\n",0,first)+1,end_line=s.count("\n",0,last)+1,
          sha256=sha(s[first:last].encode()),proof=pr))
    check(len(all_results)==76 and no==7,f"{lang} statement count {len(all_results)} or axiom count {no}")
    check(len({(a['environment'],a['number']) for a in all_results})==76,lang+" duplicate locators")
    # Fail closed if any numbered environment in body was skipped.
    begins=re.findall(r"(?m)^\\begin\{("+ENVS+r")\}",body)
    check(begins==[x['environment'] for x in all_results],lang+" skipped block")
    return all_results

def build(en,kr):
    a,b=scan(en,"EN"),scan(kr,"KR")
    cards=[]
    for i,(x,y) in enumerate(zip(a,b),1):
        check((x["environment"],x["number"])==(y["environment"],y["number"]),"EN/KR locator mismatch")
        check((x["proof"] is None)==(y["proof"] is None),"direct proof presence mismatch")
        cards.append(dict(id=f"FAS-V2-{i:03d}",EN=x,KR=y,
            review_status="OPEN_SOURCE_LOCATOR_ONLY",semantic_review={
                "hypotheses":None,"quantified_domain":None,"conclusion":None,
                "direction":None,"lean_exact_types":None,"omitted_subclaims":None,
                "nonvacuity_witness":None,"en_kr_prose_review":None,
                "independent_reviewer":None}))
    return dict(status="76_SOURCE_LOCATORS_LOCKED_SEMANTIC_CARDS_OPEN",source_sha256=PIN,count=len(cards),cards=cards)
if __name__=="__main__":
    en,kr,out=map(Path,sys.argv[1:])
    result=build(en,kr)
    out.write_text(json.dumps(result,ensure_ascii=False,sort_keys=True,indent=2)+"\n")
    print(result["status"],result["count"])
