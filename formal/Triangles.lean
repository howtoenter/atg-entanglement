import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Scalar part of the four-vertex inequality.
The edge identification, AM-GM on triangle families, simultaneous
diagonalization and the operator application are separate arguments. -/
noncomputable section
namespace Triangles

def excess (x y r z : ℝ) := (x+y+r+z)^2 - 2*(x^2+y^2+r^2+z^2)

theorem equalize {x y r z s : ℝ}
    (hx : r ≤ x) (hy : r ≤ y) (hz : z ≤ r) (hr : r ≤ s)
    (hp : x*y = s^2) (hxy : 0 ≤ x+y) :
    excess x y r z ≤ excess s s r z := by
  have h : 2*s ≤ x+y := by nlinarith [sq_nonneg (x-y)]
  have p := mul_nonneg (show 0 ≤ x+y-2*s by linarith)
    (show 0 ≤ x+y+2*s-2*(r+z) by linarith)
  unfold excess
  nlinarith only [p, hp]

theorem smooth {r z s : ℝ} (hs : 1 ≤ s) (hz : z ≤ r) (hr : s^2*r = 1) :
    excess s s r z ≤ 3+6*z-z^2 := by
  have hsr : s^2*z ≤ 1 := (mul_le_mul_of_nonneg_left hz (sq_nonneg s)).trans_eq hr
  have h : 0 ≤ 3*s^2+2*s+1-2*z*s^2*(2*s+1) := by
    nlinarith only [mul_nonneg (sub_nonneg.mpr hs) (show 0 ≤ 3*s+1 by linarith),
      mul_nonneg (sub_nonneg.mpr hsr) (show 0 ≤ 4*s+2 by linarith)]
  have e : s^4 * (3+6*z-z^2-excess s s r z) =
      (s-1)^2 * (3*s^2+2*s+1-2*z*s^2*(2*s+1)) := by
    unfold excess
    linear_combination (s^2*r+1-4*s^3-2*z*s^2) * hr
  have hs0 : 0 < s := by linarith
  apply sub_nonneg.mp
  apply nonneg_of_mul_nonneg_right _ (show 0 < s^4 by positivity)
  rw [e]
  exact mul_nonneg (sq_nonneg _) h

def cost (b c : ℝ) := 2*b^2+12*c*(1/b+b)-3

theorem parameter :
    let t := Real.sqrt ((9+Real.sqrt 105)/6)
    3 ≤ t^2 ∧ 0 < t ∧ 3*t^4-9*t^2-2 = 0 := by
  have q := Real.sq_sqrt (show (0:ℝ) ≤ 105 by norm_num)
  have a : 9 ≤ Real.sqrt 105 := by nlinarith [Real.sqrt_nonneg 105]
  dsimp
  rw [show Real.sqrt ((9+Real.sqrt 105)/6)^4 =
        (Real.sqrt ((9+Real.sqrt 105)/6)^2)^2 by ring, Real.sq_sqrt (by positivity)]
  refine ⟨by linarith, by positivity, ?_⟩
  nlinarith

theorem factor {t b : ℝ} (ht : 0 < t) (hb : 0 < b) (he : 3*t^4-9*t^2-2 = 0) :
    let c := t/(6*t^2+2)
    b*cost b c = (b-1/t)^2*(2*b+12*c*t^2) := by
  dsimp [cost]
  field_simp
  linear_combination (-4*b^2*t + 2*b) * he

theorem lower {t : ℝ} (ht : 0 < t) (ht3 : 3 ≤ t^2) (he : 3*t^4-9*t^2-2 = 0) :
    2 ≤ 24*(t/(6*t^2+2)) := by
  field_simp
  nlinarith [sq_nonneg (6*t^2+2-12*t)]

theorem compensate {b c z w : ℝ} (hb : 0 < b) (hw : 0 ≤ w)
    (hz : z ≤ 1) (hp : b*w^3 = z) (hc : 2 ≤ 24*c) (h : 0 ≤ cost b c) :
    6*(z-w^2) ≤ cost b c := by
  by_cases a : z ≤ w^2
  · linarith
  have hw1 : w ≤ 1 := by nlinarith
  have h3 : w^3 ≤ w^2 := by nlinarith [mul_nonneg (sq_nonneg w) (sub_nonneg.mpr hw1)]
  have hb1 : 1 ≤ b := by nlinarith [mul_le_mul_of_nonneg_left h3 hb.le]
  have hw2 : w^2 ≤ 1 := by nlinarith
  have z1 : z-w^2 ≤ b-1 := by
    nlinarith only [hp, h3, mul_nonneg (sub_nonneg.mpr hb1)
      (sub_nonneg.mpr (h3.trans hw2))]
  have l : 2 ≤ 1/b+b := by
    field_simp
    nlinarith [sq_nonneg (b-1)]
  unfold cost
  nlinarith [mul_nonneg (show 0 ≤ c by linarith) (sub_nonneg.mpr l), sq_nonneg (2*b-3)]

/-- r is the third largest incoming product and z the least.
B bounds the outgoing contribution and K counts all mismatch terms. -/
theorem vertex {x y r z s b w t B K : ℝ}
    (hx : r ≤ x) (hy : r ≤ y) (hz : z ≤ r) (hz1 : z ≤ 1)
    (hxy : 0 ≤ x+y) (hp : x*y = s^2) (hs : 1 ≤ s) (hr : s^2*r = 1)
    (hb : 0 < b) (hw : 0 ≤ w) (hzp : b*w^3 = z)
    (hB : b^2+3*w^2 ≤ B) (hK : 6*(1/b+b) ≤ K)
    (ht : 0 < t) (ht3 : 3 ≤ t^2) (he : 3*t^4-9*t^2-2 = 0) :
    let c := t/(6*t^2+2)
    (x+y+r+z)^2 ≤ 2*(x^2+y^2+r^2+z^2+B+c*K) := by
  let c := t/(6*t^2+2)
  have hc : 0 < c := by dsimp [c]; positivity
  have h : 0 ≤ cost b c := by
    apply nonneg_of_mul_nonneg_right _ hb
    rw [show b*cost b c = (b-1/t)^2*(2*b+12*c*t^2) from factor ht hb he]
    positivity
  have a : r ≤ s := by
    have q : 1 ≤ s^2 := by nlinarith
    by_contra! f
    nlinarith [mul_nonneg (sub_nonneg.mpr q) (show 0 ≤ r by linarith)]
  have e := (equalize hx hy hz a hp hxy).trans (smooth hs hz hr)
  have u := compensate hb hw hz1 hzp (lower ht ht3 he) h
  change 6*(z-w^2) ≤ cost b c at u
  unfold cost at u
  unfold excess at e
  change (x+y+r+z)^2 ≤ 2*(x^2+y^2+r^2+z^2+B+c*K)
  linarith only [e, u, hB, mul_le_mul_of_nonneg_left hK hc.le, sq_nonneg z]

#print axioms equalize
#print axioms smooth
#print axioms parameter
#print axioms factor
#print axioms lower
#print axioms compensate
#print axioms vertex
end Triangles
