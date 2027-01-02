import Plausible

/- Diagnostic only. The previous true implication exhausted its conditional
   generator. These total Bool formulas test all samples without discards.
   No proof tactic, sorry, or new theorem. -/

/-- error: Found a counter-example! -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (p a r : Bool), (p && a && r) = (p && a))
  (cfg := {quiet := true, randomSeed := some 1, numInst := 1024})

/-- error: Found a counter-example! -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (p a r : Bool), (p && a && r) = (p && a))
  (cfg := {quiet := true, randomSeed := some 123, numInst := 1024})

/-- error: Found a counter-example! -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (p a p1 a1 r : Bool), (!((p && a) || (p1 && a1)) ||
    ((p && a && r) == (p && r))) = true)
  (cfg := {quiet := true, randomSeed := some 1, numInst := 1024})

/-- error: Found a counter-example! -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (d a s : Bool), (!(!d || (a && s)) || !(a && s) || d) = true)
  (cfg := {quiet := true, randomSeed := some 123, numInst := 1024})

/-- info: Unable to find a counter-example -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (p a r : Bool), (!(p && a && r) || r) = true)
  (cfg := {randomSeed := some 1, numInst := 1024})

/-- info: Unable to find a counter-example -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (p a r : Bool), (!(p && a && r) || r) = true)
  (cfg := {randomSeed := some 123, numInst := 1024})

-- Exhaustive coverage of the tiny antecedent is distinct from randomized search.
/-- info: 1 -/
#guard_msgs in
#eval ([false,true].flatMap fun p => [false,true].flatMap fun a =>
  [false,true].map fun r => p && a && r).count true

#eval IO.println "META03B_PLAUSIBLE_DIAGNOSTIC_COMPLETE_NOT_PROOF"
