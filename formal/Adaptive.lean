import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Single-batch bridge bounds from Sec. S7 of paper/blocks.pdf. The QR
construction, local overlap estimates and classification of the cases
are separate mathematical inputs. All record sums are finite.
-/
open Finset
noncomputable section
namespace AdaptiveBridge

/-- Squared overlaps of c with v and Sv. After clearing the two
positive norms their deviations from 1/2 have opposite signs. -/
theorem pair (a b m n z : ℝ) (ha : a ≤ 1) (hb : b ≤ 1) (hm : 0 < m) (hn : 0 < n)
    (pa : (2*a-1)*m = z) (pb : (2*b-1)*n = -z) :
    a+b ≤ 3/2 := by
  rcases le_total z 0 with h | h
  · have e : 2*a-1 ≤ 0 := le_of_mul_le_mul_right (by rw [pa, zero_mul]; exact h) hm
    linarith
  · have e : 2*b-1 ≤ 0 := le_of_mul_le_mul_right (by rw [pb, zero_mul]; linarith) hn
    linarith

/-- A non-identity permutation loses a whole entry below the diagonal.
For the identity the sum of the two pair estimates suffices. -/
theorem assignment (a b c d score : ℝ) (ab : a+b ≤ 3/2) (cd : c+d ≤ 3/2)
    (bound : score ≤ a+b+c+d ∨ score ≤ 4-1) : score ≤ 3 := by
  rcases bound with h | h <;> linarith

variable {I : Type} [Fintype I]

theorem mixture (w score : I → ℝ) (hw : ∀ i, 0 ≤ w i)
    (one : ∑ i, w i = 1) (bound : ∀ i, score i ≤ 3) :
    ∑ i, w i * score i ≤ 3 := by
  calc
    _ ≤ ∑ i, w i * 3 := sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (bound i) (hw i)
    _ = _ := by rw [← sum_mul, one, one_mul]

/-- Give column 0 the smaller squared norm. Both row differences
of the dephasing weights then lie in [0,1]. -/
theorem ordered (x y z a b : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : y ≤ z)
    (ha : a*(1+x*y) = 1) (hb : b*(1+x*z) = 1) :
    0 ≤ a-b ∧ a-b ≤ 1 := by
  have h : 1 ≤ 1+x*y := by linarith [mul_nonneg hx hy]
  have k : 1+x*y ≤ 1+x*z := by linarith [mul_le_mul_of_nonneg_left hz hx]
  have ep : 0 < 1+x*y := by linarith
  have fp : 0 < 1+x*z := by linarith
  have u : 0 ≤ b := le_of_mul_le_mul_right (by rw [hb, zero_mul]; norm_num) fp
  have v : a ≤ 1 := le_of_mul_le_mul_right (by rw [ha, one_mul]; exact h) ep
  have t : b ≤ a :=
    le_of_mul_le_mul_right (by linarith [mul_le_mul_of_nonneg_left k u]) ep
  constructor <;> linarith

/-- Two doubly substochastic 2 by 2 matrices have been completed to
doubly stochastic matrices, with diagonal values u and v. -/
theorem weights (a b c d u v : ℝ) (row0 : 0 ≤ a-b ∧ a-b ≤ 1)
    (row1 : 0 ≤ c-d ∧ c-d ≤ 1) (hu : 0 ≤ u ∧ u ≤ 1) (hv : 0 ≤ v ∧ v ≤ 1) :
    (a+d)*u+(b+c)*(1-u)+(2-a-d)*v+(2-b-c)*(1-v) ≤ 3 := by
  have t : -1 ≤ a+d-b-c ∧ a+d-b-c ≤ 1 := by constructor <;> linarith
  have k : -1 ≤ u-v ∧ u-v ≤ 1 := by constructor <;> linarith
  nlinarith [mul_nonneg (sub_nonneg.mpr t.2) (sub_nonneg.mpr k.1),
    mul_nonneg (sub_nonneg.mpr t.1) (sub_nonneg.mpr k.2)]

/-- Four possible estimates across all coarsenings. -/
theorem record (p b q : ℝ) (hb : 0 ≤ b)
    (overlap : q ≤ p)
    (cases : 2*q ≤ p ∨ 4*q ≤ b ∨ (4*q ≤ 3*p ∧ 4*q ≤ 3*b) ∨ 2*q ≤ b) :
    q ≤ p/2 + b/4 := by
  rcases cases with h | h | ⟨x,y⟩ | h <;> linarith

theorem aggregate (p b q : I → ℝ) (tested : ∑ i, b i ≤ 1)
    (each : ∀ i, q i ≤ p i/2 + b i/4) :
    ∑ i, q i ≤ (∑ i, p i)/2 + 1/4 := by
  calc
    _ ≤ ∑ i, (p i/2+b i/4) := sum_le_sum fun i _ => each i
    _ ≤ _ := by simp only [div_eq_mul_inv, sum_add_distrib, ← sum_mul]; linarith

theorem score (p q pass : ℝ) (hp : p ≤ 1) (hq : q ≤ p/2+1/4)
    (measure : 3*pass ≤ p+2*q) : q ≤ 3/4 ∧ pass ≤ 5/6 := by
  constructor <;> linarith

#print axioms pair
#print axioms assignment
#print axioms mixture
#print axioms ordered
#print axioms weights
#print axioms record
#print axioms aggregate
#print axioms score
end AdaptiveBridge
