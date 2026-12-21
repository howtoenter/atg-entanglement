import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Finset.Max
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Finite implications of the separable-intervention proof in paper/audit.pdf.
Portwise structure, log Jensen, identification of the decoder moments
and the correspondence of the two nonzero spectra are mathematical inputs.
-/
open Finset
open scoped ComplexConjugate
noncomputable section
namespace ChannelCost
variable {I : Type} [Fintype I]

/-- Equal totals force every term to saturate. Apply with normalized
Hilbert-Schmidt square and probability on the honest source. -/
theorem allEqual (x y : I → ℝ) (h : ∀ i, x i ≤ y i)
    (eq : ∑ i, x i = ∑ i, y i) (i : I) : x i = y i := by
  by_contra n
  have lt := sum_lt_sum (s := univ) (fun i _ => h i)
    ⟨i, mem_univ _, lt_of_le_of_ne (h i) n⟩
  exact (ne_of_lt lt) eq

/-- If a positive form vanishes at a vector, its real cross term
with any other vector vanishes. Replace that vector by i times
itself for the imaginary part. The variable multiplies the null vector. -/
theorem saturated {x y : ℝ} (h : ∀ t : ℝ, 0 ≤ x + 2*t*y) : y = 0 := by
  by_contra hy
  have z := h ((-x-1)/(2*y))
  rw [mul_comm 2, mul_assoc,
    div_mul_cancel₀ _ (mul_ne_zero (by norm_num) hy)] at z
  linarith

/-- The first three moments use masks 12, 20 and 24.
a,d are the two agreeing flip masses. r,s,t,u are the four
unnormalized sums of 2h-1. H is the unflipped sum of h. -/
theorem unflipped (a b c d r s t u H : ℝ)
    (tot : a+b+c+d = 1) (eq12 : a-b-c+d = 0)
    (eq20 : r+s-t-u = 0) (eq24 : r-s+t-u = 0)
    (diag : r = 2*H-a) (bd : u ≤ d) : H ≤ 1/4 := by
  linarith

/-- Take real parts of the two remaining complex moments. -/
theorem phase (p : I → ℝ) (z w : I → ℂ)
    (h1 : ∑ i, (p i : ℂ)*(z i*w i) = 0)
    (h2 : ∑ i, (p i : ℂ)*(z i*conj (w i)) = 0) :
    ∑ i, p i*((z i).re*(w i).re) = 0 := by
  have e : 2*(∑ i, p i*((z i).re*(w i).re)) =
      ((∑ i, (p i : ℂ)*(z i*w i))+(∑ i, (p i : ℂ)*(z i*conj (w i)))).re := by
    rw [mul_sum, ← sum_add_distrib, Complex.re_sum]
    refine sum_congr rfl fun i _ => ?_
    simp only [Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      Complex.conj_re, Complex.conj_im]
    ring
  rw [h1, h2] at e
  simp at e
  exact e

/-- p includes the indicator of no flips. t bounds the absolute
normalized trace within this sector. The other sectors have trace zero. -/
theorem traceBound (p x y h t : I → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hx : ∀ i, x i ≤ 1)
    (hy : ∀ i, y i ≤ h i) (ht : ∀ i, 4*t i ≤ (1+x i)*(h i+y i))
    (mass : ∑ i, p i*h i ≤ 1/4) (cancel : ∑ i, p i*(x i*y i) = 0) :
    ∑ i, p i*t i ≤ 1/8 := by
  have e : 2*(∑ i, p i*t i) ≤ (∑ i, p i*h i)+(∑ i, p i*(x i*y i)) := by
    rw [mul_sum, ← sum_add_distrib]
    refine sum_le_sum fun i _ => ?_
    have s : 2*t i ≤ h i+x i*y i := by
      nlinarith [ht i, mul_nonneg (sub_nonneg.mpr (hx i)) (sub_nonneg.mpr (hy i))]
    nlinarith [mul_le_mul_of_nonneg_left s (hp i)]
  linarith

/-- After similarity by the diagonal square roots of the probabilities,
the Gram matrix has bounded absolute row sums. -/
theorem eigenvalue (A : I → I → ℂ) (v : I → ℂ) (μ : ℂ)
    (nv : ∃ i, v i ≠ 0)
    (row : ∀ i, ∑ j, ‖A i j‖ ≤ (1:ℝ)/8)
    (eig : ∀ i, ∑ j, A i j*v j = μ*v i) : ‖μ‖ ≤ (1:ℝ)/8 := by
  obtain ⟨i, hi⟩ := nv
  obtain ⟨k, _, hk⟩ := exists_max_image univ (fun j => ‖v j‖) ⟨i, mem_univ _⟩
  have pos : 0 < ‖v k‖ := (norm_pos_iff.mpr hi).trans_le (hk i (mem_univ _))
  apply le_of_mul_le_mul_right _ pos
  rw [← norm_mul, ← eig]
  calc
    _ ≤ ∑ j, ‖A k j*v j‖ := norm_sum_le _ _
    _ ≤ ∑ j, ‖A k j‖*‖v k‖ := by
      refine sum_le_sum fun j hj => ?_
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_left (hk j hj) (norm_nonneg _)
    _ ≤ 1/8*‖v k‖ := by
      rw [← sum_mul]
      exact mul_le_mul_of_nonneg_right (row k) pos.le

/-- Equality of the first and second absolute moments forces zero
or unit overlaps. I here can index the pairs of unitary labels. -/
theorem rigid (p x : I → ℝ) (hp : ∀ i, 0 < p i)
    (hx : ∀ i, 0 ≤ x i ∧ x i ≤ 1)
    (eq : ∑ i, p i*(x i)^2 = ∑ i, p i*x i)
    (i : I) : x i = 0 ∨ x i = 1 := by
  have h : ∀ j, p j*(x j)^2 ≤ p j*x j := by
    intro j
    apply mul_le_mul_of_nonneg_left _ (hp j).le
    nlinarith [(hx j).1, (hx j).2]
  have t : (x i)^2 = x i :=
    mul_left_cancel₀ (hp i).ne' (allEqual _ _ h eq i)
  have v : x i*(x i-1) = 0 := by linarith
  exact (mul_eq_zero.mp v).imp_right sub_eq_zero.mp

#print axioms allEqual
#print axioms saturated
#print axioms unflipped
#print axioms phase
#print axioms traceBound
#print axioms eigenvalue
#print axioms rigid
end ChannelCost
