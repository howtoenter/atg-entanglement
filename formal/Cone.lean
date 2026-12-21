import Mathlib.Algebra.Group.Hom.Defs
import Mathlib.Algebra.Group.Int.Defs
import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Data.Nat.Find

/-!
Integer halfspace induction for the independent pairing certificate.
The vectors may live in any commutative additive monoid. The second index
of Word is the total negative part of a single integral linear functional.
The finite hypothesis is checked for every positive/negative generator
pair at each stage in verification/routing_pairs.py.
-/

namespace RoutingCone
variable {V : Type} [AddCommMonoid V]

inductive Word (G : V → Prop) (a : V →+ ℤ) : V → ℕ → Prop where
  | nil : Word G a 0 0
  | cons {x y k} : G x → Word G a y k →
      Word G a (x+y) ((-a x).toNat+k)

variable {G : V → Prop} {a : V →+ ℤ} {x y : V} {k n : ℕ}

theorem join (p : Word G a x k) (q : Word G a y n) :
    Word G a (x+y) (k+n) := by
  induction p with
  | nil => simpa
  | cons h _ ih =>
    rw [add_assoc, Nat.add_assoc]
    exact .cons h ih

theorem takeNegative (p : Word G a x k) (h : 0 < k) :
    ∃ u v m, G u ∧ a u < 0 ∧ Word G a v m ∧ x = u+v ∧ k = (-a u).toNat+m := by
  induction p with
  | nil => omega
  | @cons i j m hi hj ih =>
    by_cases he : a i < 0
    · exact ⟨i,j,m,hi,he,hj,rfl,rfl⟩
    obtain ⟨u,v,n,hu,hn,hv,eq,tot⟩ := ih (by omega)
    exact ⟨u,i+v,(-a i).toNat+n,hu,hn,.cons hi hv, by rw [eq, add_left_comm], by omega⟩

theorem takePositive (p : Word G a x k) (h : 0 < a x + k) :
    ∃ u v, G u ∧ 0 < a u ∧ Word G a v k ∧ x = u+v := by
  induction p with
  | nil => simp at h
  | @cons i j m hi hj ih =>
    rw [map_add] at h
    by_cases he : 0 < a i
    · have z : (-a i).toNat = 0 := by omega
      rw [z, Nat.zero_add]
      exact ⟨i,j,hi,he,hj,rfl⟩
    obtain ⟨u,v,hu,hp,hv,eq⟩ := ih (by omega)
    exact ⟨u,i+v,hu,hp,.cons hi hv,by rw [eq, add_left_comm]⟩

/-- Each opposite pair can be replaced at the same vector sum, with the
negative cost of that sum. The replacement may have more than two terms. -/
def ClosedPairs (G : V → Prop) (a : V →+ ℤ) : Prop :=
  ∀ i j, G i → G j → a i < 0 → 0 < a j → Word G a (i+j) ((-a (i+j)).toNat)

/-- Every generated point in the halfspace has a zero-defect expression. -/
theorem eliminate (cl : ClosedPairs G a) (p : Word G a x k) (h : 0 ≤ a x) :
    Word G a x 0 := by
  induction k using Nat.strong_induction_on with
  | h k ih =>
    by_cases z : k = 0
    · exact z ▸ p
    obtain ⟨u,v,m,gu,hu,pv,ex,tot⟩ := takeNegative p (by omega)
    rw [ex, map_add] at h
    obtain ⟨w,t,gw,hw,pt,ev⟩ := takePositive pv (by omega)
    have less : (-a (u+w)).toNat+m < k := by rw [map_add]; omega
    apply ih _ less
    rw [ex, ev, ← add_assoc]
    exact join (cl u w gu gw hu hw) pt

theorem restrict (p : Word G a x k) (z : k = 0) :
    Word (fun u => G u ∧ 0 ≤ a u) a x 0 := by
  induction p with
  | nil => exact .nil
  | @cons u v m hu _ ih =>
    have h : 0 ≤ a u := by omega
    have e : (-a u).toNat = 0 := by omega
    simpa only [e, zero_add] using
      Word.cons (G := fun u => G u ∧ 0 ≤ a u) ⟨hu,h⟩ (ih (by omega))

theorem halfspace (cl : ClosedPairs G a) (p : Word G a x k) (h : 0 ≤ a x) :
    Word (fun u => G u ∧ 0 ≤ a u) a x 0 :=
  restrict (eliminate cl p h) rfl

#print axioms halfspace
end RoutingCone
