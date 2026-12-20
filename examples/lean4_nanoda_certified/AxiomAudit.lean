import HesseGroupLawKernelCore
import TeorthC103aHeilbronnWR

/-!
# Axiom audit for the two kernel-certified examples

Run from this directory after `lake build`:

    lake env lean AxiomAudit.lean

Every reported dependency list must be a subset of
`[propext, Classical.choice, Quot.sound]`; `sorryAx`, `Lean.ofReduceBool` and
`Lean.trustCompiler` must never appear (enforced by `tools/check_axioms.py`).
-/

-- Fermat/Hesse cubic group-law core (12 theorems)
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_on_curve
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA2_on_curve
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_A2_prop_01
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_A2_prop_02
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_A2_prop_12
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_left_id
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_right_id
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_left_inv
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_right_inv
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_A2_not_both_zero
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_assoc_02
#print axioms MathResearch.Wave18Tier1Closer.HesseKernelCore.hesseA1_assoc_12

-- Heilbronn-triangle (teorth 103a) algebraic certificate (master theorem + facts F1-F5)
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F1_row1_deg_le_99
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F1_row2_deg_window
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F1_row3_deg_le_85
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F2_row1_unit_pivot
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F3_control_exclusion
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F4_unique_decoding
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F5_const_1728_coprime
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.fact_F5_master_determinant_identity
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.world_record_scale_arithmetic
#print axioms MathResearch.Wave18Tier1Closer.TeorthC103aWR.C_103a_world_record_certified
