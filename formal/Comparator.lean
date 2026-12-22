import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Exact tests used by the comparison operators. These are scalar
statements. The singular values and local Gram arrays are external. -/
noncomputable section
namespace Comparator

theorem squares {a b : ℝ} (hb : 0 ≤ b) (h : a^2 ≤ b^2) : a ≤ b := by
  nlinarith

/-- Compare the nonnegative root at y to a supersolution at x.
Here c = e₂ - 2*sqrt(e₄) and h is the product of two symmetric sums. -/
theorem supersolution {x y p c r d h : ℝ}
    (hx : 0 < x) (hy : 0 ≤ y) (hp : 0 ≤ p) (hc : 0 ≤ c) (hr : 0 ≤ r) (hd : 0 ≤ d)
    (he : y^2 = c+2*h) (hv : h^2 = (p+2*y)*(r+2*y*d))
    (ha : 0 ≤ x^2-c) (hb : 4*(p+2*x)*(r+2*x*d) ≤ (x^2-c)^2) : y ≤ x := by
  by_contra! hxy
  have a : x*(p+2*y) ≤ y*(p+2*x) := by
    linarith only [mul_nonneg (sub_nonneg.mpr hxy.le) hp]
  have b : x*(r+2*y*d) ≤ y*(r+2*x*d) := by
    linarith only [mul_nonneg (sub_nonneg.mpr hxy.le) hr]
  have ab := mul_le_mul a b
    (mul_nonneg hx.le (by nlinarith [mul_nonneg hy hd]))
    (mul_nonneg hy (by linarith))
  have hh : 2*x*h ≤ y*(x^2-c) := by
    apply squares (mul_nonneg hy ha)
    calc
      (2*x*h)^2 = 4*(x*(p+2*y))*(x*(r+2*y*d)) := by
        rw [mul_pow,hv]
        ring
      _ ≤ 4*(y*(p+2*x))*(y*(r+2*x*d)) := by linarith only [ab]
      _ = y^2*(4*(p+2*x)*(r+2*x*d)) := by ring
      _ ≤ y^2*(x^2-c)^2 := mul_le_mul_of_nonneg_left hb (sq_nonneg y)
      _ = (y*(x^2-c))^2 := by ring
  have yy : 0 < y := hx.trans hxy
  linarith only [hh, congrArg (fun t : ℝ => x*t) he,
    mul_pos (mul_pos hx yy) (sub_pos.mpr hxy), mul_nonneg (sub_nonneg.mpr hxy.le) hc]

def p (a b c d : ℝ) := a^2+b^2+c^2+d^2
def q (a b c d : ℝ) :=
  (a*b)^2+(a*c)^2+(a*d)^2+(b*c)^2+(b*d)^2+(c*d)^2
def r (a b c d : ℝ) :=
  (a*b*c)^2+(a*b*d)^2+(a*c*d)^2+(b*c*d)^2
def pair (a b c d : ℝ) := a*b+a*c+a*d+b*c+b*d+c*d
def triple (a b c d : ℝ) := a*b*c+a*b*d+a*c*d+b*c*d

theorem symmetric (a b c d : ℝ) :
    6*a*b*c*d ≤ q a b c d ∧
    (a+b+c+d)^2 = p a b c d + 2*pair a b c d ∧
    (pair a b c d)^2 = (q a b c d-2*(a*b*c*d))+2*((a+b+c+d)*triple a b c d) ∧
    (triple a b c d)^2 = r a b c d+2*pair a b c d*(a*b*c*d) := by
  simp only [p,q,r,pair,triple]
  refine ⟨?_,?_,?_,?_⟩
  · nlinarith only [sq_nonneg (a*b-c*d),sq_nonneg (a*c-b*d),sq_nonneg (a*d-b*c)]
  all_goals ring

/-- The two squared tests imply a trace-norm bound in dimensions up to
four, padding the nonnegative singular values with zero as needed. -/
theorem nuclear {a b c d z : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d)
    (hz : p a b c d ≤ z)
    (hs : ((z-p a b c d)/2)^2 ≥ q a b c d-2*(a*b*c*d))
    (ht : 4*z*(r a b c d+(z-p a b c d)*(a*b*c*d)) ≤
       (((z-p a b c d)/2)^2-(q a b c d-2*(a*b*c*d)))^2) :
    (a+b+c+d)^2 ≤ z := by
  have hD := mul_nonneg (mul_nonneg (mul_nonneg ha hb) hc) hd
  have hP : 0 ≤ p a b c d := by unfold p; nlinarith
  have hR : 0 ≤ r a b c d := by unfold r; nlinarith
  have hY : 0 ≤ pair a b c d := by
    unfold pair
    nlinarith [mul_nonneg ha hb,mul_nonneg ha hc,mul_nonneg ha hd,
      mul_nonneg hb hc,mul_nonneg hb hd,mul_nonneg hc hd]
  obtain ⟨hQ, hsum, hpair, htriple⟩ := symmetric a b c d
  by_cases hzero : q a b c d = 0
  · have : pair a b c d = 0 := by
      unfold q at hzero
      unfold pair
      have eq : a*b = 0 ∧ a*c = 0 ∧ a*d = 0 ∧ b*c = 0 ∧ b*d = 0 ∧ c*d = 0 := by
        refine ⟨?_,?_,?_,?_,?_,?_⟩ <;> nlinarith only [hzero,sq_nonneg (a*b),
          sq_nonneg (a*c),sq_nonneg (a*d),sq_nonneg (b*c),sq_nonneg (b*d),sq_nonneg (c*d)]
      linarith
    linarith
  have hpos : 0 < q a b c d := lt_of_le_of_ne (by linarith only [hQ,hD]) (Ne.symm hzero)
  have hq : 0 < q a b c d-2*(a*b*c*d) := by linarith only [hpos,hQ]
  have hx : 0 < (z-p a b c d)/2 := by nlinarith
  have h := supersolution hx hY hP hq.le hR hD hpair
    (by rw [mul_pow,hsum,htriple]) (sub_nonneg.mpr hs)
    (by convert ht using 2 <;> ring)
  linarith

#print axioms supersolution
#print axioms symmetric
#print axioms nuclear
end Comparator
