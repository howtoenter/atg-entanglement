/- Finite phase and binary identities for the construction in limits.pdf.
Only the Lean standard library is needed. -/
import Std
namespace PhaseLogic

def first (i : Fin 3) : Nat := if i = 0 then 1 else if i = 1 then 3 else 0
def second (i : Fin 3) : Nat := if i = 0 then 16 else if i = 1 then 6 else 0
def third (i : Fin 3) : Nat := if i = 0 then 4 else if i = 1 then 12 else 0

theorem mask : ∀ (i j k b : Fin 3),
    (first i + second j + third k) % 21 = 7 * b.val ↔
      b.val ≤ 1 ∧ j = i + b ∧ k = i + b + b := by decide

def ratios (f : Fin 3 → Nat) : Prop :=
  ∀ i j k l : Fin 3, i ≠ j → k ≠ l →
    (f i + 21 - f j) % 21 = (f k + 21 - f l) % 21 → i = k ∧ j = l

theorem ordered : ratios first ∧ ratios second ∧ ratios third := by
  unfold ratios
  decide

theorem add : ∀ (a b c s h : Fin 2),
    ((a.val + b.val + c.val + 3 - 2*h.val) % 3 = s.val ∧
     (a.val + b.val + 3 - h.val) % 3 ≤ 1) ↔
     a.val + b.val + c.val = 2*h.val+s.val := by decide

theorem selector : ∀ (a b c d : Fin 2),
    (a.val+d.val)%3 = (b.val+c.val)%3 ↔ a.val+d.val=b.val+c.val := by decide

theorem predicate : ∀ (a b : Fin 2),
    (a.val+b.val)%3 ≤ 1 ↔ a.val = 0 ∨ b.val = 0 := by decide

#print axioms mask
#print axioms ordered
#print axioms add
#print axioms selector
#print axioms predicate
end PhaseLogic
