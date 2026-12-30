#!/usr/bin/env python3
"""Reconcile the frozen 535-line inventory with recorded source-review grades.
Grade attribution and replay status are deliberately separate. No proof coverage inference.
"""
import argparse, collections, hashlib, json, pathlib, re
from reconcile_registry import reports, verify, group
P=pathlib.Path
GRADES=("C","Cx","F","P","S","H")
JOINT={"B052","B071","B10","B10D","B101","B102","B103"}
OPEN={"B08","B081","B09D2","B09Grid","B091","B11","B12","B13"}
def req(b,msg):
    if not b: raise ValueError(msg)
def sha(b): return hashlib.sha256(b).hexdigest()
def decl(name):
    name=name.strip('`')
    return name if name.startswith("DSDFormal.") else "DSDFormal."+ (name if name.startswith(("Formation.","Property.","L03c.")) else "Formation."+name)
def depcode(s):
    if s in {"none","—"}:return set()
    req(bool(s) and set(s)<=set("pCQ") and len(set(s))==len(s),f"bad dependency code {s}")
    return {v for k,v in {"p":"propext","C":"Classical.choice","Q":"Quot.sound"}.items() if k in s}
def rows(path):
    for line in path.read_text().splitlines():
        if line.startswith("|") and line.endswith("|"):
            yield [c.strip() for c in re.split(r"(?<!\\)\|",line)[1:-1]]
def compile_registry(root):
    for item in json.loads((root/"INPUT_MANIFEST.json").read_text()):
        req(sha((root/item["name"]).read_bytes())==item["sha256"],"input manifest mismatch: "+item["name"])
    review=root/"reviews"
    raw=(root/"B103_d4baedbf_dependencies.txt").read_bytes()
    prior=(root/"B102_c8572eb9_dependencies.txt").read_bytes()
    claude=(root/"B103_535_claude_replay_audit.log").read_bytes()
    req(sha(raw)=="05519a980f890542d5e0074608724b67f2b93cc5f37793de172e1bf9c43b7360","unpinned 535 report")
    req(raw==claude,"independent replay mismatch")
    req(raw.startswith(prior),"533 prefix mismatch")
    old=verify(prior,(review/"A_CORRESPONDENCE_DRAFT.md").read_bytes(),(review/"A_ADDENDUM_B02_B023.md").read_bytes(),(root/"A_REVERSE_DELTA.json").read_bytes())
    rr=reports(raw); deps=dict(rr); mapping={}
    req(len(rr)==535,"count mismatch")
    def add(name,loc,grade,file,code=None,kind="recorded_row"):
        name=decl(name)
        req(name in deps,f"unknown declaration: {name}")
        req(name not in mapping,f"duplicate grade: {name}")
        req(grade in GRADES,f"invalid grade {grade} on {name}")
        if code is not None: req(depcode(code)==deps[name],f"dependency mismatch: {name}")
        mapping[name]={"grade":grade,"locator":loc,"review_evidence":file,"attribution":kind,"dependency_in_grade_evidence_checked":code is not None}
    def table(file,grade_col=2,dep_col=3,prefix="",allowed=None):
        for c in rows(review/file):
            if len(c)<=max(grade_col,dep_col or 0) or c[grade_col] not in GRADES:continue
            name=c[0].strip('`')
            if allowed and not name.startswith(allowed):continue
            add(prefix+name,c[1],c[grade_col],file,c[dep_col] if dep_col is not None else None)
    table("A_CORRESPONDENCE_DRAFT.md",allowed=("Formation.","Property.","L03c."))
    table("A_ADDENDUM_B02_B023.md",allowed=("Formation.",))
    table("A_ADDENDUM_B05_B03_B04_B06_GPT_REVIEW.md",grade_col=3,dep_col=4,allowed=("B05.","B03.","B04.","B06."))
    table("A_ADDENDUM_B07_GPT_REVIEW.md",allowed=("B07.",))
    table("CLAUDE_B052_REVIEW_B071_OBLIGATIONS.md",allowed=("B052.","B071."))
    table("A_ADDENDUM_B08_GPT_REVIEW.md",allowed=("B08.",))
    f="A_ADDENDUM_B081_B09_GPT_REVIEW.md"
    for n,_ in rr:
        g=group(n); leaf=n.rsplit(".",1)[-1]
        if g=="B081":add(n,"Cor 6.26" if leaf.startswith("channel_") else "Thm 6.20(iv)", "H" if leaf=="channel_cardinal_eq" else "F",f,kind="recorded_named_or_group_rule")
        elif g in ("B09D2","B09Grid"):add(n,"§7.3 D2" if g=="B09D2" else "§7.4 3×3", "H" if g=="B09Grid" and leaf in {"three_role_sum","card_of_iff"} else "C",f,kind="recorded_named_or_group_rule")
    table("A_ADDENDUM_B091_GPT_REVIEW.md",dep_col=None,prefix="B091.")
    # B11 and B13 original review specifies aggregate, not each declaration grade.
    # These explicit provisional assignments are new reconstruction, not retroactive attribution.
    f11={"forward_id_comp","forward_comp_id","forward_assoc","emb_id_comp","emb_comp_id","emb_assoc","embedding_inclusion_objects","embedding_inclusion_hom_injective","embedding_inclusion_exact","submodel_refl","submodel_trans"}
    f12={"reduce_refl","reduce_comp","full_reduce_truncation","prop_2_5_full","static_closure_ii_full"}
    h13={"kept_expression_exists","induced_predicates"}
    for n,_ in rr:
        g=group(n);leaf=n.rsplit(".",1)[-1]
        if g=="B11":add(n,"Cor 6.6" if leaf.startswith(("forward_","category_","emb_","embedding_")) else "Cor 6.7","F" if leaf in f11 else "H","A_ADDENDUM_B11_GPT_REVIEW.md",kind="new_provisional_row_assignment_from_group_review")
        elif g=="B12":add(n,"Def 2.4; Prop 2.5; Thm 6.20(ii)","F" if leaf in f12 else "H","A_ADDENDUM_B12_GPT_REVIEW.md",kind="recorded_named_or_group_rule")
        elif g=="B13":add(n,"Remark 6.9","H" if leaf in h13 else "C","A_ADDENDUM_B13_GPT_REVIEW.md",kind="new_provisional_row_assignment_from_group_review")
    table("A_ADDENDUM_B10_GPT_REVIEW.md",allowed=("B10.","B10D."))
    for n,_ in rr:
        if group(n)=="B101":add(n,"Thm 7.3; Cor 7.4","H" if n.endswith(".assignment_exact") else "F","A_ADDENDUM_B101_GPT_REVIEW.md",kind="recorded_named_or_group_rule")
    for g,loc in [("B102","Thm 6.17(i)"),("B103","Def 6.1")]:
        file=f"A_ADDENDUM_{g}_GPT_REVIEW.md"
        for c in rows(review/file):
            if len(c)>=3 and c[1] in GRADES:add(g+"."+c[0],loc,c[1],file)
    missing=set(deps)-set(mapping);req(not missing,f"missing grades: {sorted(missing)}")
    stats=collections.Counter(r["grade"] for r in mapping.values())
    req(dict(stats)=={"C":153,"Cx":22,"F":226,"P":19,"S":27,"H":88},f"recorded aggregate mismatch {stats}")
    data=[];mod=collections.defaultdict(collections.Counter)
    for i,(name,values) in enumerate(rr,1):
        g=group(name); m=mapping[name];mod[g][m["grade"]]+=1
        st="EXPLICIT_CLAUDE_GPT_GRADE_AGREEMENT" if g in JOINT else ("GPT_PROVISIONAL_CLAUDE_REVIEW_OPEN" if g in OPEN else "HISTORICAL_REVIEW_GRADE")
        data.append({"row":i,"declaration":name,"module_group":g,"standard_dependencies":sorted(values),"replay":"CROSS_REPLAY_MATCH","grade_review":st,**m})
    return {"status":"PASS_INVENTORY_GRADE_RECONCILIATION_ONLY","tested_commit":"d4baedbf3af398a741334d19f82f507fe1186948","sha256":sha(raw),"number_of_reports":len(data),"grade_totals":dict(stats),"by_module":{k:dict(v) for k,v in mod.items()},"formation_workstream":524,"property_namespace":11,"old_reverse_inventory":old,"grade_dependencies_verified":sum(r["dependency_in_grade_evidence_checked"] for r in data),"new_provisional_row_assignments":sum(r["attribution"].startswith("new_") for r in data),"rows":data,"scope":"Kernel replay 535, no claim of source theorem coverage. Historical grade labels retained; standalone declaration grades are not source lemma grades. Cor 7.2 direct link remains open; B081-B13 and proposed reverse references await Claude."}
def main():
    p=argparse.ArgumentParser();p.add_argument("--input",type=P,default=P(__file__).parent);p.add_argument("--out",type=P,required=True);a=p.parse_args()
    obj=compile_registry(a.input);a.out.write_text(json.dumps(obj,ensure_ascii=False,sort_keys=True,indent=2)+"\n")
    print(obj["status"],obj["number_of_reports"],obj["grade_totals"],"explicit code",obj["grade_dependencies_verified"],"new tentative grades",obj["new_provisional_row_assignments"])
if __name__=="__main__":main()
