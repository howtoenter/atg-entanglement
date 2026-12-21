import Probability
import Mathlib.Tactic.Ring

/-!
The second endpoint and normalization in S7. We work with arbitrary finite
column families. Inputs include bounds on the two filtered local operators,
the SVD factorization and the interpolation inequality. Only the Fourier
matrix, contractions, power accounting and record sum are proved here.
-/
open Finset PairProbability
noncomputable section
namespace BridgeMoment

variable {I K X U : Type} [Fintype I] [Fintype K] [Fintype X] [Fintype U]

/-- For given i, apply the transpose of the B block to every A slice.
The same lemma works with the reshaped j column of C and slices of D. -/
theorem columns (A : I → K → X → ℂ) (B : I → U → X → ℂ)
    (b : ℝ) (bound : ∀ i v, mass (action (B i) v) ≤ b * mass v) :
    (∑ k, ∑ u, mass (fun i => action (B i) (A i k) u)) ≤
      b * ∑ k, ∑ i, mass (A i k) := by
  rw [mul_sum]
  apply sum_le_sum
  intro k _
  simp only [mass, mul_sum]
  rw [sum_comm]
  exact sum_le_sum fun i _ => by simpa only [mass, mul_sum] using bound i (A i k)

/-- The free index K here includes the stock registers and the AC order. -/
theorem fourier [DecidableEq I] (X Y : K → I → ℂ)
    {F : I → I → ℂ} (hf : Columns F) :
    ‖∑ k, pair (X k) (action F (Y k))‖ ^ 2 ≤
      (∑ k, mass (X k)) * ((Fintype.card I : ℝ) * ∑ k, mass (Y k)) := by
  have h := pair_bound (fun t : K × I => X t.1 t.2)
    (fun t : K × I => action F (Y t.1) t.2)
  have z : (∑ k, ∑ i, ‖action F (Y k) i‖ ^ 2) =
      (Fintype.card I : ℝ) * ∑ k, mass (Y k) := by
    rw [mul_sum]
    exact sum_congr rfl fun k _ => orthogonal_mass hf (Y k)
  simp only [pair, mass, Fintype.sum_prod_type] at h
  rw [z] at h
  exact h

/-- Squared modulus at the center, squared again to remove square roots. -/
theorem raw {u v x y s t p b c n h : ℝ}
    (v0 : 0 ≤ v) (x0 : 0 ≤ x) (y0 : 0 ≤ y)
    (n0 : 0 ≤ n) (p0 : 0 ≤ p)
    (interpolation : s^2 ≤ u*v) (plus : u ≤ p) (minus : v ≤ x*(n*y))
    (ab : x ≤ b*t) (cd : y ≤ c*h) :
    s^2 ≤ n*p*(t*h*b*c) := by
  have a := mul_le_mul ab (mul_le_mul_of_nonneg_left cd n0)
    (mul_nonneg n0 y0) (x0.trans ab)
  calc
    _ ≤ p*(b*t*(n*(c*h))) := interpolation.trans
      (mul_le_mul plus (minus.trans a) v0 p0)
    _ = _ := by ring

/-- n,b,a are dimensions of the repeated P word, BD and AD stock.
The same positive denominators occur on the two sides after rescaling. -/
theorem normalized (n b a y hit p t : ℝ)
    (hn : 0 < n) (hb : 0 < b) (ha : 0 < a) (hy : 0 < y)
    (rawBound : hit^2 ≤ n*a*p*t) :
    (hit / (n^2*b*a*y))^2 * y^2 ≤
      (n^3*b*a) * (p/(n^2*b*a)) * (t/(n^4*b^2*a)) := by
  calc
    _ = hit^2 / (n^4*b^2*a^2) := by field_simp
    _ ≤ (n*a*p*t) / (n^4*b^2*a^2) :=
      div_le_div_of_nonneg_right rawBound (by positivity)
    _ = _ := by field_simp

/-- A single input test allows arbitrarily varying partitions. -/
theorem summed (p t q : I → ℝ) (f : ℝ)
    (p0 : ∀ i, 0 ≤ p i) (t0 : ∀ i, 0 ≤ t i) (q0 : ∀ i, 0 ≤ q i)
    (f0 : 0 ≤ f) (test : ∑ i, t i ≤ 1)
    (point : ∀ i, (f*q i)^2 ≤ p i*t i) :
    (f*∑ i, q i)^2 ≤ ∑ i, p i := by
  have h : f*∑ i, q i ≤ ∑ i, Real.sqrt (p i) * Real.sqrt (t i) := by
    rw [mul_sum]
    apply sum_le_sum
    intro i _
    rw [← Real.sqrt_mul (p0 i)]
    exact Real.le_sqrt_of_sq_le (point i)
  have hs := pow_le_pow_left₀ (mul_nonneg f0 (sum_nonneg fun i _ => q0 i)) h 2
  refine (hs.trans (sum_mul_sq_le_sq_mul_sq univ (fun i => Real.sqrt (p i))
    (fun i => Real.sqrt (t i)))).trans ?_
  simp only [Real.sq_sqrt (p0 _), Real.sq_sqrt (t0 _)]
  exact mul_le_of_le_one_right (sum_nonneg fun i _ => p0 i) test

#print axioms columns
#print axioms fourier
#print axioms raw
#print axioms normalized
#print axioms summed
end BridgeMoment
