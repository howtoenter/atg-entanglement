import Mathlib.Data.Real.Sqrt
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.Real
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Scalar checks for the complete separable bound. The spectral reduction,
coefficient certificate and matrix equality classification are external. -/
noncomputable section
namespace StockResultant

def poly (D n m p q : ℝ) :=
  let A := 4*D-n-p
  let B := 4*D-2*p+q-m
  D*B^2-n*A*B+m*A^2

theorem factor (D a b x y : ℝ) :
    poly D (D*(a+b)) (D*a*b) (D*(x+y)) (D*x*y) =
      D^3*(2-a-x)*(2-a-y)*(2-b-x)*(2-b-y) := by
  unfold poly
  ring

theorem no_cross {a b x y d : ℝ → ℝ}
    (h : ContinuousOn (fun t => a t + x t) (Set.Icc 0 1))
    (h₀ : a 0 + x 0 < 2)
    (hp : ∀ t ∈ Set.Icc (0:ℝ) 1,
      0 < poly (d t) (d t*(a t+b t)) (d t*a t*b t)
        (d t*(x t+y t)) (d t*x t*y t)) :
    a 1 + x 1 < 2 := by
  by_contra! h₁
  obtain ⟨t, ht, he⟩ := intermediate_value_Icc (show (0:ℝ) ≤ 1 by norm_num) h
    (show 2 ∈ Set.Icc (a 0+x 0) (a 1+x 1) from ⟨h₀.le, h₁⟩)
  change a t + x t = 2 at he
  have hz := hp t ht
  rw [factor, show 2-a t-x t = 0 by linarith] at hz
  simp at hz

theorem parameter {t : ℝ} (ht : 0 < t) (he : 3*t^4-9*t^2-2 = 0) :
    let c := t/(6*t^2+2)
    384*c^4 + 138*c^2 = 1 ∧ (1+3*c)/2 = 1/2+(3*t^2-2)/(8*t*(1+t^2)) := by
  dsimp
  constructor
  · field_simp
    linear_combination (-8*(54*t^4+27*t^2-1))*he
  · field_simp
    linear_combination -4*he

theorem radical {r a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hp : r^2 = a*b) :
    2*|r| ≤ a+b := by
  nlinarith only [sq_abs r, hp, sq_nonneg (a-b), abs_nonneg r, ha, hb]

theorem angular {u v w z q : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v)
    (hw : 0 ≤ w) (hz : 0 ≤ z) (hwz : w*z = 4) (hq : q^2 = u*v) :
    4*|q| ≤ w*u+z*v := by
  have h : (2*q)^2 = w*u*(z*v) := by
    rw [mul_pow, hq]
    linear_combination -u*v*hwz
  have e := radical (mul_nonneg hw hu) (mul_nonneg hz hv) h
  rw [abs_mul, abs_of_pos (show (0:ℝ) < 2 by norm_num)] at e
  linarith

/-- Strictness in the last step of the four-vertex argument. -/
theorem least_zero {z w B K b c e : ℝ}
    (he : e ≤ 3+6*z-z^2) (hB : b^2+3*w^2 ≤ B)
    (hK : 6*(1/b+b) ≤ K) (hc : 0 < c)
    (h : 6*(z-w^2) ≤ 2*b^2+12*c*(1/b+b)-3)
    (hte : 2*(B+c*K) = e) :
    z = 0 ∧ K = 6*(1/b+b) := by
  have hk := mul_le_mul_of_nonneg_left hK hc.le
  have h1 : z = 0 := by nlinarith only [h, hk, hB, he, hte]
  refine ⟨h1, le_antisymm ?_ hK⟩
  apply le_of_mul_le_mul_left _ hc
  linarith only [h, hB, he, hte, sq_nonneg z]

#print axioms factor
#print axioms no_cross
#print axioms parameter
#print axioms radical
#print axioms angular
#print axioms least_zero
end StockResultant
