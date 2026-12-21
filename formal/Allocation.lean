import Std

/-!
Integer certificate for the directed communication formula.
One unit may denote a fraction of a large block after clearing denominators.
The joint slot consumes one unit of success exponent. With zero such slots
all demands may instead be read as integer powers at finite length.
-/

namespace PairAllocation

def Loss (n a b g x y : Nat) :=
  max (max (a-n) (b-n)) (max (max (a+b-2*n) (a+b-(n+g))) (max (a-(x+g)) (b-(y+g))))

/-- j is the postselected joint block, h is the uncorrected joint block,
    u and v are individually corrected blocks. z and w denote padding. -/
structure Feasible (n a b g x y j h u v z w : Nat) : Prop where
  time : j+h+u+v ≤ n
  probability : j ≤ g
  incomingA : u ≤ x
  incomingB : v ≤ y
  outputsA : a ≤ j+h+u+z
  outputsB : b ≤ j+h+v+w

theorem lower {n a b g x y j h u v z w : Nat}
    (p : Feasible n a b g x y j h u v z w) : Loss n a b g x y ≤ h+z+w := by
  rcases p with ⟨_, _, _, _, _, _⟩
  simp only [Loss, Nat.max_le]
  omega

theorem slots (n a b x y : Nat) (ha : a ≤ n) (hb : b ≤ n) :
    ∃ h u v, h+u+v ≤ n ∧ u ≤ x ∧ v ≤ y ∧ a ≤ h+u ∧ b ≤ h+v ∧
      h = max (a+b-n) (max (a-x) (b-y)) := by
  let h := max (a+b-n) (max (a-x) (b-y))
  refine ⟨h, a-h, b-h, ?_⟩
  unfold h
  omega

theorem cost (n a b g x y d : Nat) (h : Loss n a b g x y ≤ d) :
    let j := min n g
    let a' := min n a - j
    let b' := min n b - j
    max (a'+b'-(n-j)) (max (a'-x) (b'-y)) + (a-n) + (b-n) ≤ d := by
  simp only [Loss, Nat.max_le] at h
  intro j a' b'
  have room : (a-n)+(b-n) ≤ d := by omega
  have hh : max (a'+b'-(n-j)) (max (a'-x) (b'-y)) ≤ d-((a-n)+(b-n)) := by
    simp only [Nat.max_le]
    dsimp only [a', b', j]
    omega
  rw [Nat.add_assoc]
  exact Nat.le_sub_iff_add_le room |>.mp hh

theorem attain (n a b g x y : Nat) :
    ∃ j h u v z w, Feasible n a b g x y j h u v z w ∧ Loss n a b g x y = h+z+w := by
  let j := min n g
  let a' := min n a - j
  let b' := min n b - j
  obtain ⟨h, u, v, ht, hu, hv, ha, hb, he⟩ :=
    slots (n-j) a' b' x y (by dsimp only [a', j]; omega) (by dsimp only [b', j]; omega)
  have ok : Feasible n a b g x y j h u v (a-n) (b-n) := by
    dsimp only [a', b', j] at *
    exact ⟨by omega, by omega, hu, hv, by omega, by omega⟩
  refine ⟨j, h, u, v, a-n, b-n, ok, Nat.le_antisymm (lower ok) ?_⟩
  rw [he]
  exact cost n a b g x y _ (Nat.le_refl _)

theorem deterministic (n a b x y : Nat) :
    Loss n a b 0 x y = max (a+b-n) (max (a-x) (b-y)) := by
  suffices aux : ∀ d, Loss n a b 0 x y ≤ d ↔ max (a+b-n) (max (a-x) (b-y)) ≤ d from
    Nat.le_antisymm ((aux _).mpr (Nat.le_refl _)) ((aux _).mp (Nat.le_refl _))
  intro d
  simp only [Loss, Nat.max_le]
  omega

#print axioms lower
#print axioms attain
#print axioms deterministic

end PairAllocation
