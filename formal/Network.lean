import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Ring

/-!
The character calculation and phase identities for the four-site switch.
The ring may in particular be Z/dZ. We require a character nontrivial on
every nonzero principal ideal, as is the standard cyclic character. No
division by two, or division in the coefficient ring, is used.
-/

open Finset
noncomputable section
namespace NetworkSwitch
variable {R : Type} [CommRing R]

section Character
variable [Fintype R] [DecidableEq R]
variable (χ : R → ℂ) (hzero : χ 0 = 1) (hadd : ∀ x y, χ (x + y) = χ x * χ y)
  (hfaith : ∀ x : R, x ≠ 0 → ∃ y, χ (y * x) ≠ 1)
include hzero hadd hfaith

/-- Orthogonality including composite moduli. -/
theorem orthogonal (x : R) :
    (∑ y : R, χ (y*x)) = if x = 0 then (Fintype.card R : ℂ) else 0 := by
  split
  · rename_i h
    simp [h, hzero]
  · rename_i h
    obtain ⟨z, hz⟩ := hfaith x h
    have shift : χ (z*x) * (∑ y : R, χ (y*x)) = ∑ y : R, χ (y*x) := by
      rw [mul_sum]
      simp_rw [← hadd, ← add_mul]
      exact Equiv.sum_comp (Equiv.addLeft z) (fun y => χ (y*x))
    have zero : (χ (z*x) - 1) * (∑ y : R, χ (y*x)) = 0 := by
      rw [sub_mul, shift, one_mul, sub_self]
    exact (mul_eq_zero.mp zero).resolve_left (sub_ne_zero.mpr hz)

/-- An arbitrary pair of recorded linear phases can be included in u,v. -/
theorem mediator (u v : R) :
    (∑ b : R, ∑ a : R, χ (a*b + a*u + b*v)) =
        (Fintype.card R : ℂ) * χ (-(u*v)) := by
  have step (b : R) :
      (∑ a : R, χ (a*b + a*u + b*v)) =
      (if b = -u then (Fintype.card R : ℂ) else 0) * χ (b*v) := by
    simp_rw [← mul_add, hadd _ (b*v), ← sum_mul,
      orthogonal χ hzero hadd hfaith, add_eq_zero_iff_eq_neg]
  simp_rw [step]
  simp [ite_mul]

end Character

theorem flags (u v s t : R) :
    -(u+s)*(v+t) + t*u + s*v + u*v = -(s*t) := by ring

theorem path (x y z w : R) :
    x*y + z*w + x*z + y*w = (x+w)*(y+z) := by ring

theorem triangle_or_bend (x y z w : R) :
    x*y + z*w + x*w + y*z = (x+z)*(y+w) := by ring

theorem free_two (x y z w t : R) :
    x*y + z*w + (t-x-w)*(y+z) + x*z + w*y = t*(y+z) := by ring

/-- x,y and p,q are two labels of one assignment. The third source
supplies the bilinear mediator computed in the character lemma. -/
theorem balanced (x y p q : R) :
    x*y + p*q + x*p + q*y - (x+q)*(y+p) = 0 := by ring

theorem eight (x y p q z w r s : R) :
    x*y + p*q + z*w + r*s +
      (x*p + q*y + z*r + s*w) + (x+q)*(w+r) + (z+s)*(y+p)
      - (x+q+z+s)*(y+p+w+r) = 0 := by ring

/-- b is fixed by the sum over a. The two surviving affine labels are
r and s, with the known measurement offsets removed. -/
theorem exchange (t u p q : R) :
    let b := -t-u-p
    let r := b+u
    let s := b+t
    b+t+u+p = 0 ∧ r = -t-p ∧ s = -u-p ∧ p*q-b*q + r*q + s*q = 0 := by
  dsimp
  exact ⟨by ring, by ring, by ring, by ring⟩

theorem weave (x y p q z w : R) :
    let r := x+w
    let s := q+w
    let k := x+s
    k = q+r ∧ x = k-s ∧ q = k-r ∧ w = r+s-k ∧
    x*y+p*q+z*w+w*p+w*y = y*r+p*s + z*(s-k)+z*r := by
  dsimp
  exact ⟨by ring, by ring, by ring, by ring, by ring⟩

theorem bridge (x y p q z w : R) :
    let t := w+q
    let u := w+x
    let k := x+t
    k = q+u ∧ w = k-x-q ∧ x*y+p*q+z*w+w*p+w*y =
        p*(k-x)+y*(k-q)+z*(k-x)-z*q := by
  dsimp
  exact ⟨by ring, by ring, by ring⟩

theorem shift (x p z w a b : R) :
    let y := a-z
    let q := b-w
    x*y + p*q + z*w + y*w + x*z + p*w = x*a + p*b + a*w := by
  dsimp
  ring

#print axioms orthogonal
#print axioms mediator
#print axioms eight
#print axioms exchange
#print axioms weave
#print axioms bridge
#print axioms shift
end NetworkSwitch
