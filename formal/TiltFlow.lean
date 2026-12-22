import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Compensating for an adaptive choice of the next speaker.
The child weights p are conditional under the unmodified law.
The multipliers m change the law and a and b are the compensators
at the parent and child. -/
open Finset
noncomputable section
namespace TiltFlow
variable {ι : Type} [Fintype ι]

theorem plus_minus (x : ℝ) : max x 0 = x + max (-x) 0 := by
  rcases le_total 0 x with h|h
  · rw [max_eq_left h, max_eq_right (by linarith : -x ≤ 0), add_zero]
  · rw [max_eq_right h, max_eq_left (by linarith : 0 ≤ -x), add_neg_cancel]

theorem speaker (p m b v d : ι → ℝ) (u a g : ℝ)
    (hp : ∀ i, 0 ≤ p i) (ha : 0 ≤ a) (hg : 0 ≤ g)
    (hv : ∑ i, p i * v i = u)
    (loss : ∀ i, max (-v i) 0 ≤ d i)
    (fee : ∀ i, m i * b i ≤ g*a) :
    ∑ i, p i * (m i * b i * max (v i) 0) ≤
      g * a * (max u 0 + ∑ i, p i * d i) := by
  calc
    _ ≤ ∑ i, p i * (g*a * max (v i) 0) := by
      apply sum_le_sum
      intro i _
      exact mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_right (fee i) (le_max_right _ _)) (hp i)
    _ = g*a * ∑ i, p i * max (v i) 0 := by
      rw [mul_sum]
      apply sum_congr rfl
      intro i _
      ring
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_left _ (mul_nonneg hg ha)
      simp_rw [plus_minus (v _), mul_add]
      rw [sum_add_distrib, hv]
      exact add_le_add (le_max_left _ _) (sum_le_sum fun i _ =>
        mul_le_mul_of_nonneg_left (loss i) (hp i))

theorem spectator (p m b : ι → ℝ) (u a g : ℝ)
    (hp : ∀ i, 0 ≤ p i) (hm : ∀ i, 0 ≤ m i)
    (mean : ∑ i, p i * m i = 1) (fee : ∀ i, b i ≤ g*a) :
    ∑ i, p i * (m i * b i * max u 0) ≤ g*a * max u 0 := by
  calc
    _ ≤ ∑ i, (p i * m i) * (g*a * max u 0) := by
      apply sum_le_sum
      intro i _
      rw [mul_assoc (m i), ← mul_assoc]
      exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (fee i)
        (le_max_right _ _)) (mul_nonneg (hp i) (hm i))
    _ = _ := by rw [← sum_mul, mean, one_mul]

theorem active_factor (H H' z z' m s D : ℝ)
    (hs : 1 ≤ s) (hh : 0 < H) (hd : H ≤ D) (hm : m * D = H')
    (hz : 1 ≤ z*H) (hc : H'*z' ≤ s) : m*z' ≤ s*z := by
  have h0 : 0 ≤ z := nonneg_of_mul_nonneg_left (by linarith : 0 ≤ z*H) hh
  apply le_of_mul_le_mul_right _ (hh.trans_le hd)
  calc
    _ = H'*z' := by rw [← hm]; ring
    _ ≤ s := hc
    _ ≤ s*z*D := by
      rw [mul_assoc]
      have h1 := hz.trans (mul_le_mul_of_nonneg_left hd h0)
      exact le_mul_of_one_le_right (by linarith) h1

theorem idle_factor (H β s f : ℝ) (hs : s^2 = 2)
    (hh : 0 < H) (hb : 0 < β) (cap : H ≤ 2*f*β) :
    1/β ≤ (s*f)*(s/H) := by
  field_simp
  nlinarith only [cap, congrArg (fun a => a*f*β) hs]

theorem arm (x y b H H' m D : ℝ) (a : ℝ) (ax : 0 ≤ a)
    (hb : 0 < b) (hy : 0 < y) (h : b ≤ H) (hd : H ≤ D)
    (ratio : m*D = H') (deep : H' = y) (cur : x = a/b) :
    a*m/y ≤ x := by
  rw [cur]
  apply (div_le_div_iff₀ hy hb).mpr
  have hm : 0 ≤ m := nonneg_of_mul_nonneg_left
    (by rw [ratio,deep]; exact hy.le) (hb.trans_le (h.trans hd))
  calc
    _ ≤ a*m*D := mul_le_mul_of_nonneg_left (h.trans hd) (mul_nonneg ax hm)
    _ = _ := by rw [mul_assoc, ratio, deep]

theorem inflation (f : ℕ → ℝ) (hf : ∀ j, 0 ≤ f j) (n : ℕ)
    (small : ∑ j ∈ range n, f j ≤ 1/2) :
    ∏ j ∈ range n, (1+f j) ≤ 2 := by
  have u : (∏ j ∈ range n, (1+f j)) * (1-∑ j ∈ range n, f j) ≤ 1 := by
    clear small
    induction n with
    | zero => simp
    | succ k ih =>
      rw [sum_range_succ, prod_range_succ, mul_assoc]
      have h1 : 0 ≤ ∑ j ∈ range k, f j := sum_nonneg (fun j _ => hf j)
      have h2 : 0 ≤ ∏ j ∈ range k, (1+f j) :=
        prod_nonneg (fun j _ => by linarith [hf j])
      apply le_trans _ ih
      apply mul_le_mul_of_nonneg_left _ h2
      nlinarith only [mul_nonneg h1 (hf k), sq_nonneg (f k)]
  have h3 : 0 ≤ ∏ j ∈ range n, (1+f j) :=
    prod_nonneg (fun j _ => by linarith [hf j])
  nlinarith only [u, mul_le_mul_of_nonneg_left small h3]

theorem grow (f : ℕ → ℝ) (hf : ∀ j, 0 ≤ f j) (k : ℕ) :
    1 ≤ ∏ j ∈ range k, (1+f j) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [prod_range_succ]
    exact ih.trans (le_mul_of_one_le_right (by linarith) (le_add_of_nonneg_right (hf k)))

theorem accumulate (Y E f : ℕ → ℝ) (s : ℝ)
    (hf : ∀ j, 0 ≤ f j) (he : ∀ j, 0 ≤ E j)
    (hs : 0 ≤ s) (start : Y 0 = 0)
    (step : ∀ j, Y (j+1) ≤ (1+f j) * (Y j + s*E j))
    (n : ℕ) :
    Y n ≤ (∏ j ∈ range n, (1+f j)) * (s*∑ j ∈ range n, E j) := by
  induction n with
  | zero => simp [start]
  | succ k ih =>
    have a : 1 ≤ ∏ j ∈ range k, (1+f j) :=
      grow f hf k
    have e := le_mul_of_one_le_left (mul_nonneg hs (he k)) a
    rw [sum_range_succ, prod_range_succ]
    apply le_trans (step k)
    calc
      _ ≤ (1+f k) * ((∏ j ∈ range k, (1+f j)) * (s*∑ j ∈ range k, E j) +
           (∏ j ∈ range k, (1+f j)) * (s*E k)) :=
        mul_le_mul_of_nonneg_left (add_le_add ih e) (by linarith [hf k])
      _ = _ := by ring

#print axioms speaker
#print axioms spectator
#print axioms active_factor
#print axioms idle_factor
#print axioms arm
#print axioms inflation
#print axioms accumulate
end TiltFlow
