import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
Core finite inequalities for the link-price converse.

A, B and C denote positive dimension ratios, not the laboratory names.
The bin estimates are hypotheses of the scalar cancellation lemmas. The
matrix contraction and coherent regrouping below work on actual finite
arrays. These statements assume no orthogonality between different bins.
-/
open Finset
noncomputable section
namespace LinkPrices

section Products
variable {q p A B C x y z : ℝ}

theorem quadratic (hq : 0 ≤ q) (hA : 0 < A)
    (h : q*A ≤ p) (g : q ≤ x*A) : q^2 ≤ p*x := by
  apply le_of_mul_le_mul_right _ hA
  calc
    _ = q*A*q := by ring
    _ ≤ p*(x*A) := mul_le_mul h g hq (le_trans (by positivity) h)
    _ = _ := by ring

theorem cubic (hq : 0 ≤ q) (hA : 0 < A) (hB : 0 < B)
    (h : q*(A*B) ≤ p) (g : q ≤ x*A) (k : q ≤ y*B) :
    q^3 ≤ p*x*y := by
  apply le_of_mul_le_mul_right _ (mul_pos hA hB)
  calc
    _ = (q*(A*B))*q*q := by ring
    _ ≤ (p*(x*A))*(y*B) := by
      have hp := le_trans (by positivity : 0 ≤ q*(A*B)) h
      exact mul_le_mul (mul_le_mul h g hq hp) k hq (mul_nonneg hp (hq.trans g))
    _ = _ := by ring

theorem two_degrees (hq : 0 ≤ q) (hA : 0 < A) (hB : 0 < B)
    (h : q ≤ p*(A*B)) (g : q*A ≤ x) (k : q*B ≤ y) :
    q^3 ≤ p*x*y := by
  apply le_of_mul_le_mul_right _ (mul_pos hA hB)
  calc
    _ = q*(q*A)*(q*B) := by ring
    _ ≤ (p*(A*B))*x*y := by
      have hg := le_trans (by positivity : 0 ≤ q*A) g
      exact mul_le_mul (mul_le_mul h g (by positivity) (hq.trans h)) k
        (by positivity) (mul_nonneg (hq.trans h) hg)
    _ = _ := by ring

theorem quartic (hq : 0 ≤ q) (hA : 0 < A) (hB : 0 < B) (hC : 0 < C)
    (h : q*(A*B*C) ≤ p) (g : q ≤ x*A) (k : q ≤ y*B) (w : q ≤ z*C) :
    q^4 ≤ p*x*y*z := by
  apply le_of_mul_le_mul_right _ (mul_pos (mul_pos hA hB) hC)
  calc
    _ = q*(A*B*C)*q*q*q := by ring
    _ ≤ p*(x*A)*(y*B)*(z*C) := by
      have hp := le_trans (by positivity : 0 ≤ q*(A*B*C)) h
      have hp' := mul_nonneg hp (hq.trans g)
      exact mul_le_mul (mul_le_mul (mul_le_mul h g hq hp) k hq hp') w hq
        (mul_nonneg hp' (hq.trans k))
    _ = _ := by ring
end Products

variable {I J E : Type} [Fintype I] [Fintype J] [Fintype E]

/-- Contracting two local arrays along the internal Bell index E.
The hypothesis on X is the squared operator norm bound on its slice. -/
theorem sliced (X : I → E → ℂ) (Y : J → E → ℂ) {u : ℝ}
    (h : ∀ w : E → ℂ, (∑ i, ‖∑ e, X i e * w e‖^2) ≤ u * ∑ e, ‖w e‖^2) :
    (∑ i, ∑ j, ‖∑ e, X i e * Y j e‖^2) ≤ u * ∑ j, ∑ e, ‖Y j e‖^2 := by
  rw [sum_comm, mul_sum]
  exact sum_le_sum fun j _ => h (Y j)

/-- Cauchy on the shared input letter. The two agreeing local
Frobenius weights stay together and the third is summed independently. -/
theorem shared (a b d : I → ℝ) (f : I → ℂ)
    (h : ∀ i, ‖f i‖ ≤ a i * b i * d i) :
    ‖∑ i, f i‖^2 ≤ (∑ i, a i^2 * b i^2) * ∑ i, d i^2 := by
  have h' : ‖∑ i, f i‖ ≤ ∑ i, a i * b i * d i :=
    le_trans (norm_sum_le _ _) (sum_le_sum fun i _ => h i)
  apply le_trans (pow_le_pow_left₀ (norm_nonneg _) h' 2)
  simpa only [mul_pow] using sum_mul_sq_le_sq_mul_sq univ (fun i => a i*b i) d

lemma sum_real (r : I → ℝ) :
    (∑ i, r i)^2 ≤ (Fintype.card I : ℝ) * ∑ i, r i^2 := by
  simpa using sum_mul_sq_le_sq_mul_sq univ (fun _ : I => (1 : ℝ)) r

/-- Collect the A bins after cancelling their scale. -/
theorem collect (f : I → ℂ) {w : ℝ} (h : ∀ i, (‖f i‖^2)^2 ≤ w) :
    (‖∑ i, f i‖^2)^2 ≤ (Fintype.card I : ℝ)^4 * w := by
  have a : ‖∑ i, f i‖^2 ≤ (Fintype.card I : ℝ) * ∑ i, ‖f i‖^2 :=
    le_trans (pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le _ _) 2)
      (sum_real (fun i => ‖f i‖))
  have b : (∑ i, (‖f i‖^2)^2) ≤ (Fintype.card I : ℝ)*w :=
    le_trans (sum_le_sum (s := univ) (fun i _ => h i)) (by simp)
  apply le_trans (pow_le_pow_left₀ (sq_nonneg _) a 2)
  rw [mul_pow]
  calc
    _ ≤ (Fintype.card I : ℝ)^2 * (Fintype.card I *
          ∑ i, (‖f i‖^2)^2) :=
      mul_le_mul_of_nonneg_left (sum_real (fun i => ‖f i‖^2)) (by positivity)
    _ ≤ (Fintype.card I : ℝ)^2 * (Fintype.card I * (Fintype.card I * w)) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left b (by positivity)) (by positivity)
    _ = _ := by ring

/-- In the exceptional three-reader case the A filters depend on
the shared letter. Apply the C estimate only to their coherent sum. -/
theorem conditional (f : I → ℂ) (A : I → ℝ) {B p x y : ℝ}
    (ha : ∀ i, 0 < A i) (hb : 0 < B)
    (rank : ∀ i, ‖f i‖^2 * A i ≤ p)
    (split : ∀ i, ‖f i‖^2 ≤ (x*B) * A i)
    (outside : ‖∑ i, f i‖^2 * B ≤ y) :
    (‖∑ i, f i‖^2)^3 ≤ (Fintype.card I : ℝ)^4 * p * x * y := by
  have upper := collect f (fun i =>
    quadratic (sq_nonneg _) (ha i) (rank i) (split i))
  apply le_of_mul_le_mul_right _ hb
  calc
    _ = (‖∑ i, f i‖^2)^2 * (‖∑ i, f i‖^2 * B) := by ring
    _ ≤ ((Fintype.card I : ℝ)^4 * (p * (x*B))) * y :=
      mul_le_mul upper outside (by positivity) ((sq_nonneg _).trans upper)
    _ = _ := by ring

#print axioms quadratic
#print axioms cubic
#print axioms two_degrees
#print axioms quartic
#print axioms sliced
#print axioms shared
#print axioms conditional
end LinkPrices
