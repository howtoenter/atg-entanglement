import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Scalar parts of the optimal qubit protocol for the three stages.
The variational reduction, product instruments and matrix estimates are
proved separately in the paper. -/
noncomputable section
namespace ParityNorm

def tri (a b c : ℝ) := (a+b)*(a+c)*(b+c)
def delta (a b c d : ℝ) := tri b c d * ((a+b)*(a+c)*(a+d))
def ss (a b c d : ℝ) :=
  a^2*tri b c d + b^2*tri a c d + c^2*tri a b d + d^2*tri a b c
def rem (a b c : ℝ) := a*(b-c)^2 + b*(c-a)^2 + c*(a-b)^2

/-- Polynomial identity used after clearing all six pair sums. -/
theorem identity (a b c d : ℝ) :
    4*(a+b+c+d)*ss a b c d - 7*delta a b c d =
      a^3*rem b c d + b^3*rem a c d + c^3*rem a b d + d^3*rem a b c
        + 4*(a*b*c*d)*(a*b+a*c+a*d+b*c+b*d+c*d)
        + 10*((a*b*c)^2 + (a*b*d)^2 + (a*c*d)^2 + (b*c*d)^2) := by
  unfold ss delta tri rem
  ring

theorem interior {a b c d m t : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hc : 0 ≤ c) (hd : 0 ≤ d) (hm : 0 ≤ m)
    (one : a+b+c+d = 1) (pos : 0 < delta a b c d)
    (traceEq : t * delta a b c d = m * ss a b c d) :
    7*m ≤ 4*t := by
  have e : 0 ≤ 4*ss a b c d - 7*delta a b c d := by
    have h := identity a b c d
    rw [one, mul_one] at h
    rw [h]
    unfold rem
    positivity
  apply le_of_mul_le_mul_right _ pos
  linarith only [traceEq, mul_nonneg hm e]

theorem quadratic {z w : ℝ} (hz0 : 0 ≤ z) (hz : z ≤ 1) :
    1-(1-z^2)*w^2 + 2*w*(1-w)*(1+z) ≤ 4/(3-z) := by
  rw [le_div_iff₀ (by linarith : (0:ℝ) < 3-z)]
  have h := mul_nonneg (show (0:ℝ) ≤ 1+z by linarith) (sq_nonneg ((3-z)*w-1))
  linarith only [h]

theorem optimize {z : ℝ} (hz : z ≤ 1) :
    1-z^2 + 4/(3-z) ≤ 6*Real.sqrt 3-8 := by
  have r := Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 3)
  have h : 1 ≤ Real.sqrt 3 := by nlinarith [Real.sqrt_nonneg 3]
  have a : 0 ≤ (z-(2-Real.sqrt 3))^2 * (2*Real.sqrt 3-1-z) :=
    mul_nonneg (sq_nonneg _) (by linarith)
  have eq :
      (6*Real.sqrt 3 - 8 - (1-z^2))*(3-z)-4 =
      (z-(2-Real.sqrt 3))^2 * (2*Real.sqrt 3-1-z) := by
    linear_combination (9 - 2*Real.sqrt 3 - 3*z) * r
  rw [← le_sub_iff_add_le', div_le_iff₀ (by linarith : (0:ℝ) < 3-z)]
  linarith only [eq,a]

theorem bound {z w u v : ℝ} (hz0 : 0 ≤ z) (hz : z ≤ 1)
    (two : 7*(u+v) ≤ 16 ∨
        (u ≤ 1-z^2 ∧ v ≤ 1-(1-z^2)*w^2 + 2*w*(1-w)*(1+z))) :
    u+v ≤ 6*Real.sqrt 3-8 := by
  rcases two with h | ⟨a,b⟩
  · have r := Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 3)
    have a : 12/7 ≤ Real.sqrt 3 := by nlinarith [Real.sqrt_nonneg 3]
    linarith
  · linarith only [a, b, quadratic (w := w) hz0 hz, optimize hz]

#print axioms identity
#print axioms interior
#print axioms quadratic
#print axioms optimize
#print axioms bound
end ParityNorm
