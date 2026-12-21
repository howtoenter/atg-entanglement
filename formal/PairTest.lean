import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Sec. S9 of paper/blocks.pdf. Scalar composition of binary tests.
The local quantum verification effects, product measurement and
correlation-rank comparison are external inputs.
-/
open Finset
noncomputable section
namespace PairTest

/-- A number in [-r,1] is a legitimate debiased score when 0 ≤ r ≤ 1. -/
theorem interval (r x y : ℝ) (hr : 0 ≤ r) (hu : r ≤ 1)
    (hx : -r ≤ x ∧ x ≤ 1) (hy : -r ≤ y ∧ y ≤ 1) :
    -r ≤ x*y ∧ x*y ≤ 1 := by
  rcases le_total 0 x with h | h
  · constructor
    · nlinarith [mul_le_mul_of_nonneg_left hy.1 h, mul_le_mul_of_nonneg_right hx.2 hr]
    · nlinarith [mul_le_mul_of_nonneg_left hy.2 h]
  · have h' : -1 ≤ x := by linarith
    constructor
    · nlinarith [mul_le_mul_of_nonpos_left hy.2 h]
    · nlinarith [mul_le_mul_of_nonpos_left hy.1 h, mul_le_mul_of_nonneg_right h' hr]

variable {I : Type}

theorem productInterval (s : Finset I) (x : I → ℝ) (r : ℝ) (hr : 0 ≤ r) (hu : r ≤ 1)
    (entries : ∀ i, -r ≤ x i ∧ x i ≤ 1) :
    -r ≤ ∏ i ∈ s, x i ∧ ∏ i ∈ s, x i ≤ 1 := by
  classical
  induction s using Finset.induction_on with
  | empty => simp only [prod_empty]; constructor <;> linarith
  | @insert a s ha ih =>
    rw [prod_insert ha]
    exact interval r _ _ hr hu (entries a) ih

theorem valid (r z : ℝ) (hr : 0 ≤ r) (hz : -r ≤ z ∧ z ≤ 1) :
    0 ≤ (r+z)/(1+r) ∧ (r+z)/(1+r) ≤ 1 := by
  have h : 0 < 1+r := by linarith
  constructor
  · exact div_nonneg (by linarith) h.le
  · exact (div_le_iff₀ h).mpr (by linarith)

/-- A single homogeneous test maps to the ideal projector in expectation. -/
theorem unbias (pass fidelity r : ℝ) (h : (1+r)*pass = r+fidelity) :
    pass - r*(1-pass) = fidelity := by linarith

/-- After the product step the global score has the desired ceiling. -/
theorem accept (r p f p₀ : ℝ) (hr : 0 ≤ r) (hp : p ≤ 1) (hf : f ≤ p₀) :
    (r*p+f)/(1+r) ≤ (r+p₀)/(1+r) := by
  apply div_le_div_of_nonneg_right _ (by linarith)
  linarith [mul_le_mul_of_nonneg_left hp hr]

/-- Convert the rank estimate into the number of settings. -/
theorem settings (s : Finset I) (d : I → ℝ) (m : ℝ)
    (hd : ∀ i, 1 < d i)
    (rank : ∏ i ∈ s, (d i ^ 2-1) ≤ m * ∏ i ∈ s, (d i-1)) :
    ∏ i ∈ s, (d i+1) ≤ m := by
  have hp : 0 < ∏ i ∈ s, (d i-1) := prod_pos fun i _ => sub_pos.mpr (hd i)
  apply le_of_mul_le_mul_right _ hp
  rw [← prod_mul_distrib]
  refine le_trans (le_of_eq ?_) rank
  exact prod_congr rfl fun i _ => by ring

#print axioms interval
#print axioms productInterval
#print axioms valid
#print axioms unbias
#print axioms accept
#print axioms settings
end PairTest
