import Extraction
import Mathlib.RingTheory.RootsOfUnity.Complex

/-!
The Fourier block of the LOCC protocol. The three local arrays are
unnormalized: rows within each direct summand have squared norm L.
The proof verifies the row tests, all output coefficients and the probability
for the normalized block. It works at arbitrary finite dimensions.
-/

noncomputable section
namespace FourierBlock

open Finset Extraction
open scoped ComplexConjugate

variable {k d m : ℕ} {z : ℂ}

lemma unit_conj {x : ℂ} (hx : ‖x‖ = 1) : x * conj x = 1 := by
  rw [Complex.mul_conj, Complex.normSq_eq_norm_sq, hx]
  simp

lemma wave_sum {r : ℂ} (hr : r^m = 1) (hne : r ≠ 1) :
    (∑ l : Fin m, r^l.val) = 0 := by
  rw [Fin.sum_univ_eq_sum_range (fun i => r^i)]
  have h := mul_geom_sum r m
  rw [hr, sub_self] at h
  exact (mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr hne)

lemma orthogonal_column (hz : IsPrimitiveRoot z m) {a b : ℕ} (ha : a < m) (hb : b < m) :
    (∑ l : Fin m, (z^a)^l.val * conj ((z^b)^l.val)) =
      if a = b then (m : ℂ) else 0 := by
  have one : z^b * conj (z^b) = 1 := unit_conj (by
    rw [norm_pow, hz.norm'_eq_one (by omega), one_pow])
  simp_rw [map_pow (starRingEnd ℂ) (z^b), ← mul_pow]
  split
  · rename_i h
    subst a
    simp only [one, one_pow]
    simp
  · rename_i h
    apply wave_sum
    · have root (n : ℕ) : (z^n)^m = 1 := by
        rw [← pow_mul, Nat.mul_comm, pow_mul, hz.pow_eq_one, one_pow]
      rw [mul_pow, root, ← map_pow, root, map_one, one_mul]
    · intro eq
      have hn : conj (z^b) ≠ 0 := by
        intro hk
        rw [hk, mul_zero] at one
        exact zero_ne_one one
      exact h (hz.pow_inj ha hb (mul_right_cancel₀ hn (eq.trans one.symm)))

abbrev Label (k m : ℕ) := Fin k → Fin m
abbrev Vec (k : ℕ) := Fin k → ℕ

def wave (z : ℂ) (x : Vec k) (l : Label k m) : ℂ := ∏ i, (z^(x i))^(l i).val

def coords (u : Word k d) : Vec k := fun i => (u i).val

lemma wave_norm (hz : IsPrimitiveRoot z m) (hm : 0 < m) (x : Vec k) (l : Label k m) :
    ‖wave z x l‖ = 1 := by
  simp [wave, norm_prod, norm_pow, hz.norm'_eq_one hm.ne']

lemma wave_add (a b : Vec k) (l : Label k m) :
    wave z (a + b) l = wave z a l * wave z b l := by
  simp only [wave, Pi.add_apply, pow_add, mul_pow, prod_mul_distrib]

lemma wave_orthogonal (hz : IsPrimitiveRoot z m) {x y : Vec k}
    (hx : ∀ i, x i < m) (hy : ∀ i, y i < m) :
    (∑ l : Label k m, wave z x l * conj (wave z y l)) =
      if x = y then (Fintype.card (Label k m) : ℂ) else 0 := by
  unfold wave
  simp_rw [map_prod, ← prod_mul_distrib]
  rw [← Fintype.prod_sum (fun (i : Fin k) (t : Fin m) =>
    (z^(x i))^t.val * conj ((z^(y i))^t.val))]
  split
  · rename_i h
    subst y
    trans ∏ _i : Fin k, (m : ℂ)
    · apply prod_congr rfl
      intro i _
      rw [orthogonal_column hz (hx i) (hx i), if_pos rfl]
    · simp [Label]
  · rename_i he
    have hne : ¬ ∀ i, x i = y i := fun p => he (funext p)
    obtain ⟨i, hi⟩ := not_forall.mp hne
    exact prod_eq_zero (mem_univ i) (by rw [orthogonal_column hz (hx i) (hy i), if_neg hi])

variable {H : Type} [DecidableEq H]

def Rows {D L : Type} [DecidableEq D] [Fintype L] (p : D → L → ℂ) : Prop :=
  ∀ a b, ∑ l, p a l * conj (p b l) = if a = b then (Fintype.card L : ℂ) else 0

lemma wave_rows (hz : IsPrimitiveRoot z m) (hm : 2*d < m) (u : H ↪ Word k d) :
    Rows (fun (i : H) (l : Label k m) => wave z (coords (u i)) l) := by
  have h : ∀ a i, coords (u a) i < m := by
    intro a i
    unfold coords
    have := (u a i).isLt
    omega
  intro a b
  rw [wave_orthogonal hz (h a) (h b)]
  have iff : coords (u a) = coords (u b) ↔ a = b := by
    refine ⟨fun eq => u.injective ?_, by intro eq; rw [eq]⟩
    exact funext fun i => Fin.ext (congrFun eq i)
  simp only [iff]

lemma Rows.times {L : Type} [Fintype L] {p : H → L → ℂ} (hp : Rows p)
    (a : H → ℂ) (b : L → ℂ) (ha : ∀ i, ‖a i‖ = 1) (hb : ∀ l, ‖b l‖ = 1) :
    Rows (fun i l => a i * p i l * b l) := by
  intro i j
  calc
    _ = (a i * conj (a j)) * ∑ l, p i l * conj (p j l) := by
      rw [mul_sum]
      apply sum_congr rfl
      intro l _
      simp only [map_mul]
      calc
        _ = (a i * conj (a j)) * (p i l * conj (p j l)) * (b l * conj (b l)) := by ac_rfl
        _ = _ := by rw [unit_conj (hb l), mul_one]
    _ = _ := by
      rw [hp i j]
      split
      · rename_i he
        subst j
        rw [unit_conj (ha i), one_mul]
      · exact mul_zero _

lemma Rows.conjugate {L : Type} [Fintype L] {p : H → L → ℂ} (hp : Rows p) :
    Rows (fun i l => conj (p i l)) := by
  intro i j
  simp only [starRingEnd_self_apply, mul_comm (conj _)]
  rw [hp j i]
  simp only [eq_comm]

/-- The rows of each matrix are indexed by the new symbol and its
    columns by the common input. Different fixed h or y use disjoint
    direct summands in the corresponding laboratory. -/
def Block (C : H → H → ℂ) (L : Type) [Fintype L] : Prop :=
  ∃ A B D : H → H → L → ℂ,
    (∀ h, Rows (A h)) ∧ (∀ h, Rows (B h)) ∧ (∀ y, Rows (D y)) ∧
    ∀ h i j g y,
    (∑ l, C h y * A h i l * B h j l * D y g l) =
      if h = g ∧ i = j then (Fintype.card L : ℂ) else 0

theorem fourier_block [Fintype H] (C : H → H → ℂ) (hc : ∀ i j, ‖C i j‖ = 1)
    (fit : (k*d^2+1)*Fintype.card H ≤ (d+1)^k)
    (hm : 2*d < m) : Block C (Label k m) := by
  classical
  obtain ⟨code, rad⟩ := choose_fiber H (fun w => dotN w w) (fun w => dot_bound w w) fit
  have ex : ∀ h : H, ∃ e : H ↪ Word k d, ∀ i j, dotN (code h) (e i) = dotN (code h) (e j) :=
    fun h => choose_fiber H (dotN (code h)) (dot_bound (code h)) fit
  choose priv slices using ex
  let z := Complex.exp (2 * Real.pi * Complex.I / m)
  have hz : IsPrimitiveRoot z m := Complex.isPrimitiveRoot_exp m (by omega)
  let R (u : Word k d) (l : Label k m) := wave z (coords u) l
  refine ⟨fun h i l => 1 * R (priv h i) l * conj (R (code h) l),
    fun h j l => conj (R (priv h j) l), fun y g l => conj (C g y) * R (code g) l * 1,
    ?_, ?_, ?_, ?_⟩
  · intro h
    exact (wave_rows hz hm (priv h)).times (fun _ => 1) (fun l => conj (R (code h) l))
      (by simp) (fun l => by rw [Complex.norm_conj]; exact wave_norm hz (by omega) _ _)
  · intro h
    exact (wave_rows hz hm (priv h)).conjugate
  · intro y
    exact (wave_rows hz hm code).times (fun g => conj (C g y)) (fun _ => 1)
      (fun i => by rw [Complex.norm_conj, hc]) (by simp)
  intro h i j g y
  let x := coords (code g) + coords (priv h i)
  let w := coords (code h) + coords (priv h j)
  have cap : ∀ (u v : Word k d) t, (coords u + coords v) t < m := by
    intro u v t
    have hu := (u t).isLt
    have hv := (v t).isLt
    simp only [Pi.add_apply, coords]
    omega
  have test : x = w ↔ h = g ∧ i = j := by
    constructor
    · intro he
      have eq := rigid (code h) (code g) (priv h i) (priv h j) (rad h g) (slices h i j)
        (fun t => congrFun he t)
      exact ⟨code.injective eq.1, (priv h).injective eq.2⟩
    · rintro ⟨rfl, rfl⟩
      rfl
  calc
    _ = (C h y * conj (C g y)) * ∑ l : Label k m, wave z x l * conj (wave z w l) := by
      rw [mul_sum]
      apply sum_congr rfl
      intro l _
      simp only [x, w, R, wave_add, map_mul, one_mul, mul_one]
      ac_rfl
    _ = _ := by
      rw [wave_orthogonal hz (cap _ _) (cap _ _), if_congr test rfl rfl]
      split
      · rename_i ht
        rw [ht.1, unit_conj (hc g y), one_mul]
      · exact mul_zero _

variable [Fintype H]

/-- The four square-root normalizations on the common register (source
    and three filters) give L². N is the source block normalization. -/
theorem normalization [Nonempty H] (N L : ℕ) (hN : N = Fintype.card H) (hl : 0 < L)
    (f : H → H → H → H → H → ℂ)
    (coeff : ∀ h i j g y, f h i j g y = if h = g ∧ i = j then (L : ℂ) else 0) :
    (∑ h, ∑ i, ∑ j, ∑ g, ∑ y, ‖f h i j g y / ((N : ℂ) * (L : ℂ)^2)‖^2) =
      (N : ℝ) / (L : ℝ)^2 := by
  subst N
  have pos : (0:ℝ) < Fintype.card H := by positivity
  have hp : (0:ℝ) < L := by positivity
  simp only [coeff, norm_div, norm_mul, norm_pow, Complex.norm_natCast,
    apply_ite norm, norm_zero, ite_div, zero_div, ite_pow, zero_pow (by decide : 2 ≠ 0)]
  simp [ite_and, sum_ite_irrel]
  field_simp

theorem grid_capacity (q s : ℕ) (hq : 2 ≤ q) (hs : 2 ≤ s) :
    ((s+4)*(q^s-1)^2+1)*q^(s^2) ≤ (q^s-1+1)^(s+4) := by
  have pos : 1 ≤ q^s := Nat.one_le_pow s q (by omega)
  have small : s+5 ≤ 2^(2*s) := by
    clear pos
    induction s, hs using Nat.le_induction with
    | base => decide
    | succ s _ ih =>
      rw [Nat.mul_succ, pow_add]
      omega
  have sm := small.trans (Nat.pow_le_pow_left hq _)
  rw [Nat.sub_add_cancel pos]
  calc
    _ ≤ ((s+5)*(q^s)^2) * q^(s^2) := by
      apply Nat.mul_le_mul_right
      have sub := Nat.pow_le_pow_left (Nat.sub_le (q^s) 1) 2
      have lo := Nat.pow_le_pow_left pos 2
      nlinarith
    _ ≤ (q^(2*s)*(q^s)^2)*q^(s^2) :=
      Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ sm)
    _ = _ := by
      simp only [← pow_mul, ← pow_add]
      congr 1
      ring

abbrev Resource (q s : ℕ) := Label (s+4) (q^(s+1))

theorem parameters (q s : ℕ) (hq : 2 ≤ q) (hs : 2 ≤ s)
    (hn : Fintype.card H = q^(s^2))
    (C : H → H → ℂ) (hc : ∀ i j, ‖C i j‖ = 1) :
    Block C (Resource q s) ∧ Fintype.card (Resource q s) = q^(s^2+5*s+4) := by
  constructor
  · apply fourier_block (d := q^s-1) C hc
    · rw [hn]
      exact grid_capacity q s hq hs
    · rw [pow_succ]
      have h := Nat.mul_le_mul_left (q^s) hq
      have pos := Nat.one_le_pow s q (by omega)
      omega
  · simp only [Resource, Label, Fintype.card_fun, Fintype.card_fin]
    rw [← pow_mul]
    congr 1
    ring

#print axioms fourier_block
#print axioms normalization
#print axioms parameters

end FourierBlock
