import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Scalar implications of the bounded-group converse in paper/blocks.pdf.
The physical factorization, compactness argument and log rank bounds
are hypotheses. All sums are finite.
-/
open Finset
noncomputable section
namespace Processing
variable {I : Type} [Fintype I]

/-- On a finite positive-excess list, compactness supplies a gap in
one of two costs. The large-order case has a direct rank bound. -/
theorem controls {e u v A B δ η : ℝ}
    (ha : 0 ≤ A) (hu : 0 ≤ u) (hv : 0 ≤ v) (he : 0 ≤ η)
    (major : B ≤ A * δ)
    (cases : e ≤ A*u ∨ (e ≤ B ∧ (δ ≤ u ∨ B ≤ η*v))) :
    e ≤ A*u + η*v := by
  rcases cases with c | ⟨c, h | h⟩
  · exact c.trans (le_add_of_nonneg_right (mul_nonneg he hv))
  · exact ((c.trans major).trans (mul_le_mul_of_nonneg_left h ha)).trans
      (le_add_of_nonneg_right (mul_nonneg he hv))
  · exact (c.trans h).trans (le_add_of_nonneg_left (mul_nonneg ha hu))

/-- The local log inequalities can use different partitions per record. -/
theorem combine (e u v : I → ℝ) (A η w r U V : ℝ)
    (ha : 0 ≤ A) (hw : w ≤ A) (hr : 0 ≤ r) (he : 0 ≤ η)
    (localBound : ∀ i, e i ≤ A * u i + η * v i)
    (crossing : r + ∑ i, u i ≤ U) (budget : ∑ i, v i ≤ V) :
    w*r + ∑ i, e i ≤ A*U + η*V := by
  have t : (∑ i, e i) ≤ A*(∑ i, u i) + η*(∑ i, v i) := by
    rw [mul_sum, mul_sum, ← sum_add_distrib]
    exact sum_le_sum fun i _ => localBound i
  linarith [mul_le_mul_of_nonneg_left crossing ha, mul_le_mul_of_nonneg_left budget he,
    mul_le_mul_of_nonneg_right hw hr]

/-- Take η so that twice its cost on the exceptional records is ε. -/
theorem split (n ε A η U V D : ℝ)
    (ge : ε*n ≤ A*U + η*V) (he : 0 < η)
    (choice : 2*η*(D+1) = ε) :
    ε*n ≤ 2*A*U ∨ (D+1)*n ≤ V := by
  by_cases h : (D+1)*n ≤ V
  · exact Or.inr h
  left
  have g := mul_lt_mul_of_pos_left (lt_of_not_ge h) he
  linarith [congrArg (fun t : ℝ => t*n) choice]

/-- Apply to success weights and the maximally mixed input test. -/
theorem sumRecords (q p t : I → ℝ) (a b : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hp : ∀ i, 0 ≤ p i) (ht : ∀ i, 0 ≤ t i)
    (sp : ∑ i, p i ≤ 1) (st : ∑ i, t i ≤ 1)
    (pointwise : ∀ i, q i ≤ a*p i ∨ q i ≤ b*t i) :
    ∑ i, q i ≤ a+b := by
  calc
    _ ≤ ∑ i, (a*p i+b*t i) := by
      refine sum_le_sum fun i _ => ?_
      rcases pointwise i with h | h
      · exact h.trans (le_add_of_nonneg_right (mul_nonneg hb (ht i)))
      · exact h.trans (le_add_of_nonneg_left (mul_nonneg ha (hp i)))
    _ ≤ _ := by
      rw [sum_add_distrib, ← mul_sum, ← mul_sum]
      linarith [mul_le_mul_of_nonneg_left sp ha, mul_le_mul_of_nonneg_left st hb]

/-- A price comparison on a finite generating list extends to the cone. -/
theorem extend (input output coeff : I → ℝ) (ratio : ℝ)
    (hc : ∀ i, 0 ≤ coeff i)
    (test : ∀ i, ratio * output i ≤ input i) :
    ratio * (∑ i, coeff i * output i) ≤ ∑ i, coeff i * input i := by
  rw [mul_sum]
  refine sum_le_sum fun i _ => ?_
  rw [mul_left_comm]
  exact mul_le_mul_of_nonneg_left (test i) (hc i)

/-- Size inequalities from the restricted Fourier submatrix estimate.
After normalizing by the repeated labels, q ≥ 2 gives these hypotheses. -/
theorem supportLines (a b scale : ℝ) (ha : 1 ≤ a) (hb : 1 ≤ b)
    (hs : 1 ≤ scale) (ra : scale*a*b ≤ a) (rb : scale*a*b ≤ b) :
    a = 1 ∧ b = 1 ∧ scale = 1 := by
  have pa : 0 < a := by linarith
  have pb : 0 < b := by linarith
  have x : scale*a ≤ 1 := le_of_mul_le_mul_right (by simpa using rb) pb
  have y : scale*b ≤ 1 := le_of_mul_le_mul_right (by simpa [mul_right_comm] using ra) pa
  have z : scale = 1 := by nlinarith
  rw [z, one_mul] at x y
  exact ⟨le_antisymm x ha, le_antisymm y hb, z⟩

#print axioms controls
#print axioms combine
#print axioms split
#print axioms sumRecords
#print axioms extend
#print axioms supportLines
end Processing
