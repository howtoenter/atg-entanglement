import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Accuracy of the local diagonal entries in a stopped process.
The conditional comparison of the two experiments is external. The
increment bound and the sum of the orthogonal increments are proved
here for arbitrary finite path spaces. -/
open Finset
noncomputable section
namespace DiagonalControl

/-- A split changes one site. x is its vector of diagonal increments,
a the products of the two fixed diagonals, and l the likelihood increment. -/
theorem increment {ι : Type} [Fintype ι] (x a : ι → ℝ) (l : ℝ)
    (norm : ∑ j, x j = 0) (lo : ∀ j, 1/4 ≤ a j) :
    ∑ j, (x j)^2 ≤ 16 * ∑ j, (a j*x j-l)^2 := by
  have key (j : ι) :
      (x j)^2 ≤ 16*(a j*x j-l)^2 + 8*x j*l := by
    nlinarith only [mul_le_mul_of_nonneg_right (lo j) (sq_nonneg (x j)),
      sq_nonneg (x j-4*(a j*x j-l))]
  have aug : ∑ j, 8*x j*l = 0 := by
    rw [← sum_mul, ← mul_sum, norm, mul_zero, zero_mul]
  have h := sum_le_sum (s := univ) (fun j _ => key j)
  rwa [sum_add_distrib, aug, add_zero, ← mul_sum] at h

/-- At a live prefix the bad column mass is bounded relative to that
column, and the good part agrees with the likelihood up to a small error. -/
theorem agree (q z bad δ : ℝ) (hz : 0 ≤ z)
    (hd : 0 ≤ δ) (hs : δ ≤ 1/2)
    (hb : 0 ≤ bad) (h : bad ≤ δ*q)
    (good : |(q-bad)-z| ≤ δ*z) :
    |q-z| ≤ 4*δ*z := by
  obtain ⟨u,v⟩ := abs_le.mp good
  have a : q ≤ 3*z := by
    by_cases hq : 0 ≤ q
    · nlinarith only [h, v, mul_le_mul_of_nonneg_right hs hq,
        mul_le_mul_of_nonneg_right hs hz]
    · linarith
  apply abs_le.mpr
  constructor
  · nlinarith [mul_nonneg hd hz]
  · nlinarith only [h, v, mul_le_mul_of_nonneg_left a hd]

variable {Ω I : Type} [Fintype Ω] [Fintype I]

def energy (p : Ω → ℝ) (x : Ω → I → ℝ) : ℝ :=
  ∑ w, p w * ∑ i, (x w i)^2

def jump (x : ℕ → Ω → I → ℝ) (t : ℕ) (w : Ω) (i : I) : ℝ :=
  x (t+1) w i - x t w i

def orth (p : Ω → ℝ) (x : ℕ → Ω → I → ℝ) (n : ℕ) : Prop :=
  ∀ t < n, ∑ w, p w * ∑ i, (x t w i * jump x t w i) = 0

theorem variance (p : Ω → ℝ) (x : ℕ → Ω → I → ℝ) (n : ℕ)
    (hx : orth p x n) :
    energy p (x n) = energy p (x 0) + ∑ t ∈ range n, energy p (jump x t) := by
  induction n with
  | zero => simp
  | succ n ih =>
    have k : energy p (x (n+1)) =
        energy p (x n) + energy p (jump x n) +
        2 * ∑ w, p w * ∑ i, x n w i * jump x n w i := by
      unfold energy
      rw [mul_sum, ← sum_add_distrib, ← sum_add_distrib]
      apply sum_congr rfl
      intro w _
      rw [mul_left_comm (2:ℝ), ← mul_add, ← mul_add]
      congr 1
      rw [mul_sum, ← sum_add_distrib, ← sum_add_distrib]
      apply sum_congr rfl
      intro i _
      unfold jump
      ring
    rw [k, hx n (Nat.lt_succ_self n), mul_zero, add_zero,
        ih (fun t ht => hx t (Nat.lt_succ_of_lt ht)), sum_range_succ, add_assoc]

variable {J : Type} [Fintype J]

theorem stopped (p : Ω → ℝ) (x : ℕ → Ω → I → ℝ) (y : ℕ → Ω → J → ℝ)
    (n : ℕ) (hp : ∀ w, 0 ≤ p w) (hx : orth p x n) (hy : orth p y n)
    (x0 : energy p (x 0) = 0) (y0 : energy p (y 0) = 0)
    (step : ∀ t < n, ∀ w, ∑ i, (jump x t w i)^2 ≤
                            16 * ∑ j, (jump y t w j)^2) :
    energy p (x n) ≤ 16 * energy p (y n) := by
  rw [variance p x n hx, variance p y n hy, x0, y0, zero_add, zero_add, mul_sum]
  apply sum_le_sum
  intro t ht
  unfold energy
  rw [mul_sum]
  apply sum_le_sum
  intro w _
  rw [mul_left_comm]
  exact mul_le_mul_of_nonneg_left (step t (mem_range.mp ht) w) (hp w)

/-- x is stopped diagonal energy, z the stopped energy of the column
discrepancies, h the probability of a live exit. e includes the cost
of the non-live exit. The comparison error is chosen once and for all. -/
theorem absorb (x z h e : ℝ) (s : x ≤ 16*z) (q : h ≤ 4*x)
    (c : z ≤ e + h/128) : x ≤ 32*e ∧ h ≤ 128*e := by
  constructor <;> linarith

#print axioms increment
#print axioms agree
#print axioms variance
#print axioms stopped
#print axioms absorb
end DiagonalControl
