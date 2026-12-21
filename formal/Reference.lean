import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.Compact
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
Compactness step for the sourcewise comparison in S6.
Normalize t = 1. With η = 1/m, put B = (b / d^e)^m and
c = (d^(-12) / d^e)^m. All quantities in the conclusion use
ordinary natural powers. p may vanish on part of the compact set.
-/
noncomputable section
namespace Reference
variable {X : Type} [TopologicalSpace X] {S : Set X}

theorem uniform (K : IsCompact S) (q p B : X → ℝ) (m : ℕ) (c : ℝ)
    (hc : 0 < c) (hq : Continuous q) (hp : Continuous p) (hB : Continuous B)
    (qq : ∀ x ∈ S, 0 ≤ q x) (qp : ∀ x ∈ S, q x ≤ p x)
    (cap : ∀ x ∈ S, p x < 1)
    (support : ∀ x ∈ S, c * p x ^ m ≤ B x)
    (exactHit : ∀ x ∈ S, q x = p x → p x ^ m ≤ B x) :
    ∃ N : ℕ, ∀ n ≥ N, ∀ x ∈ S, q x ^ (m + 1 + n) ≤ B x * p x ^ n := by
  let T := S ∩ {x | c ≤ p x ∧ B x ≤ p x ^ (m+1)}
  have kt : IsCompact T := by
    exact K.inter_right ((isClosed_le continuous_const hp).inter
      (isClosed_le hB (hp.pow (m+1))))
  have positive : ∀ x ∈ T, 0 < p x := fun _ h => hc.trans_le h.2.1
  have gap : ∃ N : ℕ, ∀ n ≥ N, ∀ x ∈ T, (q x / p x)^n ≤ c := by
    by_cases ne : T.Nonempty
    · obtain ⟨y, hy, peak⟩ := kt.exists_isMaxOn ne
        (hq.continuousOn.div hp.continuousOn (fun x h => (positive x h).ne'))
      have py := positive y hy
      have strict : q y < p y := by
        refine (qp y hy.1).lt_of_ne ?_
        intro he
        have lh := (exactHit y hy.1 he).trans hy.2.2
        rw [pow_succ] at lh
        exact (not_le.mpr (mul_lt_of_lt_one_right (pow_pos py m) (cap y hy.1))) lh
      have ratio := (div_lt_one py).mpr strict
      obtain ⟨N, lower⟩ := exists_pow_lt_of_lt_one hc ratio
      refine ⟨N, fun n hn x hx => ?_⟩
      have x0 := div_nonneg (qq x hx.1) (positive x hx).le
      have y0 := div_nonneg (qq y hy.1) py.le
      exact (pow_le_pow_left₀ x0 (peak hx) n).trans
        ((pow_le_pow_of_le_one y0 ratio.le hn).trans lower.le)
    · exact ⟨0, fun _ _ x hx => False.elim (ne ⟨x, hx⟩)⟩
  obtain ⟨N, bound⟩ := gap
  refine ⟨N, fun n hn x hx => ?_⟩
  have hq0 := qq x hx
  have hp0 := hq0.trans (qp x hx)
  have qn := pow_le_pow_left₀ hq0 (qp x hx) n
  rw [pow_add]
  refine le_trans (mul_le_mul_of_nonneg_right
    (pow_le_pow_left₀ hq0 (qp x hx) (m+1)) (pow_nonneg hq0 n)) ?_
  by_cases good : p x ^ (m+1) ≤ B x
  · exact mul_le_mul good qn (pow_nonneg hq0 n) ((pow_nonneg hp0 _).trans good)
  have large : c ≤ p x := by
    by_contra! small
    apply good
    rw [pow_succ, mul_comm]
    exact (mul_le_mul_of_nonneg_right small.le (pow_nonneg hp0 m)).trans (support x hx)
  have xt : x ∈ T := ⟨hx, large, (lt_of_not_ge good).le⟩
  have h := bound n hn x xt
  rw [div_pow, div_le_iff₀ (pow_pos (positive x xt) n)] at h
  calc
    _ ≤ p x ^ m * (c * p x ^ n) := mul_le_mul
      (by rw [pow_succ]; exact mul_le_of_le_one_right (pow_nonneg hp0 _) (cap x hx).le)
      h (pow_nonneg hq0 _) (pow_nonneg hp0 _)
    _ = c * p x ^ m * p x ^ n := by rw [← mul_assoc, mul_comm (p x ^ m)]
    _ ≤ _ := mul_le_mul_of_nonneg_right (support x hx) (pow_nonneg hp0 _)

#print axioms uniform
end Reference
