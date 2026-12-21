import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
Scalar and finite-array parts of the optimal source check.
The restricted-processor inequalities on the three subspaces, output
effect comparison and separability of a source pass effect are inputs.
-/
noncomputable section
open Finset
namespace AuditOptimum

/-- The seven alternatives dominate the honest expectation for every
product term. A,B,C are the core masses at 0,12 and {4,8}. D,E are the
auxiliary masses in the target and the other three Bell states. -/
theorem alternatives {A B C D E : ℝ} (h : A ≤ B+C)
    (g : D ≤ E) (c : 0 ≤ C) (d : 0 ≤ D) :
    A*D ≤ B*D+C*E := by
  nlinarith [mul_le_mul_of_nonneg_right h d, mul_le_mul_of_nonneg_left g c]

/-- The three subspaces bound the high modes outside the honest state. -/
theorem cover {p x y z q : ℝ} (h : p+x ≤ 1/2) (g : p+y ≤ 1/2)
    (k : p+z ≤ 1/2) (u : q ≤ x+y+z) : p+q/3 ≤ 1/2 := by
  linarith

/-- Convexity of the inverse at the largest possible high coefficient.
L and H are the denominators at the low and honest modes. -/
theorem chord {L H T : ℝ} (hl : 0 < L) (hh : 0 < H)
    (ht : 2*L+H ≤ 3*T) : 1/T ≤ (2/L+1/H)/3 := by
  have hp : 0 < T := by linarith
  field_simp
  nlinarith [sq_nonneg (L-H), mul_le_mul_of_nonneg_right ht
    (by linarith : 0 ≤ 2*H+L)]

/-- Compress the weighted resolvent on an arbitrary vector. z is one at
the honest word, 1/3 on high modes and zero elsewhere. -/
theorem compress {I : Type} [Fintype I] (p z f : I → ℝ) (l h : ℝ)
    (hl : 0 ≤ l) (hh : l ≤ h) (hp : ∀ i, 0 ≤ p i)
    (cap : ∀ i, f i ≤ l+(h-l)*z i)
    (total : ∑ i, p i ≤ 1) (cost : ∑ i, p i*z i ≤ 1/2) :
    ∑ i, p i*f i ≤ (l+h)/2 := by
  calc
    _ ≤ ∑ i, p i*(l+(h-l)*z i) :=
      sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (cap i) (hp i)
    _ = (∑ i, p i)*l+(h-l)*∑ i, p i*z i := by
      rw [sum_mul, mul_sum, ← sum_add_distrib]
      refine sum_congr rfl fun i _ => ?_
      ring
    _ ≤ _ := by
      nlinarith [mul_le_mul_of_nonneg_right total hl,
        mul_le_mul_of_nonneg_left cost (sub_nonneg.mpr hh)]

/-- At the proposed eigenvalue the two extreme inverse weights average to 1/b. -/
theorem resolvent {a b g : ℝ} (pa : 0 < a) (pb : 0 < b) (small : 2*g ≤ b)
    (gap : (a-2*g)*(b-2*g) = 2*g^2) :
    b*(1/(b-g)+1/(a+b-g))/2 = 1 := by
  have x : 0 < b-g := by linarith
  have y : 0 < a+b-g := by linarith
  field_simp
  nlinarith

/-- Upper bound on the gain over all trial weights. u stands for sqrt 14. -/
theorem optimum {a b g u : ℝ} (budget : 7*a+9*b = 6)
    (small : 2*g ≤ a) (small' : 2*g ≤ b) (gap : (a-2*g)*(b-2*g) = 2*g^2)
    (root : u^2 = 14) (pos : 0 < u) : g ≤ 3/(16+3*u) := by
  have idx : (6-32*g)^2 - (6*u*g)^2 =
      (7*(a-2*g)-9*(b-2*g))^2 := by
    have rhs : 6-32*g = 7*(a-2*g)+9*(b-2*g) := by linarith
    rw [rhs]
    have h : (6*u*g)^2 = 4*7*9*((a-2*g)*(b-2*g)) := by
      rw [gap, mul_pow, mul_pow, root]
      ring
    rw [h]
    ring
  have h0 : 0 ≤ 6-32*g := by linarith
  have le : 6*u*g ≤ 6-32*g := by
    by_contra! lt
    nlinarith [sq_nonneg (7*(a-2*g)-9*(b-2*g)),
      mul_self_lt_mul_self h0 lt]
  apply (le_div_iff₀ (by linarith : 0 < 16+3*u)).mpr
  nlinarith

#print axioms alternatives
#print axioms cover
#print axioms chord
#print axioms compress
#print axioms resolvent
#print axioms optimum
end AuditOptimum
