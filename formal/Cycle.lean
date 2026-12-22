import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! Scalar geometry and communication tail in the 12-level GHZ conversion.
The stabilizer classification, extraction of the two coordinates and the
argument with all public prefixes remain external. -/
open Finset
noncomputable section
namespace Cycle

theorem count {k l : ℕ} (hk : k ≤ 3) (hl : l ≤ 3) :
    (k+2*l)%5 = 2 ↔
    (k = 0 ∧ l = 1) ∨ (k = 2 ∧ l = 0) ∨
    (k = 3 ∧ l = 2) ∨ (k = 1 ∧ l = 3) := by
  have h : l = 0 ∨ l = 1 ∨ l = 2 ∨ l = 3 := by omega
  rcases h with rfl | rfl | rfl | rfl <;> omega

theorem unique {a b c : ℕ} (hb : b ≤ 3) (hc : c ≤ 3)
    (h : ((a+2*b)%5 = 2 ∧ (a+2*c)%5 = 2) ∨
         ((b+2*a)%5 = 2 ∧ (c+2*a)%5 = 2)) : b = c := by
  omega

theorem ratio {r : ℝ} (hr : 0 < r) :
    r + 1/r - 2 = (r-1)^2/r := by
  field_simp
  ring

/-- Two linear constraints from a flat vector in the span of two
phase vectors. The two directions are linearly independent. -/
theorem flat {x y a b c d : ℝ} (h : a*d-b*c ≠ 0)
    (p : a*x+b*y = 0) (q : c*x+d*y = 0) : x = 0 ∧ y = 0 := by
  have u : (a*d-b*c)*x = d*(a*x+b*y)-b*(c*x+d*y) := by ring
  have v : (a*d-b*c)*y = a*(c*x+d*y)-c*(a*x+b*y) := by ring
  rw [p,q] at u v
  constructor
  · exact (mul_eq_zero.mp (show (a*d-b*c)*x = 0 by simpa using u)).resolve_left h
  · exact (mul_eq_zero.mp (show (a*d-b*c)*y = 0 by simpa using v)).resolve_left h

def tent (x : ℝ) := min 1 (min x (3-x))
def pot (x y : ℝ) := min (tent x) (tent y)

def region (x y : ℝ) : Prop :=
  0 ≤ x ∧ x ≤ 3 ∧ 0 ≤ y ∧ y ≤ 3 ∧
  (x < 1 → y = 1) ∧ (2 < x → y = 2) ∧
  (y < 1 → x = 2) ∧ (2 < y → x = 1)

theorem rotate {x y : ℝ} (h : region x y) : region y (3-x) := by
  obtain ⟨a,b,c,d,e,f,g,j⟩ := h
  refine ⟨c,d,by linarith,by linarith,?_,?_,?_,?_⟩
  · intro hy; linarith [g hy]
  · intro hy; linarith [j hy]
  · intro hx; exact f (by linarith)
  · intro hx; exact e (by linarith)

theorem invariant (x y : ℝ) : pot y (3-x) = pot x y := by
  have h : tent (3-x) = tent x := by
    unfold tent
    rw [show 3-(3-x)=x by ring, min_comm (3-x) x]
  unfold pot
  rw [h,min_comm]

theorem center : pot 1 1 = 1 := by
  unfold pot tent
  norm_num

theorem line (y : ℝ) : ∃ a b : ℝ, ∀ x, region x y →
    pot x y ≤ a*x+b ∧ a*x+b ≤ 2*pot x y := by
  by_cases hy : y = 1
  · subst y
    refine ⟨1,0,?_⟩
    intro x h
    have le : x ≤ 2 := le_of_not_gt fun e => by linarith [h.2.2.2.2.2.1 e]
    have lo := h.1
    constructor
    · simpa only [one_mul,add_zero] using (min_le_left (tent x) (tent 1)).trans
        ((min_le_right 1 (min x (3-x))).trans (min_le_left x (3-x)))
    · have u : x/2 ≤ pot x 1 := by
        simp only [pot,tent,le_min_iff]
        exact ⟨⟨by linarith,by linarith,by linarith⟩,by linarith,by linarith,by linarith⟩
      linarith
  by_cases hy' : y = 2
  · subst y
    refine ⟨-1,3,?_⟩
    intro x h
    have ge : 1 ≤ x := le_of_not_gt fun e => by linarith [h.2.2.2.2.1 e]
    have hi := h.2.1
    constructor
    · have u : pot x 2 ≤ 3-x :=
        (min_le_left (tent x) (tent 2)).trans
          ((min_le_right 1 (min x (3-x))).trans (min_le_right x (3-x)))
      linarith
    · have u : (3-x)/2 ≤ pot x 2 := by
        simp only [pot,tent,le_min_iff]
        exact ⟨⟨by linarith,by linarith,by linarith⟩,by linarith,by linarith,by linarith⟩
      linarith
  refine ⟨0,tent y,?_⟩
  intro x h
  have le : x ≤ 2 := le_of_not_gt fun e => hy' (h.2.2.2.2.2.1 e)
  have ge : 1 ≤ x := le_of_not_gt fun e => hy (h.2.2.2.2.1 e)
  have u : 1 ≤ tent x := le_min le_rfl (le_min ge (by linarith))
  have v : tent y ≤ 1 := min_le_left _ _
  have w : 0 ≤ tent y := le_min (by norm_num)
      (le_min h.2.2.1 (by linarith [h.2.2.2.1]))
  rw [pot,min_eq_right (v.trans u)]
  constructor <;> linarith

variable {ι : Type} [Fintype ι]

theorem split (x y : ℝ) (u p : ι → ℝ) (h : region x y)
    (hc : ∀ i, region (u i) y)
    (hp : ∀ i, 0 ≤ p i) (hs : ∑ i, p i = 1)
    (hx : ∑ i, p i*u i = x) :
    pot x y ≤ 2 * ∑ i, p i*pot (u i) y := by
  obtain ⟨a,b,ab⟩ := line y
  have key : ∑ i, p i*(a*u i+b) = a*x+b := by
    simp_rw [mul_add, mul_left_comm (p _) a]
    rw [sum_add_distrib, ← mul_sum, ← sum_mul, hs, hx, one_mul]
  refine (ab x h).1.trans ?_
  rw [← key, mul_sum]
  apply sum_le_sum
  intro i _
  rw [mul_left_comm]
  exact mul_le_mul_of_nonneg_left (ab _ (hc i)).2 (hp i)

theorem vertical (x y : ℝ) (u p : ι → ℝ) (h : region x y)
    (hc : ∀ i, region x (u i))
    (hp : ∀ i, 0 ≤ p i) (hs : ∑ i, p i = 1)
    (hy : ∑ i, p i*u i = y) :
    pot x y ≤ 2 * ∑ i, p i*pot x (u i) := by
  have t := split y (3-x) u p (rotate h) (fun i => rotate (hc i)) hp hs hy
  simp_rw [invariant] at t
  exact t

/-- e n is expected potential after n broadcasts. When a transcript
can finish on the next broadcast its current potential is already zero. -/
theorem tail (e t : ℕ → ℝ) (start : e 0 = 1)
    (step : ∀ n, e n ≤ 2*e (n+1)) (early : ∀ n, e n ≤ t (n+1)) (n : ℕ) :
    (1/2:ℝ)^n ≤ t (n+1) := by
  suffices h : (1/2:ℝ)^n ≤ e n from h.trans (early n)
  induction n with
  | zero => simp [start]
  | succ j ih => rw [pow_succ]; linarith [step j]

#print axioms count
#print axioms unique
#print axioms ratio
#print axioms flat
#print axioms rotate
#print axioms invariant
#print axioms center
#print axioms line
#print axioms split
#print axioms vertical
#print axioms tail
end Cycle
