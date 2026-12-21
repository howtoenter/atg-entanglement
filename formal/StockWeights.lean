import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! The scalar two-permutation bound for the three-source example.
Local changes of basis, matrix contractions and their physical interpretation
are outside this file. Strictly positive variables suffice by approximation. -/
noncomputable section
namespace StockWeights

def den (k x y : ℝ) := 1 + x*y + k*(x+y)
def low (k x y : ℝ) := 1 / den k x y
def high (k x y : ℝ) := x*y / den k x y

theorem coefficient :
    let k := (Real.sqrt 6 - Real.sqrt 2)/4
    0 < k ∧ k ≤ 1 ∧ 1-4*k^2 = 2*Real.sqrt 2*k := by
  have a := Real.sq_sqrt (show (0:ℝ) ≤ 6 by norm_num)
  have b := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  dsimp
  refine ⟨?_,?_,?_⟩
  · nlinarith [Real.sqrt_nonneg 6, Real.sqrt_nonneg 2]
  · nlinarith [Real.sqrt_nonneg 2]
  · nlinarith

variable {k x y : ℝ}

theorem den_pos (hk : 0 < k) (hx : 0 < x) (hy : 0 < y) : 0 < den k x y := by
  unfold den
  positivity

theorem aligned (hk : 0 < k) (hx : 0 < x) (hy : 0 < y) :
    high k x y + low k x y ≤ 1 := by
  unfold high low
  rw [← add_div, div_le_iff₀ (den_pos hk hx hy)]
  unfold den
  linarith [mul_pos hk (add_pos hx hy)]

/-- Clearing the three denominators leaves a polynomial increasing
in the sum of the two odds at fixed product. -/
theorem zeroEnd (hk : 0 < k) (hc : 1-4*k^2 = 2*Real.sqrt 2*k)
    (hx : 0 < x) (hy : 0 < y) :
    high k x y + 1/(1+k*x) + 1/(1+k*y) ≤ 2 := by
  let z := Real.sqrt (x*y)
  have hz : 0 ≤ z := Real.sqrt_nonneg _
  have hp : z^2 = x*y := Real.sq_sqrt (mul_pos hx hy).le
  have hd : 0 ≤ x+y-2*z := by
    nlinarith [sq_nonneg (x-y)]
  have hr := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have h : 2*k + (4*k^2-1)*z + k*z^2 = k*(z-Real.sqrt 2)^2 := by
    linear_combination -z * hc - k * hr
  have main : 0 ≤ z*(1+k*z)*(2*k+(4*k^2-1)*z+k*z^2) := by
    rw [h]
    positivity
  have extra : 0 ≤ k*(x+y-2*z)*(1 + k*(x+y+2*z) + 2*k^2*z^2) := by
    positivity
  have eq :
      2*den k x y*(1+k*x)*(1+k*y) - x*y*(1+k*x)*(1+k*y)
        - den k x y*(2+k*(x+y)) =
      z*(1+k*z)*(2*k+(4*k^2-1)*z+k*z^2) +
      k*(x+y-2*z)*(1+k*(x+y+2*z)+2*k^2*z^2) := by
    unfold den
    linear_combination (1 - 2*k^2 - k^2*(x*y+z^2) - 2*k^3*(x+y)) * hp
  have h1 := den_pos hk hx hy
  unfold high
  field_simp
  linarith only [eq, main, extra]

theorem infEnd (hk : 0 < k) (hc : 1-4*k^2 = 2*Real.sqrt 2*k)
    (hx : 0 < x) (hy : 0 < y) :
    low k x y + x/(x+k) + y/(y+k) ≤ 2 := by
  have h := zeroEnd hk hc (inv_pos.mpr hx) (inv_pos.mpr hy)
  have h1 : high k (x⁻¹) (y⁻¹) = low k x y := by
    unfold high low den
    field_simp
    ring
  have h2 : 1/(1+k*x⁻¹) = x/(x+k) := by field_simp
  have h3 : 1/(1+k*y⁻¹) = y/(y+k) := by field_simp
  rw [h1,h2,h3] at h
  exact h

theorem endpoint (hk : 0 < k) (hk1 : k ≤ 1) {u v w : ℝ}
    (hu : 0 < u) (hv : 0 < v) (hw : 0 < w) (hvw : v ≤ w) :
    high k u v + low k u w ≤ max (v/(v+k)) (1/(1+k*w)) := by
  have g1 := den_pos hk hu hv
  have g2 := den_pos hk hu hw
  have h : u*(v+k) / den k u v + (1+k*w) / den k u w ≤ 1 := by
    have z : 0 ≤ u*(w-v)*(1-k)*(1+k) := by
      have a := sub_nonneg.mpr hvw
      have b := sub_nonneg.mpr hk1
      positivity
    field_simp
    unfold den
    linarith only [z]
  let m := max (v/(v+k)) (1/(1+k*w))
  have hm : 0 ≤ m := le_trans (by positivity : 0 ≤ v/(v+k)) (le_max_left _ _)
  calc
    _ = (v/(v+k))*(u*(v+k)/den k u v) + (1/(1+k*w))*((1+k*w)/den k u w) := by
      unfold high low
      field_simp
    _ ≤ m*(u*(v+k)/den k u v) + m*((1+k*w)/den k u w) :=
      add_le_add (mul_le_mul_of_nonneg_right (le_max_left _ _) (by positivity))
        (mul_le_mul_of_nonneg_right (le_max_right _ _) (by positivity))
    _ ≤ m := by rw [← mul_add]; exact mul_le_of_le_one_right hm h

/-- Order the columns so that y ≥ v. Simultaneously exchange
the two rows if necessary. -/
theorem crossed (hk : 0 < k) (hk1 : k ≤ 1) (hc : 1-4*k^2 = 2*Real.sqrt 2*k)
    {u v : ℝ} (hx : 0 < x) (hy : 0 < y) (hu : 0 < u) (hv : 0 < v) (hvy : v ≤ y) :
    high k x y + high k u v + low k x v + low k u y ≤ 2 := by
  have e := endpoint hk hk1 hu hv hy hvy
  rcases max_choice (v/(v+k)) (1/(1+k*y)) with h | h
  · rw [h] at e
    have a : high k x y ≤ x/(x+k) := by
      have t := den_pos hk hx hy
      unfold high
      field_simp
      unfold den
      linarith [mul_pos hk hx]
    linarith only [e, a, infEnd hk hc hx hv]
  · rw [h] at e
    have a : low k x v ≤ 1/(1+k*x) := by
      have t := den_pos hk hx hv
      unfold low
      field_simp
      unfold den
      linarith [mul_pos hx hv, mul_pos hk hv]
    linarith only [e, a, zeroEnd hk hc hx hy]

#print axioms coefficient
#print axioms aligned
#print axioms zeroEnd
#print axioms infEnd
#print axioms endpoint
#print axioms crossed
end StockWeights
