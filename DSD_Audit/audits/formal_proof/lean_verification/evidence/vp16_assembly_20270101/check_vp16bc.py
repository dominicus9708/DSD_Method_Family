#!/usr/bin/env python3
import re
import sys
from pathlib import Path

ROOTS = {"record": ["DSDFormal.VP16Record." + n for n in (
    "every_label label_injective exact_rows record_lookup record_label_value graph_single_iff exact_W_add "
    "exact_W_neg exact_active exact_assign_domains exact_assign_graphs exact_assign_graphs_inner_0 exact_assign_maps exact_assign_maps_inner_0 "
    "exact_base exact_cfg_anchors exact_cfg_anchors_inner_0 exact_expr_anchors exact_expr_anchors_inner_0 exact_inv exact_local_domains "
    "exact_local_graphs exact_local_graphs_inner_0 exact_matdata exact_term exact_value_spaces exact_value_zero members_W "
    "members_W_add members_W_neg members_active members_active_star members_active_union members_assign_domains members_assign_graphs "
    "members_assign_maps members_base members_boundary members_cfg_adm members_cfg_anchors members_cfg_class members_channel_pred "
    "members_channels members_coherent members_config members_desc members_expr members_expr_adm members_expr_anchors "
    "members_expr_des members_inv members_kinds members_local_domains members_local_graphs members_matdata members_material "
    "members_material_ann members_material_rel members_negligible_kinds members_one members_psi members_realization members_restriction "
    "members_role members_roles members_sizes members_support members_term members_thresholds members_universe "
    "members_value_spaces members_value_zero members_zero members_value_space tuple_channel_pred tuple_channels tuple_realization "
    "tuple_restriction tuple_role tuple_universe local_key_pair "
).split()]}
ROOTS["core"] = ["DSDFormal.VP16Core." + n for n in (
    "in_mapped_exact nested_exact norm_mat norm_active norm_domain norm_val norm_local_domain_key "
    "norm_expr_anchor norm_cfg_anchor norm_assign_map norm_assign_graph norm_local_graph_key "
    "norm_local_domain norm_local_graph norm_restriction norm_realization norm_role norm_universe "
    "norm_channel_pred norm_channels norm_psi axiom_I axiom_II axiom_III closure_IV axiom_V "
    "closure_VI empty_interfaces joint_core_and_closures").split()]
ROOTS["assembly"] = ["DSDFormal.VP16Assembly." + n for n in (
    "pinned_powerset_iff closure_VII joint_record_and_all_stages").split()]
ROOTS["typing"] = ["DSDFormal.VP16Typing.singleton_total", "DSDFormal.VP16Typing.pinned_typed_interfaces"]
ROOTS["typed_joint"] = ["DSDFormal.VP16TypedJoint.pinned_algebra_bridge", "DSDFormal.VP16TypedJoint.joint_typed_stage_record"]
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
PATTERN = re.compile(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")

def check(mode, log):
    seen = []
    for line in log.splitlines():
        m = PATTERN.fullmatch(line)
        if not m:
            raise ValueError("unexpected strict log: " + line)
        name, deps = m.groups()
        ds = deps.split(", ") if deps is not None else []
        if ds and (set(ds) - ALLOWED or len(ds) != len(set(ds))):
            raise ValueError("dependency failure: " + line)
        if deps == "":
            raise ValueError("malformed empty dependency list")
        seen.append(name)
    if seen != ROOTS[mode]:
        raise ValueError("root identity/order mismatch")
    return len(seen)

def selftest():
    count = 0
    for mode, roots in ROOTS.items():
        lines = [f"'{n}' depends on axioms: [propext, Quot.sound]" for n in roots]
        assert check(mode, "\n".join(lines)) == len(roots)
        cases = [
            lines[:-1], lines + lines[:1], [lines[1], lines[0], *lines[2:]],
            [lines[0].replace("propext", "sorryAx"), *lines[1:]],
            [lines[0].replace("propext", "foreignAxiom"), *lines[1:]],
            ["warning: simulated", *lines],
            [lines[0].replace(roots[0], "wrong.root"), *lines[1:]],
            [lines[0].replace("propext, Quot.sound", ""), *lines[1:]],
            [lines[0].replace("propext, Quot.sound", "propext, propext"), *lines[1:]],
        ]
        for case in cases:
            try:
                check(mode, "\n".join(case))
            except ValueError:
                count += 1
            else:
                raise AssertionError("negative control was accepted")
    print("VP16 checker:", count, "negative controls rejected")

if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest()
    else:
        mode, log = sys.argv[1:]
        print(mode, check(mode, Path(log).read_text()), "exact ordered roots; only standard Lean axioms")
