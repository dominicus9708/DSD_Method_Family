#!/usr/bin/env python3
"""META01: reproduce bounded checker coverage gaps without changing any inputs.
Use a checkout of the pinned evidence commit (or identical five files).
No Lean process has been invoked; mutated logs are artificial negative controls.
"""
import argparse, hashlib, importlib.util, json, pathlib, subprocess, sys, tempfile
P = pathlib.Path
BASE = P("DSD_Audit/audits/formal_proof/lean_verification")
E = BASE / "evidence/registry_reconciliation_20261231"
FILES = {
    "audit": BASE / "Audit.lean",
    "check": BASE / "check_axioms.py",
    "log": BASE / "evidence/B103_d4baedbf_dependencies.txt",
    "bilingual": E / "check_bilingual.py",
    "reconcile": E / "reconcile_registry.py",
}
PINNED_SHA = {
    "audit": "4bb4c3f2973ab11d77704a1489a7731a1b82159d6938b9f7f0b6b6c938937027",
    "check": "fcef2dc3f69512d22fe28df43a7e535e74b86907ded6a2a91edc9a3b2d023b94",
    "log": "05519a980f890542d5e0074608724b67f2b93cc5f37793de172e1bf9c43b7360",
    "bilingual": "18a797947a08e3f7b3970f5a8f6e6b013fba4101457ba56809136639e0af1e7b",
    "reconcile": "b028358745c2aafdfde87e835f6d3292c86ee5936374f3c7349f740ee30b80ce",
}
def require(condition, msg):
    if not condition:
        raise RuntimeError(msg)
def sha(data):
    return hashlib.sha256(data).hexdigest()
def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module
def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--repo", type=P, required=True)
    p.add_argument("--out", type=P, required=True)
    args = p.parse_args()
    data = {k: (args.repo / path).read_bytes() for k, path in FILES.items()}
    hashes = {k: sha(v) for k, v in data.items()}
    require(hashes == PINNED_SHA, "input hash mismatch; use pinned evidence")
    tests = []
    def record(name, category, accepted, expected, detail=""):
        tests.append(dict(test=name, category=category, accepted=accepted,
                          expected_observed_acceptance=expected, detail=detail[:500]))
        require(accepted == expected, "observed behavior changed: " + name)
    with tempfile.TemporaryDirectory() as td:
        root = P(td)
        for k, filename in [("check", "check_axioms.py"), ("bilingual", "check_bilingual.py"), ("reconcile", "reconcile_registry.py")]:
            (root / filename).write_bytes(data[k])
        audit = data["audit"].decode()
        log = data["log"].decode()
        first = log.splitlines(keepends=True)[0]
        require(first.startswith("'DSDFormal.Formation.closureIV_unique'"), "unexpected first report")
        directive = "#print axioms DSDFormal.Formation.closureIV_unique\n"
        require(audit.count(directive) == 1, "unexpected registration")
        def gate(name, a, l, expected, category):
            (root / "Audit.lean").write_text(a)
            (root / "test.log").write_text(l)
            r = subprocess.run([sys.executable, str(root / "check_axioms.py"), "test.log"],
                               cwd=root, capture_output=True, text=True, check=False)
            record(name, category, r.returncode == 0, expected, (r.stdout + r.stderr).strip())
        gate("real_535_baseline", audit, log, True, "BASELINE")
        gate("missing_report_only", audit, log.replace(first, "", 1), False, "CONTROL_REJECTED")
        gate("duplicate_report", audit, log + first, False, "CONTROL_REJECTED")
        gate("nonstandard_axiom", audit, log.replace("[propext, Quot.sound]", "[sorryAx]", 1), False, "CONTROL_REJECTED")
        gate("registration_and_report_removed", audit.replace(directive, "", 1), log.replace(first, "", 1), True, "STANDALONE_GATE_GAP")
        gate("duplicate_registration_with_unchanged_log", audit + "\n" + directive, log, True, "ARTIFICIAL_LOG_INCONSISTENCY")
        gate("error_diagnostic_appended", audit, log + "Demo.lean:1:1: error: synthetic negative control\n", True, "STANDALONE_GATE_GAP")
        gate("warning_diagnostic_appended", audit, log + "warning: synthetic negative control\n", True, "STANDALONE_GATE_GAP")
        # The later inventory parser already rejects the log diagnostic.
        reconcile = load_module("reconcile_fixture", root / "reconcile_registry.py")
        record("later_inventory_parser_real_log", "BASELINE", len(reconcile.reports(data["log"])) == 535, True)
        try:
            reconcile.reports((log + "warning: synthetic negative control\n").encode())
        except ValueError as exc:
            record("later_inventory_parser_diagnostic", "CONTROL_REJECTED", False, False, str(exc))
        else:
            record("later_inventory_parser_diagnostic", "CONTROL_REJECTED", True, False)
        b = load_module("bilingual_fixture", root / "check_bilingual.py")
        # Synthetic inputs ONLY: the real frozen manuscript is not modified.
        prefix = r"\newcommand{\AuditValue}{0}" + "\n" + r"\begin{document}" + "\n"
        statement = r"""\begin{theorem}
If \(P\), then \(Q\). The constant is \(\AuditValue\).
\end{theorem}
"""
        other = (r"\begin{theorem}" + "\n" + r"\(X=X\)" + "\n" + r"\end{theorem}" + "\n") * 75
        fixture = prefix + statement + other + r"\end{document}"
        def compare(name, s, expected, category):
            try:
                result = b.compare(fixture, s)
                record(name, category, True, expected, "numbered checks=" + str(result["numbered_statement_math_checks"]))
            except ValueError as exc:
                record(name, category, False, expected, str(exc))
        compare("synthetic_baseline", fixture, True, "BASELINE")
        compare("synthetic_operator_change", fixture.replace(r"\(Q\)", r"\(R\)", 1), False, "CONTROL_REJECTED")
        compare("synthetic_prose_negation", fixture.replace("then ", "then not ", 1), True, "DECLARED_SEMANTIC_SCOPE_LIMIT")
        compare("synthetic_inline_antecedent_consequent_swap", fixture.replace(r"If \(P\), then \(Q\).", r"If \(Q\), then \(P\).", 1), True, "DECLARED_SEMANTIC_SCOPE_LIMIT")
        compare("synthetic_assumption_removed_in_prose", fixture.replace("If ", "Regardless of ", 1), True, "DECLARED_SEMANTIC_SCOPE_LIMIT")
        compare("synthetic_macro_semantics_changed", fixture.replace(r"\newcommand{\AuditValue}{0}", r"\newcommand{\AuditValue}{1}", 1), True, "DECLARED_SEMANTIC_SCOPE_LIMIT")
    report = {
        "status": "CHECKER_GAPS_REPRODUCED_NOT_PAPER_DEFECT",
        "tested_commit": "5a5a453318d202b60bd8453f787bd99f56a4dc92",
        "input_sha256": hashes, "tests": tests,
        "scope": "Actual 535 source registry and fixed report; artificial corrupted copies; synthetic 76-statement bilingual fixtures. Standalone gates only. No CI replay, no original source modification, no proof or manuscript defect inferred. Existing historical hash-pin, strict Lean exit and warningAsError gates remain separate.",
    }
    args.out.write_text(json.dumps(report, indent=2, ensure_ascii=False, sort_keys=True) + "\n", encoding="utf-8")
    print(report["status"], len(tests), "observed cases")
if __name__ == "__main__":
    main()
