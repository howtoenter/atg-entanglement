import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Finset.Max
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
The four tests of the channel spectrum in paper/blocks.pdf. The channel
reduction, support arguments and Choi–Gram identification are inputs.
-/
open Finset
noncomputable section
namespace SourceLayer
variable {I T : Type} [Fintype I] [Fintype T]

/-- On the two-dimensional spin plane only the axes are filter images. -/
theorem plane (a b : ℂ) (vanish : -(2:ℂ)*a*b = 0) : a = 0 ∨ b = 0 := by
  rcases mul_eq_zero.mp vanish with h | h
  · exact Or.inl ((mul_eq_zero.mp h).resolve_left (by norm_num))
  · exact Or.inr h

/-- The two signs project onto the joint positive eigenspace. -/
theorem projector (a b : ℝ) (ha : a = 1 ∨ a = -1) (hb : b = 1 ∨ b = -1) :
    1 + a + b + a*b = if a = 1 ∧ b = 1 then 4 else 0 := by
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> norm_num

/-- m is the real part of the averaged diagonal in the syndrome basis.
One joint positive label has mass one, all others there vanish. -/
theorem trace (m a b : T → ℝ) (honest : T)
    (ha : ∀ t, a t = 1 ∨ a t = -1) (hb : ∀ t, b t = 1 ∨ b t = -1)
    (one : m honest = 1) (sa : a honest = 1) (sb : b honest = 1)
    (zero : ∀ t, t ≠ honest → a t = 1 → b t = 1 → m t = 0)
    (ta : 0 ≤ ∑ t, a t*m t) (tb : 0 ≤ ∑ t, b t*m t)
    (tab : 0 ≤ ∑ t, a t*b t*m t) :
    ∑ t, m t ≤ 4 := by
  classical
  have eq : (∑ t, m t)+(∑ t, a t*m t)+(∑ t, b t*m t)+(∑ t, a t*b t*m t) = 4 := by
    rw [← sum_add_distrib, ← sum_add_distrib, ← sum_add_distrib]
    rw [sum_eq_single honest]
    · norm_num [one, sa, sb]
    · intro t _ ne
      have z : (1 + a t + b t + a t*b t)*m t = 0 := by
        rw [projector (a t) (b t) (ha t) (hb t)]
        split
        · rename_i h
          rw [zero t ne h.1 h.2, mul_zero]
        · exact zero_mul _
      linarith
    · simp
  linarith

/-- Similarity by square roots of the positive branch probabilities
puts the weighted overlaps into this row form. -/
theorem spectral (A : I → I → ℂ) (v : I → ℂ) (μ : ℂ) (D : ℝ)
    (nv : ∃ i, v i ≠ 0)
    (row : ∀ i, ∑ j, ‖A i j‖ ≤ 4/D)
    (eig : ∀ i, ∑ j, A i j*v j = μ*v i) : ‖μ‖ ≤ 4/D := by
  obtain ⟨i, hi⟩ := nv
  obtain ⟨k, _, hk⟩ := exists_max_image univ (fun j => ‖v j‖) ⟨i, mem_univ _⟩
  have pos : 0 < ‖v k‖ := (norm_pos_iff.mpr hi).trans_le (hk i (mem_univ _))
  apply le_of_mul_le_mul_right _ pos
  rw [← norm_mul, ← eig]
  calc
    _ ≤ ∑ j, ‖A k j*v j‖ := norm_sum_le _ _
    _ ≤ ∑ j, ‖A k j‖*‖v k‖ := by
      refine sum_le_sum fun j hj => ?_
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_left (hk j hj) (norm_nonneg _)
    _ ≤ 4/D*‖v k‖ := by
      rw [← sum_mul]
      exact mul_le_mul_of_nonneg_right (row k) pos.le

/-- A unit-trace spectrum with such an upper bound needs D/4 entries. -/
theorem rankBound (e : I → ℝ) (D : ℝ) (hd : 0 < D) (total : ∑ j, e j = 1)
    (bound : ∀ j, e j ≤ 4/D) : D ≤ 4*(Fintype.card I : ℝ) := by
  have le : (∑ j, e j) ≤ ∑ _j : I, 4 / D := sum_le_sum fun j _ => bound j
  rw [total, sum_const, card_univ, nsmul_eq_mul, ← mul_div_assoc] at le
  have h := (le_div_iff₀ hd).mp le
  linarith

#print axioms plane
#print axioms projector
#print axioms trace
#print axioms spectral
#print axioms rankBound
end SourceLayer
