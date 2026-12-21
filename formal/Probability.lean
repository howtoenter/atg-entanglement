import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum
open Finset
open scoped ComplexConjugate

/-!
A finite-dimensional probability versus fidelity converse.
Inputs are complex matrices with orthogonal columns of squared length N
and finite families of four local matrices (one quadruple per record).
Only the diagonal entries on |x x y y> of Kraus completeness are needed.
This file works directly with coefficients. No LOCC calculus is assumed.
-/

noncomputable section
namespace PairProbability

variable {I J L P R : Type} [Fintype I] [Fintype J] [Fintype L] [Fintype P] [Fintype R]

def mass (u : I → ℂ) : ℝ := ∑ i, ‖u i‖ ^ 2

lemma mass_nn (u : I → ℂ) : 0 ≤ mass u := sum_nonneg fun _ _ => sq_nonneg _

def pair (a b : I → ℂ) : ℂ := ∑ i, a i * b i

lemma pair_bound (a b : I → ℂ) : ‖pair a b‖ ^ 2 ≤ mass a * mass b := by
  have h : ‖pair a b‖ ≤ ∑ i, ‖a i‖ * ‖b i‖ := by
    simpa only [pair, norm_mul] using norm_sum_le univ (fun i => a i * b i)
  exact le_trans (pow_le_pow_left₀ (norm_nonneg _) h 2)
    (sum_mul_sq_le_sq_mul_sq univ (fun i => ‖a i‖) (fun i => ‖b i‖))

def action (W : I → J → ℂ) (v : J → ℂ) (x : I) : ℂ := ∑ y, W x y * v y

def Columns [DecidableEq I] (W : I → I → ℂ) : Prop :=
  ∀ j k, (∑ i, W i j * conj (W i k)) = if j = k then (Fintype.card I : ℂ) else 0

theorem orthogonal_mass [DecidableEq I] {W : I → I → ℂ} (hw : Columns W)
    (v : I → ℂ) : mass (action W v) = Fintype.card I * mass v := by
  apply Complex.ofReal_injective
  simp only [mass, action, Complex.ofReal_sum, Complex.ofReal_mul, Complex.ofReal_natCast,
    Complex.sq_norm, ← Complex.mul_conj]
  calc
    _ = ∑ i, ∑ j, ∑ k, (W i j * conj (W i k)) * (v j * conj (v k)) := by
      simp only [map_sum, map_mul, sum_mul]
      simp only [mul_sum]
      apply sum_congr rfl
      intro i _
      apply sum_congr rfl
      intro j _
      apply sum_congr rfl
      intro k _
      ac_rfl
    _ = ∑ j, ∑ k, (∑ i, W i j * conj (W i k)) * (v j * conj (v k)) := by
      rw [sum_comm]
      apply sum_congr rfl
      intro j _
      rw [sum_comm]
      simp only [sum_mul]
    _ = _ := by
      unfold Columns at hw
      simp [hw, ite_mul, mul_sum]

/-- This is the diagonal part of trace nonincrease. Inputs at each
    pair of parties have matching letters, one chosen column per site. -/
def Diagonal (A A' : L → I → P → ℂ) (B B' : L → J → R → ℂ) : Prop :=
  ∀ x y, ∑ l, (mass (A l x) * mass (A' l x)) * (mass (B l y) * mass (B' l y)) ≤ 1

def pulled (A A' : L → I → P → ℂ) (l : L) (x : I) := pair (A l x) (A' l x)

omit [Fintype I] [Fintype J] in
theorem diagonal_pair {A A' : L → I → P → ℂ} {B B' : L → J → R → ℂ}
    (h : Diagonal A A' B B') (x : I) (y : J) :
    ∑ l, ‖pulled A A' l x‖ ^ 2 * ‖pulled B B' l y‖ ^ 2 ≤ 1 := by
  apply le_trans _ (h x y)
  apply sum_le_sum
  intro l _
  exact mul_le_mul (pair_bound _ _) (pair_bound _ _) (sq_nonneg _)
    (mul_nonneg (mass_nn _) (mass_nn _))

theorem mass_products {A A' : L → I → P → ℂ} {B B' : L → J → R → ℂ}
    (h : Diagonal A A' B B') :
    ∑ l, mass (pulled A A' l) * mass (pulled B B' l) ≤
        (Fintype.card I : ℝ) * Fintype.card J := by
  calc
    _ = ∑ x, ∑ y, ∑ l, ‖pulled A A' l x‖ ^ 2 * ‖pulled B B' l y‖ ^ 2 := by
      simp only [mass, sum_mul]
      simp only [mul_sum]
      rw [sum_comm]
      apply sum_congr rfl
      intro x _
      rw [sum_comm]
    _ ≤ ∑ _ : I, ∑ _ : J, (1 : ℝ) :=
      sum_le_sum fun x _ => sum_le_sum fun y _ => diagonal_pair h x y
    _ = _ := by simp

def amplitude (W : I → I → ℂ) (A A' : L → I → P → ℂ) (B B' : L → I → R → ℂ)
    (l : L) := pair (pulled A A' l) (action W (pulled B B' l))

theorem raw_bound [DecidableEq I] {W : I → I → ℂ} (hw : Columns W)
    {A A' : L → I → P → ℂ} {B B' : L → I → R → ℂ} (h : Diagonal A A' B B') :
    ∑ l, ‖amplitude W A A' B B' l‖ ^ 2 ≤ (Fintype.card I : ℝ) ^ 3 := by
  calc
    _ ≤ ∑ l, (Fintype.card I : ℝ) * (mass (pulled A A' l) * mass (pulled B B' l)) := by
      apply sum_le_sum
      intro l _
      apply le_trans (pair_bound (pulled A A' l) (action W (pulled B B' l)))
      rw [orthogonal_mass hw, mul_left_comm]
    _ = (Fintype.card I : ℝ) * ∑ l, mass (pulled A A' l) * mass (pulled B B' l) := by
      rw [mul_sum]
    _ ≤ (Fintype.card I : ℝ) * ((Fintype.card I : ℝ) * Fintype.card I) :=
      mul_le_mul_of_nonneg_left (mass_products h) (Nat.cast_nonneg _)
    _ = _ := by ring

/-- The sum of the squared overlaps of the unnormalized accepted
    outputs with the normalized target. This is P(success) * F. -/
def weightedFidelity (W : I → I → ℂ) (A A' : L → I → P → ℂ) (B B' : L → I → R → ℂ) : ℝ :=
  (∑ l, ‖amplitude W A A' B B' l / (Fintype.card I : ℂ)‖ ^ 2) /
    ((Fintype.card P : ℝ) * Fintype.card R)

theorem success_times_fidelity [DecidableEq I] [Nonempty I] {W : I → I → ℂ}
    (hw : Columns W) {A A' : L → I → P → ℂ} {B B' : L → I → R → ℂ}
    (h : Diagonal A A' B B') :
    weightedFidelity W A A' B B' ≤
      (Fintype.card I : ℝ) / ((Fintype.card P : ℝ) * Fintype.card R) := by
  unfold weightedFidelity
  apply div_le_div_of_nonneg_right _ (by positivity)
  simp only [norm_div, Complex.norm_natCast, div_pow]
  simp only [div_eq_mul_inv, ← sum_mul]
  rw [← div_eq_mul_inv, div_le_iff₀ (by positivity)]
  exact (raw_bound hw h).trans_eq (by ring)

def tensorPower (W : I → I → ℂ) (n : ℕ) (x y : Fin n → I) :=
  ∏ i, W (x i) (y i)

theorem Columns.power [DecidableEq I] {W : I → I → ℂ} (hw : Columns W) (n : ℕ) :
    Columns (tensorPower W n) := by
  unfold Columns at hw
  intro x y
  unfold tensorPower
  simp_rw [map_prod, ← prod_mul_distrib]
  rw [← Fintype.prod_sum (fun (i : Fin n) (t : I) => W t (x i) * conj (W t (y i)))]
  split
  · rename_i he
    subst y
    simp [hw]
  · rename_i he
    have hne : ¬ ∀ i, x i = y i := fun p => he (funext p)
    obtain ⟨i, hi⟩ := not_forall.mp hne
    exact prod_eq_zero (mem_univ i) (by rw [hw, if_neg hi])

theorem tensor_converse [DecidableEq I] [Nonempty I] {W : I → I → ℂ}
    (hw : Columns W) (n : ℕ)
    {A A' : L → (Fin n → I) → P → ℂ} {B B' : L → (Fin n → I) → R → ℂ}
    (h : Diagonal A A' B B') :
    weightedFidelity (tensorPower W n) A A' B B' ≤
      (Fintype.card I : ℝ)^n / ((Fintype.card P : ℝ) * Fintype.card R) := by
  simpa only [Fintype.card_fun, Fintype.card_fin, Nat.cast_pow]
    using success_times_fidelity (hw.power n) h

#print axioms success_times_fidelity
#print axioms tensor_converse
end PairProbability
