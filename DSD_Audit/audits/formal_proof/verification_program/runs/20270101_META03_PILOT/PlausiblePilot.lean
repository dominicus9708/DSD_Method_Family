import Plausible

/- Isolated diagnostic, NOT a theorem. No `plausible` proof tactic, no sorry.
Pinned inherited Mathlib dependency: plausible 77e08eddc486491d7b9e470926b3dbe50319451a.
Only Boolean projections of selected FAS/PAS conditions are tested. -/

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
  (∀ (p a p1 a1 r : Bool), ((p && a) || (p1 && a1)) = true →
    (p && a && r) = (p && r))
  (cfg := {quiet := true, randomSeed := some 1, numInst := 1024})

/-- error: Found a counter-example! -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (d a s : Bool), (d = false ∨ (a && s) = true) →
    (a && s) = true → d = true)
  (cfg := {quiet := true, randomSeed := some 123, numInst := 1024})

/-- info: Unable to find a counter-example -/
#guard_msgs in
#eval Plausible.Testable.check
  (∀ (p a r : Bool), (p && a && r) = true → r = true)
  (cfg := {randomSeed := some 1, numInst := 1024})

#eval IO.println "META03_PLAUSIBLE_DIAGNOSTIC_COMPLETE_NOT_PROOF"
