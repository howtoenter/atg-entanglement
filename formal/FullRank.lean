import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Scalar spectral bounds used by the likelihood argument.

For each continuation let p,q be conditional probabilities, t the
effect trace, s its top eigenvalue and r_i the ratio of the bottom to
top eigenvalue for local factor i. The Rayleigh inequalities, Schmidt
monotonicity and finite-dimensional compactness are mathematical inputs.
-/
open Finset
noncomputable section
namespace FullRank

theorem jump {P Q p q e β x : ℝ} (hβ : 0 < β) (hP : 0 ≤ P)
    (hq : 0 ≤ q) (hl : x*Q < P) (hp : β/2 * e ≤ p) (he : q ≤ e) :
    β/2*x*(Q*q) ≤ P*p := by
  have h : 0 ≤ β/2 := by positivity
  linarith only [mul_le_mul_of_nonneg_right hl.le (mul_nonneg h hq),
    mul_le_mul_of_nonneg_left ((mul_le_mul_of_nonneg_left he h).trans hp) hP]

variable {I : Type} [Fintype I]

theorem effect {p q t s β d : ℝ} (r : I → ℝ)
    (hβ : 0 < β) (hd : 0 < d) (hp : 0 < p)
    (hps : p ≤ s) (hst : s ≤ t) (hr : ∀ i, 0 ≤ r i)
    (least : ∀ i, β*p ≤ r i*s)
    (ref : s * (∏ i, r i) ≤ q) :
    (β/(4*d))^(Fintype.card I) * (p-t/(4*d)) ≤ q := by
  have h4 : 0 < 4*d := by positivity
  have hs := hp.trans_le hps
  have ht := hs.trans_le hst
  have hq := (mul_nonneg hs.le (prod_nonneg fun i _ => hr i)).trans ref
  by_cases h : p ≤ t/(4*d)
  · exact (mul_nonpos_of_nonneg_of_nonpos (by positivity) (sub_nonpos.mpr h)).trans hq
  have bound : ∀ i, β/(4*d) ≤ r i := by
    intro i
    apply (div_le_iff₀ h4).mpr
    have l := (div_lt_iff₀ h4).mp (lt_of_not_ge h)
    apply le_of_mul_le_mul_right _ hp
    linarith only [least i, mul_le_mul_of_nonneg_left (hst.trans l.le) (hr i)]
  have prodBound : (β/(4*d))^(Fintype.card I) ≤ ∏ i, r i := by
    simpa only [prod_const, card_univ] using prod_le_prod (s := univ) (f := fun _ : I => β/(4*d)) (g := r)
      (fun _ _ => by positivity) (fun i _ => bound i)
  rw [mul_comm]
  exact (mul_le_mul (show p-t/(4*d) ≤ s by linarith [div_pos ht h4])
    prodBound (by positivity) hs.le).trans ref

/-- Sum the pointwise inequality over any good continuation event. -/
theorem half {J : Type} [Fintype J] (p q t : J → ℝ) {c d : ℝ}
    (hc : 0 ≤ c) (hd : 0 < d)
    (he : ∀ j, c*(p j-t j/(4*d)) ≤ q j)
    (hp : 1/2 ≤ ∑ j, p j) (ht : (∑ j, t j) ≤ d) :
    c/4 ≤ ∑ j, q j := by
  have u := sum_le_sum (s := univ) fun j _ => he j
  rw [← mul_sum, sum_sub_distrib] at u
  have eq : (∑ j, t j/(4*d)) = (∑ j, t j)/(4*d) := by
    simp only [div_eq_mul_inv, sum_mul]
  rw [eq] at u
  have v : (∑ j, t j)/(4*d) ≤ 1/4 := by
    apply (div_le_iff₀ (by positivity : 0 < 4*d)).mpr
    linarith
  exact le_trans (by
    rw [div_eq_mul_one_div]
    exact mul_le_mul_of_nonneg_left (by linarith only [hp, v]) hc) u

/-- Once the bound on each open neighbourhood has passed to the limit,
the mass at zero vanishes. -/
theorem no_atom {m κ : ℝ} (hm : 0 ≤ m) (hk : 0 < κ)
    (h : ∀ n : ℕ, m ≤ (1-κ)^n) : m = 0 := by
  by_contra he
  obtain ⟨n, hn⟩ := exists_pow_lt_of_lt_one (hm.lt_of_ne (Ne.symm he))
    (show 1-κ < 1 by linarith)
  exact (not_le.mpr hn) (h n)

#print axioms jump
#print axioms effect
#print axioms half
#print axioms no_atom
end FullRank
