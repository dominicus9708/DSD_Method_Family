# VP12b finite membership diagram — draft scope

The next independent kernel gate discharges the finite-diagram and atomic
membership/equality part of VP11's external soundness argument. It does not
prove the entire 22-clause witness sentence or full Cor 7.2.

* Exact: each object's membership over the entire ambient type is exactly
  equality to a named earlier child.
* InjectiveBelow: distinct indices denote distinct objects; no ambient
  extensionality or foundation axiom is assumed.
* Earlier and Separate: all child indices precede the node, and each pair of
  rows differs by at least one child. An inductive extension constructs a
  fresh name using empty and adjunction. A shared child's exact membership
  yields opposite membership facts for different nodes.
* Boolean premise checks have explicit soundness theorems. The concrete
  333-node table is generated from the pinned VP10 WITNESS.json; only kernel
  reduction (decide) is used for concrete obligations, not native_decide.
* Strict CI tests generic and concrete separately; this file is a plan, not
  evidence of a pass. Gate rejects any nonstandard dependencies and unexpected
  or missing declarations. The 535 registered audit declarations are unchanged.

Next: bounded formula interpretation and signed rule soundness; 22 concrete
clauses + singleton family; finite sum and exact source encoding bridge.
No V2/main/public-paper edit. Claude cross-review only after a successful gate.
