import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.Combinatorics.Pigeonhole
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
An exact local map for the controlled four-party tensor, over the rationals.
The coordinate alphabet has size d+1. The input resource is shared by the
two readers and a single other site. The fourth site has the identity map.
See the extraction note for the precise scope of this file.
-/
noncomputable section
namespace Extraction
open Finset
open scoped BigOperators

abbrev Word (k d : ℕ) := Fin k → Fin (d+1)
abbrev Grid (k d : ℕ) := Fin k → Fin (2*(2*d)+1)

variable {k d : ℕ}

def dotN (x y : Word k d) : ℕ := ∑ i, (x i).val * (y i).val

theorem dot_bound (x y : Word k d) : dotN x y ≤ k*d^2 := by
  calc
    dotN x y ≤ ∑ _ : Fin k, d*d := by
      apply sum_le_sum
      intro i _
      exact Nat.mul_le_mul (Nat.le_of_lt_succ (x i).isLt) (Nat.le_of_lt_succ (y i).isLt)
    _ = k*d^2 := by simp [sq]

theorem choose_fiber (H : Type) [Fintype H] (f : Word k d → ℕ)
    (bound : ∀ w, f w ≤ k*d^2)
    (h : (k*d^2+1)*Fintype.card H ≤ (d+1)^k) :
    ∃ e : H ↪ Word k d, ∀ i j, f (e i) = f (e j) := by
  classical
  let s := (univ : Finset (Word k d))
  let t := range (k*d^2+1)
  have inside : ∀ w ∈ s, f w ∈ t := fun w _ => mem_range.mpr (Nat.lt_succ_of_le (bound w))
  have pos : t.Nonempty := ⟨0, mem_range.mpr (Nat.succ_pos _)⟩
  have cond : t.card * Fintype.card H ≤ s.card := by
    simpa [s, t, Word, Fintype.card_fun] using h
  obtain ⟨y, _, hy⟩ := exists_le_card_fiber_of_mul_le_card_of_maps_to inside pos cond
  let fiber := {w ∈ s | f w = y}
  have le : Fintype.card H ≤ Fintype.card fiber := by
    rw [Fintype.card_coe]
    exact hy
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le le
  refine ⟨e.trans (Function.Embedding.subtype _), fun i j => ?_⟩
  exact ((mem_filter.mp (e i).property).2).trans (mem_filter.mp (e j).property).2.symm

def dotZ (x y : Word k d) : ℤ := ∑ i, ((x i).val : ℤ) * (y i).val

theorem dot_cast (x y : Word k d) : dotZ x y = (dotN x y : ℤ) := by
  simp [dotZ, dotN]

/-- Strict convexity at one point of a lattice sphere. -/
theorem rigid (h g v w : Word k d)
    (radius : dotN h h = dotN g g) (slice : dotN h v = dotN h w)
    (eqn : ∀ i, (g i).val + (v i).val = (h i).val + (w i).val) :
    h = g ∧ v = w := by
  have r : dotZ h h = dotZ g g := by rw [dot_cast, dot_cast, radius]
  have s : dotZ h v = dotZ h w := by rw [dot_cast, dot_cast, slice]
  have a : dotZ h g + dotZ h v = dotZ h h + dotZ h w := by
    unfold dotZ
    rw [← sum_add_distrib, ← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    rw [← mul_add, ← mul_add]
    exact congrArg _ (show ((g i).val : ℤ) + (v i).val = (h i).val + (w i).val by
      have hi := eqn i
      omega)
  have van : ∑ i, (((h i).val : ℤ) - (g i).val)^2 = 0 := by
    have q : ∑ i, (((h i).val : ℤ) - (g i).val)^2 =
        dotZ h h + dotZ g g - 2 * dotZ h g := by
      unfold dotZ
      rw [← sum_add_distrib, mul_sum, ← sum_sub_distrib]
      apply sum_congr rfl
      intro i _
      ring
    rw [q]
    omega
  have all := (sum_eq_zero_iff_of_nonneg
    (s := univ) (f := fun i => (((h i).val : ℤ) - (g i).val)^2)
    (fun _ _ => sq_nonneg _)).mp van
  have hg : h = g := by
    funext i
    apply Fin.ext
    have hi := all i (mem_univ _)
    have z : ((h i).val : ℤ) - (g i).val = 0 := by nlinarith
    omega
  refine ⟨hg, ?_⟩
  subst g
  funext i
  exact Fin.ext (Nat.add_left_cancel (eqn i))

/-- A row of the inverse Vandermonde matrix extracts one coefficient. -/
theorem moments (b : ℕ) :
    ∃ w : Fin (2*b+1) → ℚ, ∀ e : ℕ, e ≤ 2*b →
      ∑ l : Fin (2*b+1), w l * (l.val : ℚ)^e = if e = b then 1 else 0 := by
  let f : Fin (2*b+1) → ℚ := fun i => (i.val : ℚ)
  let V := Matrix.vandermonde f
  have inj : Function.Injective f := by
    intro i j eq
    apply Fin.ext
    unfold f at eq
    exact_mod_cast eq
  have hu : IsUnit V.det := isUnit_iff_ne_zero.mpr
    (Matrix.det_vandermonde_ne_zero_iff.mpr inj)
  let j : Fin (2*b+1) := ⟨b, by omega⟩
  refine ⟨fun l => V⁻¹ j l, ?_⟩
  intro e he
  let i : Fin (2*b+1) := ⟨e, by omega⟩
  have z := congrArg (fun X => X j i) (Matrix.nonsing_inv_mul V hu)
  simpa [Matrix.mul_apply, Matrix.one_apply, V, Matrix.vandermonde_apply,
    f, i, j, Fin.ext_iff, eq_comm] using z


/-- Tensor product of the moment identities. The three factors on each
    evaluation index will be applied separately at the three sites. -/
theorem sieve (k d : ℕ) :
    ∃ U V W : (Fin k → ℕ) → Grid k d → ℚ,
    ∀ a b c : Fin k → ℕ, (∀ i, a i + b i + c i ≤ 2*(2*d)) →
      ∑ l, U a l * V b l * W c l =
        if ∀ i, a i + b i + c i = 2*d then 1 else 0 := by
  classical
  obtain ⟨w, hw⟩ := moments (2*d)
  refine ⟨fun a l => ∏ i, w (l i) * ((l i).val : ℚ)^(a i),
    fun b l => ∏ i, ((l i).val : ℚ)^(b i),
    fun c l => ∏ i, ((l i).val : ℚ)^(c i), ?_⟩
  intro a b c hd
  let f (i : Fin k) (j : Fin (2*(2*d)+1)) := w j * (j.val : ℚ)^(a i + b i + c i)
  trans ∏ i, ∑ j, f i j
  · rw [Fintype.prod_sum f]
    apply sum_congr rfl
    intro l _
    rw [← prod_mul_distrib, ← prod_mul_distrib]
    apply prod_congr rfl
    intro i _
    simp only [f, pow_add, mul_assoc]
  · have hs : ∀ i, ∑ j, f i j = if a i + b i + c i = 2*d then 1 else 0 :=
      fun i => hw _ (hd i)
    split
    · rename_i h
      apply prod_eq_one
      intro i _
      rw [hs, if_pos (h i)]
    · rename_i h
      obtain ⟨i, hi⟩ := not_forall.mp h
      exact prod_eq_zero (mem_univ i) (by rw [hs, if_neg hi])

/-- The exact local identity. h is the shared input letter. v and w are
    private outputs, g is the extra output at the third site. -/
def Kernel (H L : Type) [Fintype L] [DecidableEq H] : Prop :=
  ∃ A B : H → H → L → ℚ, ∃ D : H → L → ℚ, ∀ h v w g,
    ∑ l, A h v l * B h w l * D g l = if h = g ∧ v = w then 1 else 0

theorem kernel (H : Type) [Fintype H] [DecidableEq H]
    (fit : (k*d^2+1)*Fintype.card H ≤ (d+1)^k) :
    Kernel H (Grid k d) := by
  classical
  obtain ⟨code, rad⟩ := choose_fiber H (fun w => dotN w w) (fun w => dot_bound w w) fit
  have ex : ∀ h : H, ∃ e : H ↪ Word k d, ∀ i j, dotN (code h) (e i) = dotN (code h) (e j) :=
    fun h => choose_fiber H (dotN (code h)) (dot_bound (code h)) fit
  choose priv slices using ex
  obtain ⟨U,V,W,hs⟩ := sieve k d
  let a (h v : H) (i : Fin k) := d - (code h i).val + (priv h v i).val
  let b (h w : H) (i : Fin k) := d - (priv h w i).val
  let c (g : H) (i : Fin k) := (code g i).val
  refine ⟨fun h v => U (a h v), fun h w => V (b h w), fun g => W (c g), ?_⟩
  intro h v w g
  have cap : ∀ i, a h v i + b h w i + c g i ≤ 2*(2*d) := by
    intro i
    have hc := (code g i).isLt
    have hv := (priv h v i).isLt
    dsimp only [a, b, c]
    omega
  rw [hs _ _ _ cap]
  have iff1 : (∀ i, a h v i + b h w i + c g i = 2*d) ↔ h = g ∧ v = w := by
    constructor
    · intro h0
      have he := rigid (code h) (code g) (priv h v) (priv h w) (rad h g) (slices h v w)
        (by
          intro i
          have e := h0 i
          have hh := (code h i).isLt
          have hw := (priv h w i).isLt
          dsimp only [a,b,c] at e
          omega)
      exact ⟨code.injective he.1, (priv h).injective he.2⟩
    · rintro ⟨rfl,rfl⟩ i
      have hh := (code h i).isLt
      have hv := (priv h v i).isLt
      dsimp only [a,b,c]
      omega
  simp only [iff1]

variable {H Y L X Z S V : Type}

theorem Kernel.pad [Fintype L] [Fintype S] [DecidableEq H] (m : Kernel H L)
    (le : Fintype.card L ≤ Fintype.card S) : Kernel H S := by
  classical
  obtain ⟨A,B,D,hk⟩ := m
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le le
  refine ⟨fun h v s => ∑ l, if e l = s then A h v l else 0,
    fun h w => Function.extend e (B h w) 0, fun g => Function.extend e (D g) 0, ?_⟩
  intro h v w g
  simp only [sum_mul]
  rw [sum_comm, ← hk h v w g]
  apply sum_congr rfl
  intro l _
  simp [ite_mul, e.injective.extend_apply]

/-- Write the input as sum C(h,y) |h,s>|h,s>|y,s>|y>, summing h,y,s.
    The output is sum |v>|v>|y>|y>, summing v,y. B never changes y, and
    the fourth map is the identity, so it suffices to check each y separately.
    A, A' and D are exactly the coefficients of the first three linear maps. -/
def Extract [Fintype H] (C : H → Y → ℚ) (S V : Type) [Fintype S] [DecidableEq V] : Prop :=
  ∃ A A' : H → S → V → ℚ, ∃ D : Y → S → ℚ, ∀ y v w,
    ∑ h, ∑ s, C h y * A h s v * A' h s w * D y s = if v = w then 1 else 0

/-- Algebraic composition. The output h at three sites is reused, including
    the coherent sum at the third site, with no test of the internal data. -/
theorem prepend [Fintype H] [Fintype L] [Fintype X] [Fintype S]
    [DecidableEq H] [DecidableEq V]
    (C : H → Y → ℚ) (T : X → Z → ℚ) (hc : ∀ h y, C h y ≠ 0)
    (kg : Kernel H L) (ex : Extract T (H × S) V) :
    Extract (fun p : H × X => fun y : Y × Z => C p.1 y.1 * T p.2 y.2)
      (L × S) (H × V) := by
  obtain ⟨a,b,d,hk⟩ := kg
  obtain ⟨A,B,D,he⟩ := ex
  refine ⟨fun p s v => a p.1 v.1 s.1 * A p.2 (p.1,s.2) v.2,
          fun p s w => b p.1 w.1 s.1 * B p.2 (p.1,s.2) w.2,
          fun y s => ∑ g, d g s.1 / C g y.1 * D y.2 (g,s.2), ?_⟩
  rintro ⟨y,z⟩ ⟨i,v⟩ ⟨j,w⟩
  have local_id (x : X) (h : H) (s : S) :
      ∑ l, C h y * T x z * (a h i l * A x (h,s) v) * (b h j l * B x (h,s) w) *
        (∑ g, d g l / C g y * D z (g,s)) =
        if i = j then T x z * A x (h,s) v * B x (h,s) w * D z (h,s) else 0 := by
    simp only [mul_sum]
    rw [sum_comm]
    calc
      _ = ∑ g, (∑ l, a h i l * b h j l * d g l) *
           (C h y * T x z * A x (h,s) v * B x (h,s) w / C g y * D z (g,s)) := by
            apply sum_congr rfl
            intro g _
            rw [sum_mul]
            apply sum_congr rfl
            intro l _
            ring
      _ = _ := by
        by_cases hij : i = j
        · simp only [hk, hij, and_true, ite_mul, one_mul, zero_mul, if_true]
          rw [sum_ite_eq]
          simp only [mem_univ, if_true]
          field_simp [hc h y]
        · simp [hk,hij]
  have ans := he z v w
  simp only [Fintype.sum_prod_type] at ans ⊢
  rw [sum_comm]
  simp_rw [show ∀ h x,
      ∑ l, ∑ s, C h y * T x z * (a h i l * A x (h,s) v) * (b h j l * B x (h,s) w) *
        (∑ g, d g l / C g y * D z (g,s)) =
      ∑ s, if i = j then T x z * A x (h,s) v * B x (h,s) w * D z (h,s) else 0 by
         intro h x
         rw [sum_comm]
         exact sum_congr rfl (fun s _ => local_id x h s)]
  by_cases hij : i = j
  · simpa [hij] using ans
  · simp [hij]

theorem Extract.rename {S' V' : Type} [Fintype H] [Fintype X] [Fintype S] [Fintype S']
    [DecidableEq V] [DecidableEq V'] {C : H → Y → ℚ} (ex : Extract C S V)
    (x : X ≃ H) (y : Z → Y) (s : S' ≃ S) (v : V' ≃ V) :
    Extract (fun h z => C (x h) (y z)) S' V' := by
  obtain ⟨A,B,D,he⟩ := ex
  refine ⟨fun h l i => A (x h) (s l) (v i), fun h l i => B (x h) (s l) (v i),
    fun z l => D (y z) (s l), ?_⟩
  intro z i j
  rw [← show (if v i = v j then (1:ℚ) else 0) = if i = j then 1 else 0 by simp,
      ← he (y z) (v i) (v j)]
  apply Fintype.sum_equiv x
  intro h
  exact Fintype.sum_equiv s _ _ (fun _ => rfl)

def powers (C : H → Y → ℚ) (n : ℕ) (x : Fin n → H) (y : Fin n → Y) : ℚ :=
  ∏ i, C (x i) (y i)

def separate (H : Type) (n : ℕ) : (Fin (n+1) → H) ≃ H × (Fin n → H) :=
  (Fin.consEquiv (fun _ : Fin (n+1) => H)).symm

theorem repeat_blocks (R : Type) [Fintype H] [Fintype R] [Nonempty H]
    [DecidableEq H] (C : H → Y → ℚ) (hc : ∀ h y, C h y ≠ 0)
    (m : Kernel H (H × R)) (n : ℕ) :
    Extract (powers C n) (H × (Fin n → R)) (Fin n → H) := by
  induction n with
  | zero =>
    classical
    let h₀ := Classical.choice (inferInstance : Nonempty H)
    let s₀ : H × (Fin 0 → R) := (h₀, Fin.elim0)
    refine ⟨fun _ _ _ => 1, fun _ _ _ => 1, fun _ s => if s = s₀ then 1 else 0, ?_⟩
    intro y v w
    have eq : v = w := Subsingleton.elim _ _
    simp [eq, powers]
  | succ n ih =>
    have a := prepend C (powers C n) hc m ih
    let e := ((Equiv.refl H).prodCongr (separate R n)).trans
      (Equiv.prodAssoc H R (Fin n → R)).symm
    have b := a.rename (separate H n) (separate Y n) e (separate H n)
    have hp : powers C (n+1) =
        (fun h y => C (separate H n h).1 (separate Y n y).1 *
          powers C n (separate H n h).2 (separate Y n y).2) := by
      funext h y
      exact Fin.prod_univ_succ _
    rwa [hp]

/-- Pick dimension m+4 and side length 2^m. -/
theorem capacity (m : ℕ) (hm : 2 ≤ m) :
    ((m+4)*(2^m - 1)^2 + 1) * 2^(m^2) ≤ (2^m - 1 + 1)^(m+4) := by
  have pos : 1 ≤ (2:ℕ)^m := Nat.one_le_pow m 2 (by decide)
  have small : m+5 ≤ 2^(2*m) := by
    induction m, hm using Nat.le_induction with
    | base => decide
    | succ m _ ih =>
      rw [Nat.mul_succ, pow_add]
      omega
  rw [Nat.sub_add_cancel pos]
  calc
    _ ≤ ((m+5)*(2^m)^2) * 2^(m^2) := by
      apply Nat.mul_le_mul_right
      have sub := Nat.pow_le_pow_left (Nat.sub_le (2^m) 1) 2
      have lo := Nat.pow_le_pow_left pos 2
      nlinarith
    _ ≤ (2^(2*m)*(2^m)^2)*2^(m^2) :=
      Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ small)
    _ = _ := by
      simp only [← pow_mul, ← pow_add]
      congr 1
      ring

def Refill (m : ℕ) := Fin (2^(6*m+8))
abbrev Bits (m : ℕ) := Fin m → Fin 2

instance (m : ℕ) : Fintype (Refill m) := by unfold Refill; infer_instance

theorem enough (m : ℕ) :
    Fintype.card (Grid (m+4) (2^m-1)) ≤ Fintype.card (Bits (m^2) × Refill m) := by
  simp only [Grid, Refill, Bits, Fintype.card_prod, Fintype.card_fun, Fintype.card_fin]
  calc
    _ ≤ (2^(m+2))^(m+4) := by
      apply Nat.pow_le_pow_left
      rw [pow_add]
      have pos : 1 ≤ (2:ℕ)^m := Nat.one_le_pow m 2 (by decide)
      omega
    _ = _ := by
      rw [← pow_mul, ← pow_add]
      congr 1
      ring

/-- The rational maps for m^3 copies of any binary full-support C.
    Both the row letters and the column letters are blocked m by m^2.
    The shared diagonal at the first three sites has 7*m^2+8*m bits. -/
theorem binary_extraction (m : ℕ) (hm : 2 ≤ m)
    (C : Fin 2 → Fin 2 → ℚ) (hc : ∀ i j, C i j ≠ 0) :
    Extract (powers (powers C (m^2)) m)
      (Bits (m^2) × (Fin m → Refill m)) (Fin m → Bits (m^2)) := by
  have fit : ((m+4)*(2^m-1)^2 + 1) * Fintype.card (Bits (m^2)) ≤ (2^m-1+1)^(m+4) := by
    simpa [Bits, Fintype.card_fun] using capacity m hm
  have kg := (kernel (Bits (m^2)) fit).pad (enough m)
  apply repeat_blocks _ _ _ kg
  intro h y
  unfold powers
  exact Finset.prod_ne_zero_iff.mpr (fun _ _ => hc _ _)

theorem bit_counts (m : ℕ) :
    Fintype.card (Bits (m^2) × (Fin m → Refill m)) = 2^(7*m^2+8*m) ∧
    Fintype.card (Fin m → Bits (m^2)) = 2^(m^3) := by
  simp only [Bits, Refill, Fintype.card_prod, Fintype.card_fun, Fintype.card_fin]
  constructor
  · rw [← pow_mul, ← pow_add]
    congr 1
    ring
  · rw [← pow_mul]
    congr 1

#print axioms kernel
#print axioms prepend
#print axioms binary_extraction
#print axioms bit_counts


/-- T_B with B right-invertible gives a diagonal on the first three sites,
    by erasing the fourth and applying D to the third. -/
def RightInv [Fintype Y] [DecidableEq H] (B : H → Y → ℚ) : Prop :=
  ∃ D : Y → H → ℚ, ∀ h g, ∑ y, B h y * D y g = if h = g then 1 else 0

theorem RightInv.pow [Fintype Y] [DecidableEq H] {B : H → Y → ℚ}
    (h : RightInv B) (n : ℕ) : RightInv (powers B n) := by
  classical
  obtain ⟨D,hd⟩ := h
  refine ⟨powers D n, ?_⟩
  intro x g
  unfold powers
  simp_rw [← prod_mul_distrib]
  rw [← Fintype.prod_sum (fun (i : Fin n) (y : Y) => B (x i) y * D y (g i))]
  split
  · rename_i he
    subst g
    exact prod_eq_one (fun i _ => by simp [hd])
  · rename_i he
    have hne : ¬∀ i, x i = g i := fun p => he (funext p)
    obtain ⟨i, hi⟩ := not_forall.mp hne
    exact prod_eq_zero (mem_univ i) (by rw [hd, if_neg hi])

/-- Unassisted input is T_C tensor T_B. The fourth party merely erases
    the letter of the second tensor. The third keeps the first column y
    with amplitude D y r. Thus these are all the possibly nonzero entries. -/
def Pure [Fintype H] [Fintype X] [Fintype Z] (C : H → Y → ℚ)
    (B : X → Z → ℚ) (V : Type) [DecidableEq V] : Prop :=
  ∃ A A' : H → X → V → ℚ, ∃ D : Y → Z → ℚ, ∀ y v w,
    ∑ h, ∑ x, ∑ r, C h y * B x r * A h x v * A' h x w * D y r =
      if v = w then 1 else 0

theorem eliminate_seed [Fintype H] [Fintype S] [Fintype X] [Fintype Z]
    [DecidableEq X] [DecidableEq V] {C : H → Y → ℚ} {B : X → Z → ℚ}
    (e : Extract C S V) (b : RightInv B) (s : X ≃ S) : Pure C B V := by
  obtain ⟨A,A',D,he⟩ := e
  obtain ⟨R,hr⟩ := b
  refine ⟨fun h x => A h (s x), fun h x => A' h (s x),
    fun y r => ∑ g, R r g * D y (s g), ?_⟩
  intro y v w
  rw [← he y v w]
  apply sum_congr rfl
  intro h _
  apply Fintype.sum_equiv s
  intro x
  simp only [mul_sum]
  rw [sum_comm]
  calc
    _ = ∑ g, (∑ r, B x r * R r g) * (C h y * A h (s x) v * A' h (s x) w * D y (s g)) := by
      apply sum_congr rfl
      intro g _
      rw [sum_mul]
      apply sum_congr rfl
      intro r _
      ring
    _ = _ := by simp [hr, ite_mul]

def letter (a : ℚ) (x y : Fin 2) : ℚ := if x = 0 ∧ y = 0 then a else 1

theorem letter_inv (a : ℚ) (ha : a ≠ 1) : RightInv (letter a) := by
  have nz : a-1 ≠ 0 := sub_ne_zero.mpr ha
  refine ⟨fun y x => (if y = x then (if x = 0 then 1 else a) else -1) / (a-1), ?_⟩
  intro h g
  have all : ∀ i : Fin 2, i = 0 ∨ i = 1 := by intro i; omega
  rcases all h with rfl|rfl <;> rcases all g with rfl|rfl <;>
    simp [Fin.sum_univ_two, letter] <;> field_simp <;> ring

/-- No shared input. For a ≠ 0,1 the source consists solely of m^3+7m^2+8m
    copies grouped into two tensor factors. The targets each have dimension
    2^(m^3), by bit_counts. -/
theorem pure_binary (m : ℕ) (hm : 2 ≤ m) (a : ℚ) (ha : a ≠ 0) (ha' : a ≠ 1) :
    Pure (powers (powers (letter a) (m^2)) m) (powers (letter a) (7*m^2+8*m))
      (Fin m → Bits (m^2)) := by
  have hn : ∀ x y, letter a x y ≠ 0 := by
    intro x y
    unfold letter
    split
    · exact ha
    · exact one_ne_zero
  have hs : Fintype.card (Fin (7*m^2+8*m) → Fin 2) =
      Fintype.card (Bits (m^2) × (Fin m → Refill m)) := by
    rw [(bit_counts m).1]
    simp
  exact eliminate_seed (binary_extraction m hm _ hn) ((letter_inv a ha').pow _)
    (Fintype.equivOfCardEq hs)

#print axioms pure_binary

end Extraction
