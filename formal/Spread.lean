import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Phase mixtures and the error budget of the finite protocol.
Each row lists the expected counts of symbols 0, 1, 3 in a uniformly
permuted three-letter word. Division by three gives local probabilities. -/
open Finset
noncomputable section
namespace Spread

theorem mixture (t : ℝ) :
    let a := 1 - t/5
    let b := t/5
    -- 001 and 033, then 011 and 133
    (2*a+b = 2-t/5 ∧ a = 1-t/5 ∧ 2*b = 2*t/5) ∧
    (a = 1-t/5 ∧ 2*a+b = 2-t/5 ∧ 2*b = 2*t/5) := by
  dsimp
  refine ⟨⟨?_,?_,?_⟩,⟨?_,?_,?_⟩⟩ <;> ring

theorem alternate :
    let a := (3:ℝ)/5
    let b := (2:ℝ)/5
    -- 000 and 113, then 111 and 003
    (3*a = 2-1/5 ∧ 2*b = 1-1/5 ∧ b = 2/5) ∧
    (2*b = 1-1/5 ∧ 3*a = 2-1/5 ∧ b = 2/5) := by
  norm_num

def t (m j : ℕ) : ℝ := j*(2:ℝ)^j / ((m:ℝ)*2^m)
def s (m j : ℕ) : ℝ := (2:ℝ)^(j+1) / ((m:ℝ)*2^m)

theorem ends (m : ℕ) (hm : 0 < m) : t m 0 = 0 ∧ t m m = 1 := by
  unfold t
  constructor
  · simp
  · exact div_self (by positivity)

theorem split (m j : ℕ) : t m (j+1) = 2*t m j + s m j := by
  unfold t s
  rw [Nat.cast_succ, pow_succ]
  ring

theorem sizes (m j : ℕ) (hj : j < m) :
    0 ≤ t m j ∧ t m j ≤ 1 ∧ 0 ≤ s m j ∧ s m j ≤ 1/(m:ℝ) := by
  have hm : 0 < m := Nat.zero_lt_of_lt hj
  have p : 0 < (m:ℝ) := by exact_mod_cast hm
  unfold t s
  refine ⟨by positivity, ?_, by positivity, ?_⟩
  · apply (div_le_one (by positivity : 0 < (m:ℝ)*2^m)).mpr
    exact mul_le_mul (by exact_mod_cast hj.le)
      (pow_le_pow_right₀ (by norm_num) hj.le) (by positivity) p.le
  · apply (div_le_div_iff₀ (by positivity) p).mpr
    rw [one_mul, mul_comm (m:ℝ)]
    exact mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (by norm_num) hj) p.le

theorem equal_cost (m j : ℕ) (hm : 0 < m) :
    s m j ^ 2 / (2*4^j) = 2 / ((m:ℝ)^2 * 4^m) := by
  have a (k : ℕ) : (4:ℝ)^k = (2^k)^2 := by
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    norm_num
  unfold s
  rw [pow_succ, a, a]
  field_simp
  ring

theorem budget (m : ℕ) (hm : 0 < m) :
    (∑ j ∈ range m, s m j ^ 2 / (2*4^j)) / 100 =
      1 / (50 * (m:ℝ) * 4^m) := by
  simp_rw [equal_cost m _ hm]
  rw [sum_const, card_range, nsmul_eq_mul]
  field_simp
  ring

theorem derivative (a b : ℝ) (ha : a^2 = 5) (hb : b^2 = 3/5)
    (pa : 0 < a) (pb : 0 < b) :
    (45+5*a)/3600 < (4/5+b)/100 := by
  have ax : a < 9/4 := by nlinarith
  have bx : 77/100 < b := by nlinarith
  linarith


/-- Minimum of the quadratic error budget over all displacement schedules.
This is an optimization of the explicit upper estimate, not of fidelity. -/
theorem best_schedule (a b : ℕ → ℝ) (m : ℕ) (hm : 0 < m)
    (beg : a 0 = 0) (last : a m = 1)
    (law : ∀ i < m, a (i+1) = 2*a i + b i) :
    2 / ((m:ℝ) * 4^m) ≤ ∑ i ∈ range m, (b i)^2 / (2*4^i) := by
  let f (i : ℕ) := b i / 2^(i+1)
  have telescope (j : ℕ) (u : j ≤ m) : ∑ i ∈ range j, f i = a j / 2^j := by
    induction j with
    | zero => simp [beg]
    | succ k ih =>
      rw [sum_range_succ, ih (by omega), law k u]
      unfold f
      rw [pow_succ]
      field_simp
  have cs := sum_mul_sq_le_sq_mul_sq (range m) (fun _ => (1:ℝ)) f
  simp only [one_mul, one_pow, sum_const, card_range, nsmul_eq_mul,
    mul_one, telescope m le_rfl, last] at cs
  have pow4 (k : ℕ) : (4:ℝ)^k = (2^k)^2 := by
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    norm_num
  have rep (i : ℕ) : (b i)^2 / (2*4^i) = 2*(f i)^2 := by
    unfold f
    rw [pow4, pow_succ]
    field_simp
    ring
  simp_rw [rep]
  rw [← mul_sum, pow4, mul_comm (m:ℝ), ← div_div]
  apply (div_le_iff₀ (by positivity : 0 < (m:ℝ))).mpr
  rw [div_pow, one_pow, div_eq_mul_inv] at cs
  rw [div_eq_mul_inv]
  linarith only [cs]
#print axioms best_schedule

#print axioms mixture
#print axioms alternate
#print axioms ends
#print axioms split
#print axioms sizes
#print axioms equal_cost
#print axioms budget
#print axioms derivative
end Spread
