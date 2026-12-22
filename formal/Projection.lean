import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Character argument for forcing arbitrary consistent signs in S18,
and the crossed estimates in S21. The Pauli representation, identification
of its kernel and the matrix reductions are external. -/
noncomputable section
open Finset
namespace Projection

section Signs
variable {R G : Type} [AddCommGroup R] [AddCommGroup G] [Fintype R] [Fintype G]

theorem cancel (v : R → ℤ) (hv : ∀ x y, v (x+y) = v x * v y)
    (a : R) (ha : v a ≠ 1) : ∑ r : R, v r = 0 := by
  have h : v a * (∑ r : R, v r) = ∑ r : R, v r := by
    rw [mul_sum]
    simp_rw [← hv]
    exact Equiv.sum_comp (Equiv.addLeft a) v
  have z : (v a-1)*(∑ r : R, v r) = 0 := by rw [sub_mul, h, one_mul, sub_self]
  exact (mul_eq_zero.mp z).resolve_left (sub_ne_zero.mpr ha)

/-- f g r is the commutation sign of correction g with label r.
A requested relative sign χ can be realized simultaneously on all labels
if it is +1 on every label invisible to the corrections. -/
theorem force (f : G → R → ℤ) (χ : R → ℤ)
    (h0 : ∀ g, f g 0 = 1)
    (hg : ∀ a b r, f (a+b) r = f a r * f b r)
    (hr : ∀ g x y, f g (x+y) = f g x * f g y)
    (hc : ∀ x y, χ (x+y) = χ x * χ y)
    (hs : ∀ r, χ r * χ r = 1)
    (hker : ∀ r, (∀ g, f g r = 1) → χ r = 1) :
    ∃ g, ∀ r, f g r = χ r := by
  classical
  have pos : 0 < ∑ r : R, ∑ g : G, f g r * χ r := by
    apply sum_pos'
    · intro r _
      rw [← sum_mul]
      by_cases h : ∀ g, f g r = 1
      · simp [h, hker r h]
      · push Not at h
        obtain ⟨g, h⟩ := h
        rw [cancel (fun a => f a r) (fun a b => hg a b r) g h, zero_mul]
    · refine ⟨0, mem_univ _, ?_⟩
      simp [h0, hker 0 h0, Fintype.card_pos]
  by_contra! h
  have z (g : G) : ∑ r : R, f g r * χ r = 0 := by
    obtain ⟨a, ha⟩ := h g
    apply cancel _ _ a
    · intro e
      apply ha
      calc
        f g a = f g a * (χ a * χ a) := by rw [hs, mul_one]
        _ = χ a := by rw [← mul_assoc, e, one_mul]
    · intro x y
      rw [hr, hc]
      ring
  rw [sum_comm] at pos
  simp [z] at pos

end Signs

/-- Scalar comparisons for a singleton at A or B. -/
theorem low {x : ℝ} (hx : 0 ≤ x) :
    9*x/(12.73*x+2.306)+1/(2.306*x+3.414) ≤ 0.7767 := by
  have a : 0 < 12.73*x+2.306 := by positivity
  have b : 0 < 2.306*x+3.414 := by positivity
  field_simp
  nlinarith only [sq_nonneg (x-49/36), hx, sq_nonneg x]

theorem high {y : ℝ} (hy : 0 ≤ y) :
    3*(Real.sqrt 2-1)^2 * (y/(2.306*y+3.414)+1/(12.73*y+2.306)) ≤ 0.2233 := by
  have ht := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have t : 1.41421 < Real.sqrt 2 := by nlinarith [Real.sqrt_nonneg 2]
  have h : 3*(Real.sqrt 2-1)^2 ≤ 0.51474 := by nlinarith
  apply le_trans (mul_le_mul_of_nonneg_right h (by positivity))
  have a : 0 < 2.306*y+3.414 := by positivity
  have b : 0 < 12.73*y+2.306 := by positivity
  field_simp
  nlinarith only [hy, sq_nonneg y]

#print axioms force
#print axioms low
#print axioms high
end Projection
