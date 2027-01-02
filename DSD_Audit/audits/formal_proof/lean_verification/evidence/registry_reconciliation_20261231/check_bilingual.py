#!/usr/bin/env python3
"""Bounded TeX structural, math and exact proof-only regression.
No general TeX parser, natural-language translation proof or compiler substitute.
"""
import argparse, collections, hashlib, json, pathlib, re
P=pathlib.Path
PIN={"EN":{"v2":"9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7","candidate":"ac4943ee35382ecaa679cb3c3b53097eed656a602ce1a9cef83607c3d5abb17b"},"KR":{"v2":"0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3","candidate":"10252aa5a02ae04e6a6afa08f8c167b881de5407f866e60dce44c93d982e94a0"}}
NUMBERED="axiom|closureclause|theorem|proposition|lemma|corollary|definition|model|countermodel|example|remark"
BLOCK=re.compile(r'(?m)^\\(?:(section|subsection|subsubsection|paragraph)\*?\{|begin\{('+NUMBERED+r'|proof)\})')
MATH=re.compile(r'(?<!\\)\\\((.*?)\\\)|(?<!\\)\\\[(.*?)\\\]',re.S)
def sha(x):return hashlib.sha256(x).hexdigest()
def req(b,msg):
    if not b:raise ValueError(msg)
def document(s):
    req(s.count('\\begin{document}')==1 and s.count('\\end{document}')==1,"not one document")
    return s[s.index('\\begin{document}'):s.index('\\end{document}')+len('\\end{document}')]
def blocks(s):
    t=document(s); matches=list(BLOCK.finditer(t)); start=[0]+[m.start() for m in matches]+[len(t)]
    return [("preamble" if i==0 else matches[i-1].group(1) or matches[i-1].group(2),t[a:b],s.count('\n',0,s.index(t)+a)+1) for i,(a,b) in enumerate(zip(start,start[1:]))]
def form_norm(s,display):
    # Do NOT coalesce whitespace after command words: \foo x != \foox.
    # Whitespace adjacent to ordinary TeX control words is a separator token.
    return tuple(re.findall(r'\\[A-Za-z]+|\\[^A-Za-z]|[^\s]',s))
def normalize(s,display):
    t=list(form_norm(s,display))
    # Sentence-final period/comma only. A period inside an aligned/cases last
    # cell is formatting when it immediately precedes the final end tag.
    if display:
        if t and t[-1] in ('.',','):t.pop()
        for env in ('aligned','cases'):
            end=list(form_norm('\\end{'+env+'}',False))
            if len(t)>len(end) and t[-len(end):]==end and t[-len(end)-1] in ('.',','):
                del t[-len(end)-1]
    return tuple(t)
def formulas(t):
    return ([normalize(m.group(1),False) for m in MATH.finditer(t) if m.group(1) is not None],
            [normalize(m.group(2),True) for m in MATH.finditer(t) if m.group(2) is not None])
def env_structure(s):
    return re.findall(r'\\(begin|end)\{([^}]+)\}',document(s))
def ordered_refs(s,cmd):
    return re.findall(r'\\'+cmd+r'\{([^}]+)\}',document(s))
def structure(s):
    x=env_structure(s);stack=[]
    for op,env in x:
        if op=='begin': stack.append(env)
        else:
            req(bool(stack) and stack[-1]==env,'unbalanced environment '+env);stack.pop()
    req(not stack,'unclosed environment')
    labels=ordered_refs(s,'label');refs=ordered_refs(s,'ref');cites=ordered_refs(s,'cite');bib=ordered_refs(s,'bibitem')
    req(len(labels)==len(set(labels)),'duplicate label')
    req(set(refs)<=set(labels),'unresolved reference')
    req(all(c in bib for cc in cites for c in cc.split(',')),'unresolved citation')
    return {"env":x,"labels":labels,"refs":refs,"cites":cites,"bib":bib}
# Reviewed exceptions are retained by anchored heading/line, not broad rules.
# Exact prose is checked by substring (so a removed "zero" or "basis vector" is rejected).
def allowed_inline_diff(ek,kk,en,kr,e,k):
    if ek=='paragraph' and 'Interpretation of branching index zero' in en and '분기 지수 0의 해석' in kr:
        return collections.Counter(e)-collections.Counter(k)==collections.Counter({('0',):1}) and not collections.Counter(k)-collections.Counter(e) and 'The index \\(0\\) denotes' in en and '지수 0은' in kr, 'index 0 printed in Korean prose'
    if ek=='proof' and 'the corresponding basis vector' in en and '대응하는 기저벡터를 \\(e_c\\)라 하여' in kr:
        return collections.Counter(k)-collections.Counter(e)==collections.Counter({('e','_','c'):1}) and not collections.Counter(e)-collections.Counter(k) and '\\(T_L(c)=e_c\\)' in en and '\\(T_L(c)=e_c\\)' in kr, 'basis vector name explicitly repeated in Korean'
    return False,''
def compare(en,kr):
    a,b=blocks(en),blocks(kr);req(len(a)==len(b),"block count mismatch")
    A,B=structure(en),structure(kr);req(A==B,"environment, cross-reference or bibliography structure mismatch")
    counts=collections.Counter();exceptions=[];differences=[]
    # Ordered display sequence; inline multiset within each semantic block
    # permits grammar-specific reordering. Check unnormalized math delimiters count via regex.
    for i,((ek,et,el),(kk,kt,kl)) in enumerate(zip(a,b)):
        req(ek==kk,f"block kind mismatch {i}")
        ef,kf=formulas(et),formulas(kt)
        counts['blocks']+=1;counts['display_en']+=len(ef[1]);counts['display_kr']+=len(kf[1]);counts['inline_en']+=len(ef[0]);counts['inline_kr']+=len(kf[0])
        if ef[1]!=kf[1]:differences.append({"block":i,"EN_line":el,"KR_line":kl,"kind":ek,"field":"ordered_display"})
        if ek=='paragraph' and 'Interpretation of branching index zero' in et:
            req('지수 0은' in kt,'reviewed zero-index prose anchor changed')
        if ek=='proof' and 'the corresponding basis vector' in et:
            req('대응하는 기저벡터를 \\(e_c\\)라 하여' in kt,'reviewed basis-vector prose anchor changed')
        if collections.Counter(ef[0])!=collections.Counter(kf[0]):
            ok,why=allowed_inline_diff(ek,kk,et,kt,ef[0],kf[0])
            if ok:exceptions.append({"block":i,"EN_line":el,"KR_line":kl,"why":why})
            else:differences.append({"block":i,"EN_line":el,"KR_line":kl,"kind":ek,"field":"inline_multiset"})
    req(not differences,f"unreviewed math discrepancies: {differences}")
    # Check inside each numbered statement independently of its trailing prose.
    numbered_pat=re.compile(r'\\begin\{('+NUMBERED+r')\}(.*?)\\end\{\1\}',re.S)
    sa,sb=[list(numbered_pat.finditer(document(x))) for x in (en,kr)]
    req(len(sa)==len(sb)==76,'statement count mismatch')
    for idx,(x,y) in enumerate(zip(sa,sb),1):
        req(x.group(1)==y.group(1),f'statement environment mismatch {idx}')
        f,g=formulas(x.group(2)),formulas(y.group(2))
        req(f[1]==g[1] and collections.Counter(f[0])==collections.Counter(g[0]),f'numbered statement math mismatch {idx}')
    count=collections.Counter(env for op,env in A['env'] if op=='begin');numbered=sum(count[x] for x in NUMBERED.split('|'))
    return dict(counts,numbered_environments=numbered,numbered_statement_math_checks=len(sa),proof_environments=count['proof'],label_count=len(A['labels']),citation_count=len(A['cites']),inline_reviewed_exceptions=exceptions,unreviewed_math_differences=differences)
def replacement(base,cand,expected):
    pattern=re.compile(r'\\begin\{proof\}.*?\\end\{proof\}',re.S)
    matches=[m for m in pattern.finditer(base) if '(F1)--(F3)' in m.group() and '(F6)' in m.group()]
    req(len(matches)==1,'unique baseline Prop 6.3 proof not found')
    m=matches[0]
    req(base[:m.start()]+expected+base[m.end():]==cand,'not exact approved candidate proof substitution')
    return {"old_start_line":base.count('\n',0,m.start())+1,"old_end_line":base.count('\n',0,m.end())+1}
def run(v2,cand,decision,pin=True):
    results={}
    proofs=re.findall(r'```latex\n(.*?)\n```',decision,re.S);req(len(proofs)==2,'expected two approved draft snippets')
    for l,proof in zip(("EN","KR"),proofs):
        if pin:
            req(sha(v2[l].encode())==PIN[l]['v2'],l+' baseline hash mismatch')
            req(sha(cand[l].encode())==PIN[l]['candidate'],l+' candidate hash mismatch')
        results[l]=replacement(v2[l],cand[l],proof)
    old=compare(v2['EN'],v2['KR']);new=compare(cand['EN'],cand['KR'])
    req(old['numbered_environments']==new['numbered_environments']==76,'numbered environment count')
    req(old['proof_environments']==new['proof_environments']==33,'proof environment count')
    return {"status":"PASS_BOUNDED_STRUCTURAL_MATH_REGRESSION","baseline":old,"candidate":new,"proof_only_replacement":results,"hashes":{l:{"v2":sha(v2[l].encode()),"candidate":sha(cand[l].encode())} for l in v2},"scope":"Reviewed display punctuation normalization and inline reordering/2 explicit differences. Not proof of prose translation equivalence, general LaTeX parser, compilation, or semantic correctness. V2 and candidate input files are not modified."}
def main():
    p=argparse.ArgumentParser();p.add_argument('--inputs',type=P,required=True);p.add_argument('--decision',type=P,required=True);p.add_argument('--out',type=P,required=True);a=p.parse_args()
    v2={l:(a.inputs/f'FAS_{l}_EDITORIAL_V2.tex').read_bytes().decode() for l in ('EN','KR')}
    c={l:(a.inputs/f'FAS_{l}_R01_PROP63_CANDIDATE.tex').read_bytes().decode() for l in ('EN','KR')}
    r=run(v2,c,a.decision.read_text());a.out.write_text(json.dumps(r,indent=2,sort_keys=True,ensure_ascii=False)+'\n');print(r['status'],r['baseline'],r['candidate'])
if __name__=='__main__':main()
