-- Candidate diagnostic only. Generated inventory is independently pinned in META02.
-- No theorem is admitted or declared by this file.
__IMPORTS__
import Lean

open Lean Elab Command
namespace DSDMetaSnapshot

def node (tag : String) (xs : Array Json := #[]) : Json :=
  .arr (#[Json.str tag] ++ xs)

def nameJ : Name → Json
  | .anonymous => node "anon"
  | .str p s => node "str" #[nameJ p, .str s]
  | .num p n => node "num" #[nameJ p, toJson n]

def lvlJ : Level → Except String Json
  | .zero => pure (node "zero")
  | .succ u => do return node "succ" #[← lvlJ u]
  | .max u v => do return node "max" #[← lvlJ u, ← lvlJ v]
  | .imax u v => do return node "imax" #[← lvlJ u, ← lvlJ v]
  | .param n => pure (node "param" #[nameJ n])
  | .mvar _ => throw "unresolved universe metavariable"

def binderJ : BinderInfo → Json
  | .default => .str "default"
  | .implicit => .str "implicit"
  | .strictImplicit => .str "strictImplicit"
  | .instImplicit => .str "instImplicit"

-- Keep binder names and annotations for exact-syntax change detection, not alpha-equivalence.
-- Metadata and cached nonDep flag are ignored as non-kernel-semantic annotations.
def exprJ : Expr → Except String Json
  | .bvar i => pure (node "bvar" #[toJson i])
  | .fvar _ => throw "free variable in stored declaration"
  | .mvar _ => throw "expression metavariable in stored declaration"
  | .sort u => do return node "sort" #[← lvlJ u]
  | .const n us => do return node "const" #[nameJ n, .arr (← us.mapM lvlJ).toArray]
  | .app f a => do return node "app" #[← exprJ f, ← exprJ a]
  | .lam n t b bi => do return node "lam" #[nameJ n, ← exprJ t, ← exprJ b, binderJ bi]
  | .forallE n t b bi => do return node "forall" #[nameJ n, ← exprJ t, ← exprJ b, binderJ bi]
  | .letE n t v b _ => do return node "let" #[nameJ n, ← exprJ t, ← exprJ v, ← exprJ b]
  | .lit (.natVal n) => pure (node "nat" #[toJson n])
  | .lit (.strVal s) => pure (node "literalString" #[.str s])
  | .mdata _ e => exprJ e
  | .proj n i e => do return node "proj" #[nameJ n, toJson i, ← exprJ e]

def emit (n : Name) (includeBody : Bool) : CommandElabM Unit := do
  let env ← getEnv
  let some c := env.find? n | throwError "Missing snapshot declaration {n}"
  if c.isUnsafe || c.isPartial then throwError "Unsafe/partial snapshot declaration {n}"
  let .ok ty := exprJ c.type | throwError "Unserializable type {n}"
  let body ← if includeBody then do
    let some value := c.value? | throwError "Missing body {n}"
    if !c.isDefinition then throwError "Not a definition {n}"
    let .ok b := exprJ value | throwError "Unserializable body {n}"
    pure b
  else do
    if !c.isTheorem then throwError "Not a theorem {n}"
    pure Json.null
  let row := Json.mkObj [("name", .str n.toString), ("kind", .str (if includeBody then "definition" else "theorem")),
    ("levels", .arr (c.levelParams.map nameJ).toArray), ("type", ty), ("body", body)]
  liftIO <| IO.println ("DSD_TYPE_ROW " ++ row.compress)

__EMITS__
end DSDMetaSnapshot
