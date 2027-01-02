# VP12b run 4 result — isolated gates

Tested 798421c3d7ad4bc51e5db295ca38f690edac2efb.
Run 52843963191, job 163584420469. Generic 8, bounded 4, concrete 3:
strict compilation and dependency gate passed independently. The actual
15 dependency lines were normalized and independently checked.
The concrete table was regenerated and matched, then Lean proved
earlier333, separate333, witness333 by kernel reduction and the generic
diagram theorem; 333 exact set nodes and injectivity, subject to explicit
Empty and adjunction assumptions. No native_decide or new axioms.

Overall workflow failed because the Pairing/Union proof substituted away b
using a pattern rfl, then later referred to b. This is a Lean elaboration
failure, not a source-paper counterexample. The diagnostic and failed
dependency reports (including sorryAx) are archived, not accepted. A
minimal patch retains the equality heq and uses hs x. Recheck pending.

Claude bundle 10 independently validates the four bounded rules and the
22-clause intake. Its reconstruction is not the proof of evaluate = true.
No additions to shared 535. Formal Cor 7.2 still OPEN.
