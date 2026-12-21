import Probability

/-!
For a cut with two laboratories on each side, the target may include
both internal and crossing pairs. At fixed crossing letters z, contract
the internal pair on each side. The pair of local pieces of z on either
side identifies z. We use this to bound the entire sum of squared
coefficients, for arbitrary crossing labels and arbitrary ancillary words.

Also verify the phase cancellation for every finite group of assignments.
In that calculation the coefficient ring can in particular be Z/dZ.
-/

open Finset PairProbability
noncomputable section
namespace ClusterPacking

variable {I J Z U V L T : Type} [Fintype I] [Fintype J] [Fintype Z]
  [Fintype U] [Fintype V] [Fintype L] [Fintype T]

/-- Pull a product of two local columns through the Bell pairs internal
to a side of a four-party cut, keeping the crossing letters. -/
theorem local_mass (f : Z → U × V) (hf : Function.Injective f)
    (a : U → J → ℂ) (b : V → J → ℂ) :
    mass (fun z => pair (a (f z).1) (b (f z).2)) ≤
      (∑ u, mass (a u)) * ∑ v, mass (b v) := by
  classical
  let g : U × V → ℝ := fun t => mass (a t.1) * mass (b t.2)
  calc
    _ ≤ ∑ z, g (f z) := sum_le_sum fun _ _ => pair_bound _ _
    _ = ∑ t ∈ univ.image f, g t := (sum_image hf.injOn).symm
    _ ≤ ∑ t, g t := sum_le_sum_of_subset_of_nonneg (subset_univ _)
        fun _ _ _ => mul_nonneg (mass_nn _) (mass_nn _)
    _ = _ := by
      simp only [Fintype.sum_prod_type, g, sum_mul, mul_sum]
      rw [sum_comm]

def side (a : Z → I → ℂ) : Z × I → ℂ := fun p => a p.1 p.2

theorem sum_mass (a : Z → I → ℂ) :
    mass (side a) = ∑ x, mass (fun z => a z x) := by
  unfold mass side
  rw [Fintype.sum_prod_type, sum_comm]

theorem columns_mass [DecidableEq I] {W : I → I → ℂ} (hw : Columns W)
    (b : Z → I → ℂ) :
    mass (side (fun z => action W (b z))) = Fintype.card I * mass (side b) := by
  simp only [mass, side, Fintype.sum_prod_type]
  rw [mul_sum]
  apply sum_congr rfl
  exact fun z _ => orthogonal_mass hw (b z)

def overlap (W : I → I → ℂ) (a b : Z → I → ℂ) :=
  pair (side a) (side (fun z => action W (b z)))

/-- The diagonal constraint after contracting the target internally. -/
def Feasible (a b : L → Z → I → ℂ) : Prop :=
  ∀ x y, ∑ l, mass (fun z => a l z x) * mass (fun z => b l z y) ≤ 1

theorem side_sum {a b : L → Z → I → ℂ} (h : Feasible a b) :
    ∑ l, mass (side (a l)) * mass (side (b l)) ≤ (Fintype.card I : ℝ)^2 := by
  calc
    _ = ∑ x, ∑ y, ∑ l, mass (fun z => a l z x) * mass (fun z => b l z y) := by
      simp only [sum_mass, sum_mul]
      simp only [mul_sum]
      rw [sum_comm]
      apply sum_congr rfl
      intro x _
      rw [sum_comm]
    _ ≤ ∑ _ : I, ∑ _ : I, (1 : ℝ) :=
       sum_le_sum fun x _ => sum_le_sum fun y _ => h x y
    _ = _ := by simp [sq]

theorem one_slice [DecidableEq I] [Nonempty I] {W : I → I → ℂ} (hw : Columns W)
    {a b : L → Z → I → ℂ} (h : Feasible a b) :
    ∑ l, ‖overlap W (a l) (b l) / (Fintype.card I : ℂ)‖ ^ 2 ≤ (Fintype.card I : ℝ) := by
  simp only [norm_div, Complex.norm_natCast, div_pow]
  simp only [div_eq_mul_inv, ← sum_mul]
  rw [← div_eq_mul_inv, div_le_iff₀ (by positivity)]
  calc
    _ ≤ ∑ l, (Fintype.card I : ℝ) * (mass (side (a l)) * mass (side (b l))) := by
      apply sum_le_sum
      intro l _
      unfold overlap
      apply le_trans (pair_bound _ _)
      rw [columns_mass hw, mul_left_comm]
    _ ≤ _ := by
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (side_sum h) (Nat.cast_nonneg _)

/-- The coefficient of each word t outside the most frequent assignment
is c t. The bound is card T * card I = d^(2(m-M)) * d^M. The target
dimension cancels with the weight in the fidelity sum. -/
theorem mixed_bound [DecidableEq I] [Nonempty I]
    {W : I → I → ℂ} (hw : Columns W)
    {a b : T → L → Z → I → ℂ} (h : ∀ t, Feasible (a t) (b t))
    {c : T → ℂ} (hc : mass c = 1) :
    ∑ l, ‖pair c (fun t => overlap W (a t l) (b t l) / (Fintype.card I : ℂ))‖^2 ≤
        (Fintype.card T : ℝ) * Fintype.card I := by
  calc
    _ ≤ ∑ l, mass c * mass (fun t => overlap W (a t l) (b t l) / (Fintype.card I : ℂ)) :=
      sum_le_sum fun _ _ => pair_bound _ _
    _ = ∑ t, ∑ l, ‖overlap W (a t l) (b t l) / (Fintype.card I : ℂ)‖^2 := by
      simp only [hc, one_mul]
      unfold mass
      rw [sum_comm]
    _ ≤ ∑ _ : T, (Fintype.card I : ℝ) :=
      sum_le_sum fun t _ => one_slice hw (h t)
    _ = _ := by simp

/-- The record-wise variant has a different choice of aligned sources
on each record. The right hand side can always be written as the sum
of the diagonal entries indexed by the same original input words. -/
theorem record_bound [DecidableEq I] [Nonempty I]
    {W : I → I → ℂ} (hw : Columns W)
    (a b : T → Z → I → ℂ) (g : T → I → I → ℝ)
    (hg : ∀ t x y, mass (fun z => a t z x) * mass (fun z => b t z y) ≤ g t x y)
    {c : T → ℂ} (hc : mass c = 1) :
    (Fintype.card I : ℝ) * ‖pair c (fun t =>
        overlap W (a t) (b t) / (Fintype.card I : ℂ))‖^2 ≤ ∑ t, ∑ x, ∑ y, g t x y := by
  apply le_trans (mul_le_mul_of_nonneg_left (pair_bound _ _) (Nat.cast_nonneg _))
  rw [hc, one_mul, mass, mul_sum]
  apply sum_le_sum
  intro t _
  simp only [norm_div, Complex.norm_natCast, div_pow]
  calc
    _ = ‖overlap W (a t) (b t)‖^2 / (Fintype.card I : ℝ) := by field_simp
    _ ≤ _ := by
      rw [div_le_iff₀' (by positivity)]
      unfold overlap
      apply le_trans (pair_bound _ _)
      rw [columns_mass hw, mul_left_comm]
      apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
      simp only [sum_mass, sum_mul]
      simp only [mul_sum]
      exact sum_le_sum fun x _ => sum_le_sum fun y _ => hg t x y

/-- Each record can be bounded with a different permutation of the
input words. This step uses only their common set and completeness. -/
theorem adaptive_sum {Ω : Type} [Fintype Ω] (g : L → Ω → ℝ)
    (w : L → ℝ) (e : L → Equiv.Perm Ω)
    (h : ∀ l, w l ≤ ∑ x, g l (e l x)) (diag : ∀ x, ∑ l, g l x ≤ 1) :
    ∑ l, w l ≤ (Fintype.card Ω : ℝ) := by
  calc
    _ ≤ ∑ l, ∑ x, g l (e l x) := sum_le_sum fun l _ => h l
    _ = ∑ l, ∑ x, g l x := sum_congr rfl fun l _ => Equiv.sum_comp (e l) (g l)
    _ = ∑ x, ∑ l, g l x := sum_comm
    _ ≤ ∑ _ : Ω, (1 : ℝ) := sum_le_sum fun x _ => diag x
    _ = _ := by simp

section Phase

variable {R : Type} [CommRing R] [DecidableEq I]

/-- Signs of the local phases are fixed by the target convention.
The register p is removed, s is the Fourier measurement record. -/
theorem phase (x y : I → R) (p : I) (s : R) :
    let t := ∑ i, x i
    (∑ i, x i * y i) + (∑ i, (∑ j ∈ univ.erase i, x j) * y i) -
      t * (∑ i, y i) + s * x p + s * (∑ j ∈ univ.erase p, x j) = s * t := by
  dsimp
  have h : (∑ i, x i * y i) + (∑ i, (∑ j ∈ univ.erase i, x j) * y i) =
      (∑ j, x j) * ∑ i, y i := by
    rw [← sum_add_distrib, mul_sum]
    apply sum_congr rfl
    intro i hi
    rw [← add_mul, add_sum_erase _ _ hi]
  rw [h, sub_self, zero_add, ← mul_add, add_sum_erase _ _ (mem_univ p)]

end Phase

#print axioms local_mass
#print axioms mixed_bound
#print axioms phase
#print axioms record_bound
#print axioms adaptive_sum
end ClusterPacking
