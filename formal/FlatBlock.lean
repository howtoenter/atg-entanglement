import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Ring

/-! The flat-vector step of limits.pdf S4. The finite list f must contain
all ordered ratios (including 1) without duplication, and r must be a
frequency coming from just one ordered pair. -/
open Finset
open scoped ComplexConjugate
noncomputable section
namespace FlatBlock

variable {n : ℕ}

theorem extract (f : Fin n → ℂ) (inj : Function.Injective f) (j : Fin n) :
    ∃ w : Fin n → ℂ, ∀ x ∈ Set.range f,
      ∑ i, w i * x^i.val = if x = f j then 1 else 0 := by
  let V := Matrix.vandermonde f
  have hu : IsUnit V.det := isUnit_iff_ne_zero.mpr
    (Matrix.det_vandermonde_ne_zero_iff.mpr inj)
  refine ⟨fun i => V⁻¹ i j, ?_⟩
  rintro _ ⟨k, rfl⟩
  have z := congrArg (fun X => X k j) (Matrix.mul_nonsing_inv V hu)
  simpa [Matrix.mul_apply, Matrix.one_apply, V, Matrix.vandermonde_apply,
    inj.eq_iff, mul_comm] using z

variable {I : Type} [Fintype I]

def vec (z b : I → ℂ) (m : ℕ) := ∑ i, b i * z i ^ m

theorem expand (z b : I → ℂ) (m : ℕ) :
    vec z b m * conj (vec z b m) =
    ∑ i, ∑ j, (b i * conj (b j)) * (z i * conj (z j))^m := by
  unfold vec
  rw [map_sum, sum_mul]
  refine sum_congr rfl (fun i _ => ?_)
  rw [mul_sum]
  refine sum_congr rfl (fun j _ => ?_)
  rw [map_mul, map_pow, mul_pow]
  ring

theorem single [DecidableEq I] (z b : I → ℂ) (i j : I)
    (f : Fin n → ℂ) (inj : Function.Injective f)
    (one : (1:ℂ) ∈ Set.range f)
    (cover : ∀ u v, z u * conj (z v) ∈ Set.range f)
    (neq : z i * conj (z j) ≠ 1)
    (unique : ∀ u v, z u * conj (z v) = z i * conj (z j) ↔ u = i ∧ v = j)
    (c : ℂ) (flat : ∀ m : Fin n, vec z b m.val * conj (vec z b m.val) = c) :
    b i = 0 ∨ b j = 0 := by
  obtain ⟨k, hk⟩ := cover i j
  obtain ⟨w, hw⟩ := extract f inj k
  have zero : ∑ m, w m = 0 := by
    simpa [hk, Ne.symm neq] using hw 1 one
  have diag : (∑ m : Fin n, w m * (vec z b m.val * conj (vec z b m.val))) = 0 := by
    simp_rw [flat]
    rw [← sum_mul, zero, zero_mul]
  have isolate (u v : I) :
      (∑ m : Fin n, w m * (b u * conj (b v) * (z u * conj (z v)) ^ m.val)) =
      if u = i ∧ v = j then b u * conj (b v) else 0 := by
    simp_rw [mul_left_comm (w _) (b u * conj (b v)), ← mul_sum]
    rw [hw _ (cover u v), hk]
    simp [unique u v]
  simp_rw [expand, mul_sum] at diag
  rw [sum_comm] at diag
  have swap (u : I) :
      (∑ m : Fin n, ∑ v : I, w m * (b u * conj (b v) * (z u * conj (z v)) ^ m.val)) =
      ∑ v : I, if u = i ∧ v = j then b u * conj (b v) else 0 := by
    rw [sum_comm]
    exact sum_congr rfl (fun v _ => isolate u v)
  simp_rw [swap] at diag
  simpa [ite_and] using diag

#print axioms extract
#print axioms expand
#print axioms single
end FlatBlock
