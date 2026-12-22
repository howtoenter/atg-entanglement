import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Aggregating the tilted mass estimates. k counts back from the final
step. The hypothesis "cover" is the partition by first invalid prefix or
last visit to the central region. -/
open Finset
noncomputable section
namespace DeadlineSum

def width (k : ℕ) : ℝ := 1/200 * (24/25:ℝ)^k

theorem size (k : ℕ) : 0 < width k ∧ width k ≤ 1/8 := by
  unfold width
  have a : (24/25:ℝ)^k ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  constructor
  · positivity
  · linarith

theorem small (n : ℕ) : ∑ k ∈ range n, width k ≤ 1/8 := by
  have e : ∑ k ∈ range n, width k = 1/8 * (1-(24/25:ℝ)^n) := by
    induction n with
    | zero => simp
    | succ k ih =>
      rw [sum_range_succ, ih, pow_succ]
      unfold width
      ring
  rw [e]
  linarith [show 0 ≤ (24/25:ℝ)^n by positivity]

theorem geom (n : ℕ) : ∑ k ∈ range n, (9/10:ℝ)^k ≤ 10 := by
  have e : ∑ k ∈ range n, (9/10:ℝ)^k = 10 * (1-(9/10:ℝ)^n) := by
    induction n with
    | zero => simp
    | succ k ih =>
      rw [sum_range_succ, ih, pow_succ]
      ring
  rw [e]
  linarith [show 0 ≤ (9/10:ℝ)^n by positivity]

theorem fee (k : ℕ) : (3/4:ℝ)^k / (width k)^4 ≤ 200^4 * (9/10:ℝ)^k := by
  have a : (3/4:ℝ)^k ≤ ((24/25:ℝ)^4*(9/10))^k :=
    pow_le_pow_left₀ (by norm_num) (by norm_num) k
  apply (div_le_iff₀ (pow_pos (size k).1 4)).mpr
  apply a.trans
  unfold width
  rw [mul_pow, mul_pow, ← pow_mul, Nat.mul_comm 4 k, pow_mul]
  exact le_of_eq (by ring)

theorem mass (n : ℕ) (X : ℝ) (M : ℕ → ℝ) (hx : 0 ≤ X)
    (cover : 1 ≤ ∑ k ∈ range n, M k)
    (pieces : ∀ k < n, M k ≤ 2*width k + X * ((3/4:ℝ)^k/(width k)^4)) :
    3/4 ≤ 10 * 200^4 * X := by
  have total : 1 ≤ ∑ k ∈ range n,
      (2*width k + (X*200^4)*(9/10:ℝ)^k) := by
    apply cover.trans
    apply sum_le_sum
    intro k hk
    rw [mul_assoc X]
    exact (pieces k (mem_range.mp hk)).trans (by
      gcongr
      exact fee k)
  rw [sum_add_distrib, ← mul_sum, ← mul_sum] at total
  linarith only [total, small n, mul_le_mul_of_nonneg_left (geom n)
    (by positivity : 0 ≤ X * 200^4)]

theorem rate (n : ℕ) (B ε : ℝ) (hb : 0 < B) (he : 0 ≤ ε)
    (g : 3/4 ≤ B * Real.sqrt (((n:ℝ)+1)*2^n*ε)) :
    (9/16) / (B^2*((n:ℝ)+1)*2^n) ≤ ε := by
  apply (div_le_iff₀ (by positivity : 0 < B^2*((n:ℝ)+1)*2^n)).mpr
  have sqr := mul_self_le_mul_self (by norm_num : (0:ℝ) ≤ 3/4) g
  rw [mul_mul_mul_comm B _ B, Real.mul_self_sqrt (by positivity)] at sqr
  linarith only [sqr]

#print axioms size
#print axioms small
#print axioms geom
#print axioms fee
#print axioms mass
#print axioms rate
end DeadlineSum
