import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Pointwise bounds for the change of probability law in accuracy.pdf.
A vertical move is a horizontal one in the coordinates (y,3-x). -/
noncomputable section
namespace TiltGeometry

def arm (x y : ℝ) : ℝ := max 0 (1-x) * |y-1|
def tent (x : ℝ) : ℝ := max 0 (min 1 (min x (3-x)))
def score (x y : ℝ) : ℝ :=
  if |y-1| ≤ 1/8 then max 0 x else
  if |y-2| ≤ 1/8 then max 0 (3-x) else 1

def valid (x y d : ℝ) : Prop :=
  (x < 1-d → |y-1| ≤ d) ∧ (2+d < x → |y-2| ≤ d)

theorem charge (x y d : ℝ) (hd : 0 ≤ d) (fail : ¬ valid x y d) :
    d^2 ≤ arm x y ∨ d^2 ≤ arm (3-x) (3-y) := by
  unfold valid at fail
  by_cases h : x < 1-d → |y-1| ≤ d
  · have k : ¬ (2+d < x → |y-2| ≤ d) := fun z => fail ⟨h,z⟩
    push Not at k
    right
    unfold arm
    rw [show 3-y-1 = -(y-2) by ring, abs_neg, sq]
    exact mul_le_mul (le_max_of_le_right (by linarith [k.1])) k.2.le hd (le_max_left _ _)
  · push Not at h
    left
    unfold arm
    rw [sq]
    exact mul_le_mul (le_max_of_le_right (by linarith [h.1])) h.2.le hd (le_max_left _ _)

theorem flip (x : ℝ) : tent (3-x) = tent x := by
  unfold tent
  rw [show 3-(3-x)=x by ring, min_comm (3-x)]

theorem half (x : ℝ) (h : 1/2 ≤ x) (hh : x ≤ 5/2) : 1/2 ≤ tent x := by
  exact le_max_of_le_right (le_min (by norm_num) (le_min h (by linarith)))

theorem slope (x d : ℝ) (hd : 0 ≤ d) (hl : d ≤ 1/8)
    (h : x ≤ 2+d) : tent x ≤ max 0 x ∧ max 0 x ≤ (2+4*d)*tent x := by
  constructor
  · exact max_le_max le_rfl (min_le_of_right_le (min_le_left _ _))
  apply max_le
  · exact mul_nonneg (by linarith) (le_max_left _ _)
  by_cases hx : x < 0
  · exact hx.le.trans (mul_nonneg (by linarith) (le_max_left _ _))
  apply le_trans _ (mul_le_mul_of_nonneg_left
    (le_max_right 0 (min 1 (min x (3-x)))) (by linarith : 0 ≤ 2+4*d))
  by_cases hx1 : x ≤ 1
  · rw [min_eq_left (show x ≤ 3-x by linarith), min_eq_right hx1]
    nlinarith
  by_cases hx2 : x ≤ 2
  · rw [min_eq_left (show 1 ≤ min x (3-x) by apply le_min <;> linarith)]
    linarith
  rw [min_eq_right (show 3-x ≤ x by linarith), min_eq_right (show 3-x ≤ 1 by linarith)]
  nlinarith only [h, hd, mul_le_mul_of_nonneg_left h hd, mul_le_mul_of_nonneg_left hl hd]

theorem comparison (x y d : ℝ) (hd : 0 ≤ d) (hl : d ≤ 1/8)
    (h : valid x y d) :
    tent x ≤ score x y ∧ score x y ≤ (2+4*d)*tent x := by
  unfold score
  split
  next hy =>
    apply slope x d hd hl
    by_contra! hx
    linarith [(abs_le.mp hy).2, (abs_le.mp (h.2 hx)).1]
  next hy =>
    split
    next hy' =>
      rw [← flip x]
      apply slope (3-x) d hd hl
      by_contra! hx
      linarith [(abs_le.mp hy').1, (abs_le.mp (h.1 (by linarith))).2]
    next hy' =>
      have a : 1-d ≤ x := le_of_not_gt fun a => hy ((h.1 a).trans hl)
      have b : x ≤ 2+d := le_of_not_gt fun b => hy' ((h.2 b).trans hl)
      exact ⟨max_le (by norm_num) (min_le_left _ _),
        (by
          have u := half x (by linarith) (by linarith)
          nlinarith [mul_nonneg hd (show 0 ≤ tent x from le_max_left _ _)])⟩

theorem deep (x y d : ℝ) (hl : d ≤ 1/8) (h : valid x y d)
    (hx : tent x < 1/2) :
    score x y = tent x ∧ score y (3-x) = 1 ∧ 1/2 ≤ tent y := by
  have a : x < 1/2 ∨ 5/2 < x := by
    by_cases u : x < 1/2
    · exact Or.inl u
    right
    exact lt_of_not_ge (fun k => not_le.mpr hx (half x (le_of_not_gt u) k))
  have b : score y (3-x) = 1 := by
    unfold score
    rw [if_neg, if_neg]
    all_goals
      intro c
      obtain ⟨cl,cr⟩ := abs_le.mp c
      rcases a with a|a <;> linarith
  rcases a with a|a
  · have c := (h.1 (by linarith)).trans hl
    obtain ⟨cl,cr⟩ := abs_le.mp c
    refine ⟨?_,b,half y (by linarith) (by linarith)⟩
    unfold score tent
    rw [if_pos c, min_eq_left (show x ≤ 3-x by linarith),
        min_eq_right (show x ≤ 1 by linarith)]
  · have c := (h.2 (by linarith)).trans hl
    obtain ⟨cl,cr⟩ := abs_le.mp c
    refine ⟨?_,b,half y (by linarith) (by linarith)⟩
    unfold score tent
    rw [if_neg, if_pos c, min_eq_right (show 3-x ≤ x by linarith),
        min_eq_right (show 3-x ≤ 1 by linarith)]
    intro k
    linarith [(abs_le.mp k).2]

#print axioms charge
#print axioms flip
#print axioms slope
#print axioms comparison
#print axioms deep
end TiltGeometry
