#!/usr/bin/env python3
"""Exercise the frozen gate on genuine historical inputs and disposable mutations."""
import argparse, hashlib, json, pathlib, re, shutil, subprocess, sys, tempfile
P = pathlib.Path
HERE = P(__file__).resolve().parent
BASE = P("DSD_Audit/audits/formal_proof/lean_verification")
def req(c, msg):
    if not c: raise RuntimeError(msg)
def replace_once(data, old, new):
    req(old in data, repr(old))
    return data.replace(old,new,1)
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--repo", type=P, required=True);p.add_argument("--log",type=P,required=True)
    p.add_argument("--out",type=P,required=True)
    a=p.parse_args()
    manifest=(HERE/"FROZEN_535.json").read_bytes()
    info=json.loads(manifest); root=a.repo/BASE
    log=a.log.read_bytes(); audit=(root/"Audit.lean").read_bytes()
    first=log.splitlines(keepends=True)[0]; second=log.splitlines(keepends=True)[1]
    directive=b"#print axioms DSDFormal.Formation.closureIV_unique\n"
    d2=b"#print axioms DSDFormal.Formation.closureVI_unique\n"
    req(audit.count(directive)==1,"first directive")
    source="DSDFormal/Formation.lean"
    original=(root/source).read_bytes()
    weak=replace_once(original,b" : A = B :=\n  funext fun p => propext ((hA p).trans (hB p).symm)",b" : True := True.intro")
    log_reordered=second+first+log[len(first)+len(second):]
    swapped=replace_once(audit,directive+d2,d2+directive)
    cases=[
      ("historical_baseline",{},log,manifest,None),
      ("missing_report",{},log[len(first):],manifest,"REPORT_INVENTORY_OR_DEPENDENCY"),
      ("co_remove_registration_and_report",{"Audit.lean":audit.replace(directive,b"",1)},log[len(first):],manifest,"AUDIT_INVENTORY"),
      ("duplicate_registration",{"Audit.lean":audit+directive},log,manifest,"AUDIT_DUPLICATE"),
      ("duplicate_report",{},log+first,manifest,"LOG_DUPLICATE"),
      ("error_diagnostic",{},log+b"Demo.lean:1:1: error: synthetic\n",manifest,"LOG_SYNTAX"),
      ("warning_diagnostic",{},log+b"warning: synthetic\n",manifest,"LOG_SYNTAX"),
      ("prefix_injected",{},b"informational: "+log,manifest,"LOG_SYNTAX"),
      ("suffix_injected",{},replace_once(log,first,first.rstrip(b"\n")+b" garbage\n"),manifest,"LOG_SYNTAX"),
      ("empty_report",{},b"",manifest,"LINE_FORMAT"),
      ("empty_registration",{"Audit.lean":b"import DSDFormal\n"},log,manifest,"AUDIT_INVENTORY"),
      ("reorder_report",{},log_reordered,manifest,"REPORT_INVENTORY_OR_DEPENDENCY"),
      ("reorder_both",{"Audit.lean":swapped},log_reordered,manifest,"AUDIT_INVENTORY"),
      ("wrong_allowed_dependencies",{},replace_once(log,b"[propext, Quot.sound]",b"[propext]"),manifest,"REPORT_INVENTORY_OR_DEPENDENCY"),
      ("nonstandard_dependency",{},replace_once(log,b"[propext, Quot.sound]",b"[sorryAx]"),manifest,"LOG_DEPENDENCY"),
      ("duplicate_dependency",{},replace_once(log,b"[propext, Quot.sound]",b"[propext, propext]"),manifest,"LOG_DEPENDENCY"),
      ("empty_dependency_list",{},replace_once(log,b"[propext, Quot.sound]",b"[]"),manifest,"LOG_SYNTAX"),
      ("blank_extra_line",{},log+b"\n",manifest,"LOG_SYNTAX"),
      ("invalid_utf8",{},log+b"\xff\n",manifest,"ENCODING"),
      ("CRLF_log",{},log.replace(b"\n",b"\r\n"),manifest,"LINE_FORMAT"),
      ("directive_commented_out",{"Audit.lean":replace_once(audit,directive,b"-- "+directive)},log,manifest,"AUDIT_INVENTORY"),
      ("unanticipated_audit_command",{"Audit.lean":audit+b"#eval 1\n"},log,manifest,"AUDIT_SYNTAX"),
      ("same_name_weaker_theorem_source", {source:weak},log,manifest,"SOURCE_PIN"),
      ("changed_source_bytes", {source:original+b"\n-- mutation of pinned file\n"},log,manifest,"SOURCE_PIN"),
      ("removed_source", {source:None},log,manifest,"SOURCE_INVENTORY"),
      ("extra_lean_source", {"DSDFormal/META02Injected.lean":b"theorem test : True := True.intro\n"},log,manifest,"SOURCE_INVENTORY"),
      ("changed_toolchain",{"lean-toolchain":b"leanprover/lean4:v0.0.0\n"},log,manifest,"SOURCE_PIN"),
      ("manifest_mutated",{},log,manifest.replace(b'"expected_count": 535',b'"expected_count": 534',1),"MANIFEST_PIN"),
    ]
    results=[]
    with tempfile.TemporaryDirectory() as tmp:
        root2=P(tmp)
        for i,(name,mods,lr,mr,expected) in enumerate(cases):
            repo=root2/str(i); base=repo/BASE
            for rel in info["source_sha256"]:
                f=base/rel;f.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(root/rel,f)
            for rel,value in mods.items():
                f=base/rel
                if value is None:f.unlink()
                else:f.parent.mkdir(parents=True,exist_ok=True);f.write_bytes(value)
            l=repo/"test.log";l.write_bytes(lr)
            m=repo/"manifest.json";m.write_bytes(mr)
            o=repo/"result.json"
            proc=subprocess.run([sys.executable,"-I",str(HERE/"verify_frozen.py"),"--repo",str(repo),"--log",str(l),"--manifest",str(m),"--out",str(o)],capture_output=True,text=True)
            accepted=proc.returncode==0
            need_code="PASS_FROZEN_535_GATE" if expected is None else "REJECT: "+expected+":"
            output=(proc.stdout+proc.stderr).strip()
            req((accepted==(expected is None)) and output.startswith(need_code) and o.exists()==accepted,f"{name}: {output}")
            results.append({"name":name,"accepted":accepted,"expected":expected or "PASS","observed":output})
    out={"status":"PASS_ALL_NEGATIVE_CONTROLS_REJECTED", "cases":len(results),"valid_baselines":1,
         "negative_controls":len(results)-1,"rejected":sum(not r["accepted"] for r in results),
         "results":results,
         "scope":"Synthetic mutations of copies, not independently executed amended Lean proofs; historical 535/toolchain/source identity, not paper semantics."}
    a.out.write_text(json.dumps(out,indent=2,sort_keys=True)+"\n")
    print(out["status"],out["negative_controls"],"of",out["negative_controls"])
if __name__=="__main__":main()
