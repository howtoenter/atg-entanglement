
import Std

/-!
Local lemmas for the complementary flag sweep.
Lean 4.28.0, standard library only.

The inputs to 'index_product' are the two finite character-count identities
and the indices in a one-step flag refinement. 'unique_sweep' starts from
the local dependency property of the decoded functions. External input
symbols are constants in these functions. No spectral, analytic or group
theory result is postulated here.
-/

namespace FlagSweep

/-- c and c' count C intersected with K and K'. d and d' count the
    intersections of the annihilators. q is |C|, k is |K'|, v is |A|.
    Both character counts are supplied without division. -/
theorem index_product (p a b c c' d d' q k v : Nat)
    (h₀ : 0 < v * c') (ha : a * c' = c) (hb : b * d = d')
    (hK : d * (q * (p * k)) = v * c)
    (hK' : d' * (q * k) = v * c') : a * b = p := by
  apply Nat.eq_of_mul_eq_mul_right h₀
  calc
    a * b * (v * c') = b * (v * (a * c')) := by ac_rfl
    _ = b * (d * (q * (p * k))) := by rw [ha, hK]
    _ = p * ((b * d) * (q * k)) := by ac_rfl
    _ = p * (v * c') := by rw [hb, hK']

/-- One prime-index subgroup dichotomy suffices to fix both branch counts. -/
theorem one_free (p a b : Nat) (hp : 1 < p)
    (ha : a = 1 ∨ a = p) (hab : a * b = p) :
    (a = p ∧ b = 1) ∨ (a = 1 ∧ b = p) := by
  rcases ha with h | h
  · rw [h, Nat.one_mul] at hab
    exact Or.inr ⟨h, hab⟩
  · rw [h] at hab
    have h₁ : b = 1 := by
      apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < p)
      simpa using hab
    exact Or.inl ⟨h, h₁⟩

/-- A variable is a letter at a junction. Its putative tile centre has
    height 'centre' even at a boundary port. 'incoming' means tile input.
    The check height equals centre + offset. -/
structure Port where
  centre : Int
  offset : Int
  incoming : Bool

def score (i : Port) : Int := 2 * i.centre + (if i.incoming then 1 else 0)

/-- For a port i being computed, j is an admissible dependency. The tile
    decoder may read all its free digits. The check decoder uses earlier
    free digits in the reversed order. -/
def before (j i : Port) : Prop :=
  (i.incoming = false ∧ j.incoming = true ∧ j.centre = i.centre) ∨
  (i.incoming = true ∧ j.incoming = false ∧
   j.centre + j.offset = i.centre + i.offset ∧ j.offset < i.offset)

theorem score_strict {i j : Port} (h : before j i) : score i < score j := by
  unfold score
  rcases h with ⟨hi, hj, he⟩ | ⟨hi, hj, he, hl⟩ <;> simp [hi, hj] <;> omega

variable {I B : Type} (step : (I → B) → I → B)

def iter (seed : I → B) : Nat → I → B
  | 0 => seed
  | n+1 => step (iter seed n)

theorem iter_stable (rank : I → Nat)
    (locality : ∀ i x y, (∀ j, rank j < rank i → x j = y j) → step x i = step y i)
    (d : Nat) (i : I) (hi : rank i < d) (n m : Nat)
    (hn : rank i < n) (hm : rank i < m) (x y : I → B) :
    iter step x n i = iter step y m i := by
  induction d generalizing i n m with
  | zero => omega
  | succ d ih =>
    cases n with
    | zero => omega
    | succ n =>
      cases m with
      | zero => omega
      | succ m =>
        simp only [iter]
        apply locality
        intro j hji
        exact ih j (by omega) n m (by omega) (by omega)

theorem iter_fixed (y : I → B) (h : ∀ i, step y i = y i) (n : Nat) :
    iter step y n = y := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [iter, ih]
    exact funext h

/-- One solution for each fixed external assignment. The index set need
    only have an upper bound on score, supplied by a finite box. -/
theorem unique_sweep (port : I → Port) (cap : Int)
    (bound : ∀ i, score (port i) ≤ cap) (seed : I → B)
    (locality : ∀ i x y,
       (∀ j, before (port j) (port i) → x j = y j) → step x i = step y i) :
    ∃ z : I → B, (∀ i, step z i = z i) ∧
       ∀ y : I → B, (∀ i, step y i = y i) → y = z := by
  let rank := fun i => (cap - score (port i)).toNat
  have dec : ∀ i j, before (port j) (port i) → rank j < rank i := by
    intro i j h
    have e := score_strict h
    have e' := bound j
    dsimp only [rank]
    omega
  have loc : ∀ i x y, (∀ j, rank j < rank i → x j = y j) → step x i = step y i := by
    intro i x y h
    exact locality i x y (fun j b => h j (dec i j b))
  let z := fun i => iter step seed (rank i + 1) i
  refine ⟨z, ?_, ?_⟩
  · intro i
    change step z i = step (iter step seed (rank i)) i
    apply loc
    intro j h
    exact iter_stable step rank loc (rank i) j h (rank j + 1) (rank i)
      (by omega) h seed seed
  · intro y h
    funext i
    have eq := iter_stable step rank loc (rank i + 1) i (by omega)
      (rank i + 1) (rank i + 1) (by omega) (by omega) y seed
    rw [iter_fixed step y h] at eq
    exact eq

#print axioms index_product
#print axioms one_free
#print axioms score_strict
#print axioms unique_sweep

end FlagSweep
