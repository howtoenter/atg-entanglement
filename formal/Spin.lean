import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Algebra in the six-port audit. The port model and the translation from
physical instruments to these finite arrays are specified in paper/audit.pdf.
-/
open Finset
noncomputable section
namespace RingAudit

/-- Grouping the other three qubits into a complement index gives a
sum of these determinants. u,v are the two complementary slices. -/
theorem localLaw (a b c d x y u v : ℂ) :
    (a*x+b*y)*(c*u+d*v)-(c*x+d*y)*(a*u+b*v)
      = (a*d-b*c)*(x*v-y*u) := by ring

theorem groupedLaw {I : Type} [Fintype I] (sign x y u v : I → ℂ) (a b c d : ℂ) :
    (∑ i, sign i*((a*x i+b*y i)*(c*u i+d*v i)-
        (c*x i+d*y i)*(a*u i+b*v i))) =
    (a*d-b*c)*∑ i, sign i*(x i*v i-y i*u i) := by
  rw [mul_sum]
  refine sum_congr rfl fun i _ => ?_
  rw [localLaw]
  ring

/-- A sign-reversing symmetry with eigenvalue 1 or -1 forces zero spin. -/
theorem odd (q z : ℂ) (eigen : z^2 = 1) (flip : z^2*q = -q) : q = 0 := by
  rw [eigen, one_mul] at flip
  have h : (2 : ℂ)*q = 0 := by linear_combination flip
  exact (mul_eq_zero.mp h).resolve_left (by norm_num)

/-- In the orthonormal product Bell basis, the spin form is a signed
sum of squares. The term t is the target coefficient. -/
theorem overlap {I : Type} [Fintype I] (t : ℂ) (s u : I → ℂ)
    (unit : ∀ i, ‖s i‖ = 1) (zero : t^2 + ∑ i, s i*(u i)^2 = 0) :
    2*‖t‖^2 ≤ ‖t‖^2 + ∑ i, ‖u i‖^2 := by
  have eq : t^2 = -(∑ i, s i*(u i)^2) := eq_neg_of_add_eq_zero_left zero
  have h : ‖t‖^2 ≤ ∑ i, ‖u i‖^2 := by
    rw [← norm_pow, eq, norm_neg]
    apply le_trans (norm_sum_le _ _)
    apply le_of_eq
    refine sum_congr rfl fun i _ => ?_
    rw [norm_mul, unit, one_mul, norm_pow]
  linarith

/-- Two nonnegative test expectations. The input is the Gram estimate
for their combined operator, with s bounding the off-diagonal norm. -/
theorem auditBound {x y s : ℝ} (s0 : 0 ≤ s)
    (h : (x^2+y^2)^2 ≤ x^2+y^2+2*s*x*y) :
    x^2+y^2 ≤ 1+s := by
  have h1 : (x^2+y^2)^2 ≤ (1+s)*(x^2+y^2) := by
    nlinarith [mul_nonneg s0 (sq_nonneg (x-y))]
  by_contra! gt
  have hn : 0 < x^2+y^2 := by linarith
  nlinarith [mul_lt_mul_of_pos_right gt hn]

/-- Seven unbiased parity signs force a uniform distribution on the
three-bit projection, regardless of all other key coordinates. -/
theorem threeBits (a b c d e f g h : ℝ)
    (sum : a+b+c+d+e+f+g+h = 1)
    (s1 : a-b+c-d+e-f+g-h = 0)
    (s2 : a+b-c-d+e+f-g-h = 0)
    (s3 : a-b-c+d+e-f-g+h = 0)
    (s4 : a+b+c+d-e-f-g-h = 0)
    (s5 : a-b+c-d-e+f-g+h = 0)
    (s6 : a+b-c-d-e-f+g+h = 0)
    (s7 : a-b-c+d-e+f+g-h = 0) :
    a = 1/8 ∧ b = 1/8 ∧ c = 1/8 ∧ d = 1/8 ∧
    e = 1/8 ∧ f = 1/8 ∧ g = 1/8 ∧ h = 1/8 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

#print axioms groupedLaw
#print axioms odd
#print axioms overlap
#print axioms auditBound
#print axioms threeBits
end RingAudit
