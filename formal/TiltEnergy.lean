import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Order.BigOperators.Ring.Finset

/-! The compensated densities in the deadline converse.
All sums below are finite. The symbol p denotes the original path law.
Orthogonality of density increments against earlier test functions
enters as the hypothesis hcond. -/
open Finset
noncomputable section
namespace TiltEnergy

variable {Ω : Type} [Fintype Ω]

def ip (p X Y : Ω → ℝ) : ℝ := ∑ w, p w * (X w * Y w)

theorem ip_symm (p X Y : Ω → ℝ) : ip p X Y = ip p Y X := by
  unfold ip
  apply sum_congr rfl
  intro w _
  rw [mul_comm (X w)]

theorem ip_nn (p X : Ω → ℝ) (hp : ∀ w, 0 ≤ p w) : 0 ≤ ip p X X := by
  exact sum_nonneg fun w _ => mul_nonneg (hp w) (mul_self_nonneg _)

theorem cs (p X Y : Ω → ℝ) (hp : ∀ w, 0 ≤ p w) :
    ip p X Y ^ 2 ≤ ip p X X * ip p Y Y := by
  have eq (U V : Ω → ℝ) : ip p U V =
      ∑ w, (Real.sqrt (p w) * U w) * (Real.sqrt (p w) * V w) := by
    apply sum_congr rfl
    intro w _
    rw [mul_mul_mul_comm, Real.mul_self_sqrt (hp w)]
  rw [eq X Y, eq X X, eq Y Y]
  simpa only [sq] using (sum_mul_sq_le_sq_mul_sq univ
    (fun w => Real.sqrt (p w) * X w) (fun w => Real.sqrt (p w) * Y w))

/-- The deep-arm comparison iterated from s to s+k.
Whichever alternative applies, the previous value can always be kept. -/
theorem last_visit (X L : ℕ → ℝ) (hx : ∀ t, 0 ≤ X t)
    (hl : ∀ t, 0 ≤ L t)
    (h : ∀ t, X (t+1) ≤ X t ∨ X (t+1) ≤ 2 * L (t+1)) (s k : ℕ) :
    X (s+k) ≤ X s + 2 * ∑ j ∈ range k, L (s+j+1) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [sum_range_succ, ← Nat.add_assoc]
    have a := hx (s+k)
    have b := hl (s+k+1)
    rcases h (s+k) with e|e <;> linarith

theorem cross (p : Ω → ℝ) (X L : ℕ → Ω → ℝ)
    (hp : ∀ w, 0 ≤ p w) (hx : ∀ i w, 0 ≤ X i w)
    (hl : ∀ i w, 0 ≤ L i w) (le : ∀ i w, L i w ≤ X i w)
    (arm : ∀ i w, X (i+1) w ≤ X i w ∨ X (i+1) w ≤ 2 * L (i+1) w)
    (hcond : ∀ i j, i ≤ j → ip p (X i) (L j) = ip p (X i) (L i))
    (s k : ℕ) :
    ip p (X s) (X (s+k)) ≤ (1+2*(k:ℝ))*ip p (X s) (X s) := by
  have cmp : ip p (X s) (L s) ≤ ip p (X s) (X s) :=
    sum_le_sum fun w _ => mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left (le s w) (hx s w)) (hp w)
  have a : ip p (X s) (X (s+k)) ≤
      ip p (X s) (X s) + 2 * ∑ j ∈ range k, ip p (X s) (L (s+j+1)) := by
    unfold ip
    rw [sum_comm (s := range k), mul_sum, ← sum_add_distrib]
    apply sum_le_sum
    intro w _
    rw [← mul_sum, ← mul_sum]
    have aux := last_visit (fun i => X i w) (fun i => L i w)
      (fun i => hx i w) (fun i => hl i w) (fun i => arm i w) s k
    have z := mul_le_mul_of_nonneg_left aux (mul_nonneg (hp w) (hx s w))
    linarith only [z]
  have b : ∑ j ∈ range k, ip p (X s) (L (s+j+1)) ≤
      ∑ _j ∈ range k, ip p (X s) (X s) := by
    apply sum_le_sum
    intro j _
    rw [hcond s (s+j+1) (by omega)]
    exact cmp
  rw [sum_const, card_range, nsmul_eq_mul] at b
  linarith

def K (i : ℕ) : ℝ := ((i:ℝ)+1) * (3/4:ℝ)^i
def tail (i : ℕ) : ℝ := 4*((i:ℝ)+4)*(3/4:ℝ)^i

theorem bound_K (n : ℕ) : ∑ i ∈ range n, K i ≤ 16 := by
  have a : (∑ i ∈ range n, K i) + tail n = 16 := by
    induction n with
    | zero => simp [tail]; norm_num
    | succ k ih =>
      rw [sum_range_succ, ← ih]
      unfold K tail
      rw [pow_succ, Nat.cast_succ]
      ring
  have b : 0 ≤ tail n := by unfold tail; positivity
  linarith

theorem row (n : ℕ) : ∑ i ∈ range n, K (n-i) ≤ 16 := by
  have a := sum_range_reflect K (n+1)
  rw [Nat.add_sub_cancel, sum_range_succ] at a
  have b : 0 ≤ K (n-n) := by unfold K; positivity
  linarith only [a, b, bound_K (n+1)]

def partialSum (X : ℕ → Ω → ℝ) (n : ℕ) (w : Ω) : ℝ :=
  ∑ i ∈ range n, X i w

theorem expand (p : Ω → ℝ) (X : ℕ → Ω → ℝ) (n : ℕ) :
    ip p (partialSum X (n+1)) (partialSum X (n+1)) =
      ip p (partialSum X n) (partialSum X n) +
      2 * (∑ i ∈ range n, ip p (X i) (X n)) + ip p (X n) (X n) := by
  unfold ip
  rw [sum_comm (s := range n), mul_sum, ← sum_add_distrib, ← sum_add_distrib]
  apply sum_congr rfl
  intro w _
  unfold partialSum
  rw [sum_range_succ, ← mul_sum, ← sum_mul]
  ring

theorem energy (p : Ω → ℝ) (X : ℕ → Ω → ℝ) (A : ℝ) (ha : 0 ≤ A)
    (cov : ∀ i j, i ≤ j → ip p (X i) (X j) ≤ A * K (j-i)) (n : ℕ) :
    ip p (partialSum X n) (partialSum X n) ≤ 33*A*(n:ℝ) := by
  induction n with
  | zero => simp [ip, partialSum]
  | succ n ih =>
    have c : ∑ i ∈ range n, ip p (X i) (X n) ≤ A*16 := by
      apply le_trans _ (mul_le_mul_of_nonneg_left (row n) ha)
      rw [mul_sum]
      exact sum_le_sum fun i hi => cov i n (le_of_lt (mem_range.mp hi))
    have d := cov n n le_rfl
    simp [K] at d
    rw [expand, Nat.cast_succ]
    linarith

theorem charge (p : Ω → ℝ) (X : ℕ → Ω → ℝ) (D : Ω → ℝ) (A : ℝ)
    (hp : ∀ w, 0 ≤ p w) (ha : 0 ≤ A)
    (cov : ∀ i j, i ≤ j → ip p (X i) (X j) ≤ A * K (j-i)) (n : ℕ) :
    (∑ i ∈ range n, ip p (X i) D)^2 ≤ 33*A*(n:ℝ) * ip p D D := by
  have a : ∑ i ∈ range n, ip p (X i) D = ip p (partialSum X n) D := by
    unfold ip partialSum
    rw [sum_comm]
    apply sum_congr rfl
    intro w _
    rw [← mul_sum, ← sum_mul]
  rw [a]
  exact (cs p _ _ hp).trans (mul_le_mul_of_nonneg_right
    (energy p X A ha cov n) (ip_nn p D hp))

def normalized (r : ℝ) (X : ℕ → Ω → ℝ) (t : ℕ) (w : Ω) := r^t * X t w

theorem kernel (p : Ω → ℝ) (X : ℕ → Ω → ℝ) (A r : ℝ)
    (ha : 0 ≤ A) (hr : 0 ≤ r) (hr2 : 2*r^2 = 1)
    (diag : ∀ i, ip p (X i) (X i) ≤ A * 2^i)
    (corr : ∀ i k, ip p (X i) (X (i+k)) ≤ (1+2*(k:ℝ))*ip p (X i) (X i))
    (i j : ℕ) (h : i ≤ j) :
    ip p (normalized r X i) (normalized r X j) ≤ 2*A * K (j-i) := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le h
  have hr3 : r ≤ 3/4 := by nlinarith
  have eq : ip p (normalized r X i) (normalized r X (i+k)) =
      (r^i*r^(i+k)) * ip p (X i) (X (i+k)) := by
    unfold ip normalized
    rw [mul_sum]
    apply sum_congr rfl
    intro w _
    ring
  have one : 2^i * (r^i * r^i) = 1 := by
    rw [← mul_pow, ← mul_pow, ← sq, hr2, one_pow]
  rw [eq, Nat.add_sub_cancel_left]
  calc
    _ ≤ (r^i*r^(i+k)) * ((1+2*(k:ℝ))*(A * 2^i)) := by
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      exact (corr i k).trans (mul_le_mul_of_nonneg_left (diag i) (by positivity))
    _ = (A*(1+2*(k:ℝ))) * r^k := by
      rw [pow_add]
      calc
        _ = (A*(1+2*(k:ℝ))) * r^k * (2^i * (r^i*r^i)) := by ring
        _ = _ := by rw [one, mul_one]
    _ ≤ 2*A * K k := by
      unfold K
      rw [← mul_assoc]
      apply mul_le_mul _ (pow_le_pow_left₀ hr hr3 k) (by positivity) (by positivity)
      linarith


theorem diagonal (p : Ω → ℝ) (X L : ℕ → Ω → ℝ) (B : ℝ)
    (hp : ∀ w, 0 ≤ p w) (hx : ∀ i w, 0 ≤ X i w)
    (hl : ∀ i w, 0 ≤ L i w)
    (arm : ∀ i w, X (i+1) w ≤ X i w ∨ X (i+1) w ≤ 2 * L (i+1) w)
    (root : ip p (X 0) (X 0) ≤ 8*B)
    (mean : ∀ i, ∑ w, p w * L i w = 1)
    (cap : ∀ i w, L i w ≤ B * 2^i) (t : ℕ) :
    ip p (X t) (X t) ≤ 8*B * 2^t := by
  induction t with
  | zero => simpa
  | succ t ih =>
    have sqr (w : Ω) : X (t+1) w * X (t+1) w ≤ X t w * X t w +
        4*(B*2^(t+1)) * L (t+1) w := by
      have a := hx (t+1) w
      have b := hl (t+1) w
      have c := cap (t+1) w
      rcases arm t w with h|h
      · nlinarith only [mul_self_le_mul_self a h, mul_nonneg (b.trans c) b]
      · nlinarith only [mul_self_le_mul_self a h, sq_nonneg (X t w),
          mul_le_mul_of_nonneg_right c b]
    have tot : ip p (X (t+1)) (X (t+1)) ≤ ip p (X t) (X t) +
        4*(B*2^(t+1)) * ∑ w, p w * L (t+1) w := by
      unfold ip
      rw [mul_sum, ← sum_add_distrib]
      apply sum_le_sum
      intro w _
      rw [mul_left_comm (4 * _), ← mul_add]
      exact mul_le_mul_of_nonneg_left (sqr w) (hp w)
    rw [mean, mul_one, pow_succ] at tot
    rw [pow_succ]
    linarith
#print axioms diagonal

#print axioms cs
#print axioms last_visit
#print axioms cross
#print axioms bound_K
#print axioms row
#print axioms expand
#print axioms energy
#print axioms charge
#print axioms kernel
end TiltEnergy
