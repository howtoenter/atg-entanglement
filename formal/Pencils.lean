import Std

/-!
Three indices suffice for the last step of the qubit pencil argument.
The hypotheses are the incidence facts proved by matrix algebra in
paper/blocks.pdf. Lines are abstract points in either projective line.
-/
namespace Pencils

variable {L : Type}
abbrev Lines (L : Type) := L → Prop
def Meet (u v : Lines L) : Prop := ∃ x, u x ∧ v x
def Single (u : Lines L) : Prop := ∀ x y, u x → u y → x = y

/-- Two same-type fixed pairs force a diagonal intersection at a third index. -/
theorem collide (v p g h : Lines L)
    (sv : Single v) (sp : Single p)
    (b : Meet v p) (c : Meet g p) (e : Meet v h) : Meet g h := by
  obtain ⟨y, yv, yp⟩ := b
  obtain ⟨w, wg, wp⟩ := c
  obtain ⟨t, tv, th⟩ := e
  have wy := sp w y wp yp
  have ty := sv t y tv yv
  subst w
  subst t
  exact ⟨y, wg, th⟩

/-- At least three positions. The choice of a third index avoids an
enumeration of colorings. -/
structure Positions (I : Type) : Prop where
  other : ∀ i j : I, ∃ k, i ≠ k ∧ j ≠ k

variable {I : Type}

/-- Once each index is of exactly one fixed type, the paired lines meet
off the diagonal whenever either end has that type. -/
theorem few (third : Positions I) (x : I → Prop) (a c : I → Lines L)
    (diagonal : ∀ i, ¬Meet (a i) (c i))
    (one : ∀ i, x i → Single (a i) ∧ Single (c i))
    (cross : ∀ i j, i ≠ j → (x i ∨ x j) → Meet (a i) (c j)) :
    ∀ i j, i ≠ j → x i → x j → False := by
  intro i j ne xi xj
  obtain ⟨k, ik, jk⟩ := third.other i j
  apply diagonal k
  exact collide (a j) (c i) (a k) (c k) (one j xj).1 (one i xi).2
    (cross j i ne.symm (.inl xj)) (cross k i ik.symm (.inr xi)) (cross j k jk (.inl xj))

/-- Repeated equality off the diagonal is inconsistent with disjoint
nonempty sets at each diagonal position. -/
theorem regular (third : Positions I) (i : I) (a c : I → Lines L)
    (zero : ∀ j, ¬Meet (a j) (c j)) (nonempty : ∃ x, a i x)
    (eq : ∀ j k, j ≠ k → a j = c k) : False := by
  obtain ⟨j, ij, _⟩ := third.other i i
  obtain ⟨k, ik, jk⟩ := third.other i j
  have h : a i = c i := (eq i j ij).trans ((eq k j jk.symm).symm.trans (eq k i ik.symm))
  obtain ⟨x, hx⟩ := nonempty
  exact zero i ⟨x, hx, h ▸ hx⟩

/-- An all-regular row or column propagates through the off-diagonal. -/
theorem propagate (third : Positions I) (r c : I → Prop)
    (off : ∀ i j, i ≠ j → (r i ↔ c j)) (i : I) (hi : r i) :
    (∀ j, r j) ∧ ∀ j, c j := by
  have all : ∀ j, r j := by
    intro j
    obtain ⟨k, ik, jk⟩ := third.other i j
    exact (off j k jk).mpr ((off i k ik).mp hi)
  refine ⟨all, ?_⟩
  intro j
  obtain ⟨k, jk, _⟩ := third.other j j
  exact (off k j jk.symm).mp (all k)

/-- Two types cannot each occur at most once. -/
theorem cover (third : Positions I) (i : I) (x y : I → Prop)
    (choose : ∀ j, x j ∨ y j)
    (left : ∀ u v, u ≠ v → x u → x v → False)
    (right : ∀ u v, u ≠ v → y u → y v → False) : False := by
  obtain ⟨j, ij, _⟩ := third.other i i
  obtain ⟨k, ik, jk⟩ := third.other i j
  rcases choose i with h | h
  · exact right j k jk ((choose j).resolve_left (left i j ij h))
      ((choose k).resolve_left (left i k ik h))
  · exact left j k jk ((choose j).resolve_right (right i j ij h))
      ((choose k).resolve_right (right i k ik h))

#print axioms collide
#print axioms few
#print axioms regular
#print axioms propagate
#print axioms cover
end Pencils
