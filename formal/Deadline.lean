import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Quantitative geometry for limits.pdf, S8 and S9.
In the positive-coordinate case write p = u / x and q = v / y.
Mixed moments and the two Cauchy bounds are external hypotheses. -/
noncomputable section
namespace Deadline

theorem left_read (x y p q : ℝ) (hx : 0 < x) (hy : 0 < y)
    (hp : 0 ≤ p) (hq : 0 ≤ q) (hq1 : q ≤ 1)
    (idn : 2*x*p+y*q = 3*x*y) (cs : q^2*(1-x)^2 ≤ 9*x*p) :
    min y q ≤ 24 * min x p := by
  have xq : q ≤ 3*x := by
    apply le_of_mul_le_mul_left _ hy
    nlinarith [mul_nonneg hx.le hp]
  have mp : min y q ≤ 24*p := by
    by_cases h : 1/2 ≤ x
    · apply le_trans (min_le_left y q)
      apply le_of_mul_le_mul_left _ hx
      nlinarith only [idn, mul_le_mul_of_nonneg_left h hy.le,
        mul_le_mul_of_nonneg_left hq1 hy.le, mul_nonneg hx.le hp]
    · by_cases e : y*q ≤ 2*x*p
      · apply le_trans (min_le_left y q)
        apply le_of_mul_le_mul_left _ hx
        nlinarith only [idn, e, mul_nonneg hx.le hp]
      · have cap : 3*x ≤ 2*q := by
          apply le_of_mul_le_mul_left _ hy
          nlinarith only [idn, not_le.mp e]
        have b : (1:ℝ)/4 ≤ (1-x)^2 := by nlinarith [sq_nonneg (x-1/2)]
        have qs : q^2 ≤ 36*x*p := by
          nlinarith only [cs, mul_le_mul_of_nonneg_left b (sq_nonneg q)]
        apply le_trans (min_le_right y q)
        by_cases z : q = 0
        · linarith
        apply le_of_mul_le_mul_left _ (lt_of_le_of_ne hq (Ne.symm z))
        nlinarith only [qs, mul_le_mul_of_nonneg_right cap hp]
  rcases le_total x p with a|a
  · rw [min_eq_left a]
    linarith [min_le_right y q]
  · rwa [min_eq_right a]

theorem right_read (x y p q : ℝ) (hx : 0 < x) (hy : 0 < y)
    (hp : 0 ≤ p) (hq : 0 ≤ q) (hp1 : p ≤ 1)
    (idn : 2*x*p+y*q = 3*x*y) (cs : 4*p^2*(1-y)^2 ≤ 9*y*q) :
    min x p ≤ 75 * min y q := by
  have yp : 2*p ≤ 3*y := by
    apply le_of_mul_le_mul_left _ hx
    nlinarith [mul_nonneg hy.le hq]
  have mq : min x p ≤ 75*q := by
    by_cases h : 4/5 ≤ y
    · apply le_trans (min_le_left x p)
      apply le_of_mul_le_mul_left _ hy
      nlinarith only [idn, mul_le_mul_of_nonneg_left h hx.le,
        mul_le_mul_of_nonneg_left hp1 hx.le, mul_nonneg hy.le hq]
    · by_cases e : 2*x*p ≤ y*q
      · apply le_trans (min_le_left x p)
        apply le_of_mul_le_mul_left _ hy
        nlinarith only [idn, e, mul_nonneg hy.le hq]
      · have cap : 3*y ≤ 4*p := by
          apply le_of_mul_le_mul_left _ hx
          nlinarith only [idn, not_le.mp e]
        have b : (1:ℝ)/25 ≤ (1-y)^2 := by nlinarith [sq_nonneg (y-4/5)]
        have ps : 4*p^2 ≤ 225*y*q := by
          nlinarith only [cs, mul_le_mul_of_nonneg_left b (sq_nonneg p)]
        apply le_trans (min_le_right x p)
        by_cases z : p = 0
        · linarith
        apply le_of_mul_le_mul_left _ (lt_of_le_of_ne hp (Ne.symm z))
        nlinarith only [ps, mul_le_mul_of_nonneg_right cap hq]
  rcases le_total y q with a|a
  · rw [min_eq_left a]
    linarith [min_le_right x p]
  · rwa [min_eq_right a]

theorem step (a b a' b' err : ℝ) (err0 : 0 ≤ err)
    (ha : 0 ≤ a') (hb : 0 ≤ b')
    (move : a' = a ∨ b' = b)
    (l : a'/100-err ≤ b') (r : b'/100-err ≤ a') :
    min a b / 100 - err ≤ min a' b' := by
  rcases move with h|h
  · subst a'
    apply le_min
    · linarith [min_le_left a b]
    · linarith [min_le_left a b]
  · subst b'
    apply le_min
    · linarith [min_le_right a b]
    · linarith [min_le_right a b]

theorem steps (D : ℕ → ℝ) (err : ℝ) (he : 0 ≤ err)
    (hi : D 0 = 1/4) (hs : ∀ i, D i / 100 - err ≤ D (i+1)) (n : ℕ) :
    (1/100 : ℝ)^n / 4 - 2*err ≤ D n := by
  induction n with
  | zero => rw [pow_zero]; linarith
  | succ j ih => rw [pow_succ]; linarith [hs j]

theorem split_x (t : ℝ) (ht : t < 1) :
    let p := t/(2-t)
    p + (1-p)*(t/2) = t ∧
    p*((3*t-t^2)/2)+(1-p)*(t^2/4) = t^2 := by
  have h : 2-t ≠ 0 := by linarith
  dsimp
  constructor <;> field_simp <;> ring

theorem split_y (t : ℝ) (ht : t < 1) :
    let p := t/(2-t)
    p*(3*(t/2)-2*(t/2)^2)+(1-p)*(t^2/4) = t^2 := by
  have h : 2-t ≠ 0 := by linarith
  dsimp
  field_simp
  ring

theorem mass_step (t : ℝ) (ht : t < 1) :
    (1-t/(2-t))^2 * (1-t/2)^2 = (1-t)^2 := by
  have h : 2-t ≠ 0 := by linarith
  field_simp
  ring

/-- At time n, t and e are indicators of ongoing and exceptional runs.
The separate hypotheses hold on completed and continuing good paths.
The bound allows the arbitrary real H of a bad path. -/
theorem lower_fraction {ι : Type} [Fintype ι] (p H t e : ι → ℝ)
    (err bad : ℝ) (hp : ∀ i, 0 ≤ p i) (total : ∑ i, p i = 1)
    (he : 0 ≤ err)
    (ht : ∀ i, t i = 0 ∨ t i = 1) (hex : ∀ i, e i = 0 ∨ e i = 1)
    (good : ∀ i, e i = 0 → t i = 1 → H i ≤ 1+err)
    (done : ∀ i, e i = 0 → t i = 0 → H i ≤ err)
    (cap : ∀ i, H i ≤ bad)
    (initial : ∑ i, p i * H i = 9/16) :
    9/16 - err - bad * (∑ i, p i * e i) ≤ ∑ i, p i * t i := by
  have each (i : ι) : H i ≤ t i + err + bad * e i := by
    rcases hex i with h|h
    · rw [h, mul_zero, add_zero]
      rcases ht i with k|k
      · rw [k, zero_add]; exact done i h k
      · rw [k]; exact good i h k
    · rw [h, mul_one]
      rcases ht i with k|k <;> linarith [cap i]
  have bound : ∑ i, p i*H i ≤ ∑ i, p i*(t i+err+bad*e i) :=
    Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (each i) (hp i))
  simp_rw [mul_add, mul_left_comm (p _) bad, Finset.sum_add_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, total, initial] at bound
  linarith

#print axioms left_read
#print axioms right_read
#print axioms step
#print axioms steps
#print axioms split_x
#print axioms split_y
#print axioms mass_step
#print axioms lower_fraction
end Deadline
