import Mathlib.Data.Set.Basic
import Mathlib.Data.Nat.Basic

/-! Combinatorial part of the optimal broadcast count.

Labels are characters, "span" generates a subgroup and F contains all
characters already constant on one history. Coordinate means, the Fourier
representation and measurement synthesis are proved outside this file.
-/
namespace Broadcast
open Set
open scoped Classical
variable {Party Label : Type}

abbrev Family (P L : Type) := P → Set L

def rest (A : Family Party Label) (i : Party) : Set Label :=
  {x | ∃ j, j ≠ i ∧ x ∈ A j}

variable (span : Set Label → Set Label)

noncomputable def trim (A : Family Party Label) (i : Party) : Family Party Label :=
  fun j => if j = i then A j ∩ span (rest A i) else A j

noncomputable def run (A : Family Party Label) : List Party → Family Party Label
  | [] => A
  | i :: tail => run (trim span A i) tail

/-- The most recent broadcaster is at the head of the list. -/
inductive Path (C : Family Party Label) : List Party → Set Label → Prop where
  | start (F : Set Label) (initial : ∀ i x, x ∈ C i → x ∈ F → False) : Path C [] F
  | step {p : List Party} {F : Set Label} (prev : Path C p F)
      (i : Party) (G : Set Label)
      (closed : ∀ X, X ⊆ F → span X ⊆ F)
      (other : ∀ j, j ≠ i → ∀ x, x ∈ C j → x ∈ G → x ∈ F) :
      Path C (i :: p) G

theorem reverse (C : Family Party Label) {p : List Party} {G : Set Label}
    (path : Path span C p G) (A : Family Party Label)
    (sub : ∀ j, A j ⊆ C j ∩ G) : ∀ j, run span A p j = ∅ := by
  induction path generalizing A with
  | start F initial =>
    intro i
    apply eq_empty_of_forall_notMem
    intro x hx
    have h := sub i hx
    exact initial i x h.1 h.2
  | @step p F prev i G closed other ih =>
    have small : rest A i ⊆ F := by
      rintro x ⟨j, hj, hx⟩
      exact other j hj x (sub j hx).1 (sub j hx).2
    rw [run]
    apply ih
    intro j x hx
    unfold trim at hx
    by_cases e : j = i
    · rw [if_pos e] at hx
      exact ⟨(sub j hx.1).1, closed _ small hx.2⟩
    · rw [if_neg e] at hx
      exact ⟨(sub j hx).1, other j e x (sub j hx).1 (sub j hx).2⟩

theorem lower (C : Family Party Label) {p : List Party} {G : Set Label}
    (path : Path span C p G) (all : ∀ j, C j ⊆ G) :
    ∀ j, run span C p j = ∅ :=
  reverse span C path C fun j _ hx => ⟨hx, all j hx⟩

theorem stuck (A B : Family Party Label)
    (mono : ∀ X Y, X ⊆ Y → span X ⊆ span Y)
    (core : ∀ i, B i ⊆ span (rest B i))
    (sub : ∀ i, B i ⊆ A i) (p : List Party) :
    ∀ i, B i ⊆ run span A p i := by
  induction p generalizing A with
  | nil => exact sub
  | cons i p ih =>
    rw [run]
    apply ih
    intro j x hx
    unfold trim
    by_cases e : j = i
    · subst j
      rw [if_pos rfl]
      have h : rest B i ⊆ rest A i := by
        rintro a ⟨k, hk, ha⟩
        exact ⟨k, hk, sub k ha⟩
      exact ⟨sub i hx, mono _ _ h (core i hx)⟩
    · rw [if_neg e]
      exact sub j hx

/-- a,b,c are first determinations of consecutive labels, and their sum.
The sum and the second label are at the other party. -/
theorem before {a b c : ℕ} (ab : a ≠ b) (ac : a ≠ c)
    (ha : a ≤ max b c) (hc : c ≤ max a b) : a < b := by
  omega

theorem chain {m : ℕ} (t s : ℕ → ℕ) (first : 0 < t 0)
    (adjacent : ∀ j, j < m →
      t j ≠ t (j+1) ∧ t j ≠ s j ∧ t j ≤ max (t (j+1)) (s j) ∧ s j ≤ max (t j) (t (j+1))) :
    m+1 ≤ t m := by
  induction m with
  | zero => exact first
  | succ k ih =>
    obtain ⟨h, g, h1, h2⟩ := adjacent k (Nat.lt_succ_self k)
    exact Nat.succ_le_of_lt (lt_of_le_of_lt (ih fun j hj =>
      adjacent j (Nat.lt_succ_of_lt hj)) (before h g h1 h2))

#print axioms reverse
#print axioms lower
#print axioms stuck
#print axioms before
#print axioms chain
end Broadcast
