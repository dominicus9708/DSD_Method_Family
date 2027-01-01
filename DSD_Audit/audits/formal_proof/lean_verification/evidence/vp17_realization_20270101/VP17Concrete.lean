import VP17Realization
import VP17Ambient

namespace DSDFormal.VP17Concrete
open DSDFormal.VP17Realization DSDFormal.VP17Ambient

/-- No extra ambient premises in this particular Lean set model.
    This is not a first-order syntactic ZFC derivation. -/
theorem zfset_realization : Realization zmem :=
  same_witness_semantic_realization zmem zempty zpair zunion zext zinfinity zseparation

end DSDFormal.VP17Concrete
#print axioms DSDFormal.VP17Concrete.zfset_realization
