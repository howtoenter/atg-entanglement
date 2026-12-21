import Endpoint
import Mathlib.Analysis.SpecificLimits.Normed

/-!
Finite-polynomial interpolation for the filter estimates in the routing paper.
Each spectral projector has an independent phase and each factor is used
at most once per monomial. We use the Fourier transform of large powers.
This proof needs no strip regularity or complex analytic continuation.
-/
open Finset Filter Topology FourierBlock
open scoped ComplexConjugate
noncomputable section
namespace FilterInterpolation

variable {I J : Type} [Fintype I] [Fintype J] {k n : ℕ}
abbrev Digits (k n : ℕ) := Fin k → Fin (n+1)
abbrev Exp (I : Type) (k : ℕ) := I → Digits k 1

def tally (e : Exp I k) (u : Fin n → I) : Digits k n :=
  fun j => ⟨∑ i, (e (u i) j).val, by
    have h : ∑ i, (e (u i) j).val ≤ ∑ _ : Fin n, 1 :=
      sum_le_sum fun i _ => Nat.le_of_lt_succ (e (u i) j).isLt
    simpa using Nat.lt_succ_of_le h⟩

def weight (r : Fin k → ℝ) (t : Vec k) := ∏ j, r j ^ t j

def coeff (c : I → ℂ) (e : Exp I k) (t : Digits k n) : ℂ :=
  ∑ u : Fin n → I, if tally e u = t then ∏ i, c (u i) else 0

omit [Fintype I] in
theorem weight_prod (r : Fin k → ℝ) (e : Exp I k) (u : Fin n → I) :
    ∏ i, weight r (coords (e (u i))) = weight r (coords (tally e u)) := by
  unfold weight coords tally
  rw [Finset.prod_comm]
  refine prod_congr rfl fun j _ => ?_
  rw [prod_pow_eq_pow_sum]

omit [Fintype I] in
theorem wave_prod (e : Exp I k) (u : Fin n → I) (z : ℂ) (l : Digits k n) :
    ∏ i, wave z (coords (e (u i))) l = wave z (coords (tally e u)) l := by
  unfold wave coords tally
  rw [Finset.prod_comm]
  refine prod_congr rfl fun j _ => ?_
  rw [prod_pow, prod_pow_eq_pow_sum]

def value (c : I → ℂ) (e : Exp I k) (r : Fin k → ℝ) (z : ℂ) (l : Digits k n) : ℂ :=
  ∑ i, c i * (weight r (coords (e i)) : ℂ) * wave z (coords (e i)) l

lemma expand (c : I → ℂ) (e : Exp I k) (r : Fin k → ℝ) (z : ℂ) (l : Digits k n) :
    (value c e r z l)^n = ∑ u : Fin n → I, (∏ i, c (u i)) *
      (weight r (coords (tally e u)) : ℂ) * wave z (coords (tally e u)) l := by
  let f (i : I) := c i * (weight r (coords (e i)) : ℂ) * wave z (coords (e i)) l
  have h := Fintype.prod_sum (fun (_ : Fin n) (i : I) => f i)
  rw [prod_const, card_univ, Fintype.card_fin] at h
  refine h.trans ?_
  refine sum_congr rfl fun u _ => ?_
  simp only [f, prod_mul_distrib, ← Complex.ofReal_prod, weight_prod, wave_prod]

lemma separate (c : I → ℂ) (e : Exp I k) (r : Fin k → ℝ)
    {z : ℂ} (hz : IsPrimitiveRoot z (n+1)) (t : Digits k n) :
    (∑ l : Digits k n, (value c e r z l)^n * conj (wave z (coords t) l)) =
    coeff c e t * (weight r (coords t) : ℂ) * (Fintype.card (Digits k n) : ℂ) := by
  simp_rw [expand, sum_mul]
  rw [sum_comm]
  unfold coeff
  rw [sum_mul, sum_mul]
  refine sum_congr rfl fun u _ => ?_
  simp_rw [mul_assoc, ← mul_sum]
  have hs := wave_orthogonal hz (x := coords (tally e u)) (y := coords t)
    (fun j => (tally e u j).isLt) (fun j => (t j).isLt)
  have he : coords (tally e u) = coords t ↔ tally e u = t :=
    ⟨fun h => funext fun j => Fin.ext (congrFun h j), by intro h; rw [h]⟩
  rw [hs]
  simp only [he]
  by_cases h : tally e u = t
  · simp [h]
  · simp [h]

lemma coefficient_bound (c : I → ℂ) (e : Exp I k) (r : Fin k → ℝ) (b : ℝ)
    {z : ℂ} (hz : IsPrimitiveRoot z (n+1))
    (bound : ∀ l : Digits k n, ‖value c e r z l‖^2 ≤ b) (t : Digits k n) :
    (‖coeff c e t‖ * ‖weight r (coords t)‖)^2 ≤ b^n := by
  let m : ℝ := Fintype.card (Digits k n)
  have pm : 0 < m := by unfold m; exact_mod_cast Fintype.card_pos
  let term (l : Digits k n) := (value c e r z l)^n * conj (wave z (coords t) l)
  have cal (l : Digits k n) : ‖term l‖^2 ≤ b^n := by
    simp only [term, norm_mul, Complex.norm_conj, wave_norm hz (Nat.succ_pos _),
      mul_one, norm_pow]
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    exact pow_le_pow_left₀ (sq_nonneg _) (bound l) n
  have b1 : ‖∑ l, term l‖^2 ≤ m^2 * b^n := by
    obtain ⟨l, _, hl⟩ := exists_max_image univ (fun i => ‖term i‖)
      (univ_nonempty : (univ : Finset (Digits k n)).Nonempty)
    have h : ‖∑ i, term i‖ ≤ m*‖term l‖ := calc
      _ ≤ ∑ i, ‖term i‖ := norm_sum_le _ _
      _ ≤ ∑ _ : Digits k n, ‖term l‖ := sum_le_sum hl
      _ = _ := by simp [m]
    apply (pow_le_pow_left₀ (norm_nonneg _) h 2).trans
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_left (cal l) (sq_nonneg _)
  change ‖∑ l, (value c e r z l)^n * conj (wave z (coords t) l)‖^2 ≤ _ at b1
  rw [separate c e r hz, norm_mul, norm_mul, Complex.norm_real,
    Complex.norm_natCast, mul_comm, mul_pow] at b1
  exact le_of_mul_le_mul_left b1 (pow_pos pm 2)

lemma product_bound (c : I → ℂ) (e : Exp I k) (r : J → Fin k → ℝ)
    (b : J → ℝ) (bal : ∀ i, ∏ j, r j i = 1)
    (bound : ∀ j (m : ℕ) (z : ℂ), IsPrimitiveRoot z (m+1) →
      ∀ l : Digits k m, ‖value c e (r j) z l‖^2 ≤ b j) (t : Digits k n) :
    ‖coeff c e t‖^(2*Fintype.card J) ≤ (∏ j, b j)^n := by
  let z := Complex.exp (2 * Real.pi * Complex.I / (n+1 : ℕ))
  have hz : IsPrimitiveRoot z (n+1) := Complex.isPrimitiveRoot_exp (n+1) (by omega)
  have w : ∏ j, weight (r j) (coords t) = 1 := by
    unfold weight
    rw [Finset.prod_comm]
    simp_rw [prod_pow, bal, one_pow, prod_const_one]
  have a : ∏ j, ‖weight (r j) (coords t)‖ = 1 := by
    exact (norm_prod _ _).symm.trans (by rw [w, norm_one])
  have h := prod_le_prod (s := univ) (fun _ _ => sq_nonneg _)
    (fun j _ => coefficient_bound c e (r j) (b j) hz (bound j n z hz) t)
  rw [prod_pow, prod_mul_distrib, a, mul_one, prod_const, card_univ, prod_pow,
    ← pow_mul, Nat.mul_comm] at h
  exact h

lemma mass (c : I → ℂ) (e : Exp I k) (n : ℕ) :
    (∑ t : Digits k n, coeff c e t) = (∑ i, c i)^n := by
  unfold coeff
  rw [sum_comm]
  have h := Fintype.prod_sum (fun (_ : Fin n) (i : I) => c i)
  rw [prod_const, card_univ, Fintype.card_fin] at h
  rw [h]
  exact sum_congr rfl fun u _ => Fintype.sum_ite_eq (tally e u) (fun _ => ∏ i, c (u i))

/-- Subexponential losses disappear. This also handles a zero bound. -/
lemma remove_loss {a b : ℝ} (hb : 0 ≤ b) (d : ℕ)
    (h : ∀ n : ℕ, a^n ≤ ((n:ℝ)+1)^d * b^n) : a ≤ b := by
  by_contra! gt
  have ha := hb.trans_lt gt
  have lt : b/a < 1 := (div_lt_one ha).mpr gt
  have lim := tendsto_pow_const_mul_const_pow_of_lt_one d (div_nonneg hb ha.le) lt
  have ev := lim.eventually_lt_const (show (0:ℝ) < 1/2^d by positivity)
  obtain ⟨n, hn, small⟩ := ((eventually_ge_atTop 1).and ev).exists
  have big : 1 ≤ ((n:ℝ)+1)^d * (b/a)^n := by
    rw [div_pow, ← mul_div_assoc, le_div_iff₀ (pow_pos ha n), one_mul]
    exact h n
  have ne : 1 ≤ (n:ℝ) := by exact_mod_cast hn
  have grow : ((n:ℝ)+1)^d ≤ (2*(n:ℝ))^d :=
    pow_le_pow_left₀ (by positivity) (by linarith) _
  have z := big.trans (mul_le_mul_of_nonneg_right grow (pow_nonneg (div_nonneg hb ha.le) _))
  rw [mul_pow, mul_assoc] at z
  exact (not_lt.mpr z) ((lt_div_iff₀' (by positivity : (0:ℝ) < 2^d)).mp small)

/-- Squared-amplitude interpolation with an arbitrary finite list of
equally weighted endpoints. Repeated endpoints implement rational weights.
It is enough to test the indicated finite root grids for each power. -/
theorem interpolate (c : I → ℂ) (e : Exp I k) (r : J → Fin k → ℝ)
    (b : J → ℝ) (hb : ∀ j, 0 ≤ b j) (bal : ∀ i, ∏ j, r j i = 1)
    (bound : ∀ j (m : ℕ) (z : ℂ), IsPrimitiveRoot z (m+1) →
      ∀ l : Digits k m, ‖value c e (r j) z l‖^2 ≤ b j) :
    ‖∑ i, c i‖^(2*Fintype.card J) ≤ ∏ j, b j := by
  apply remove_loss (prod_nonneg (fun j _ => hb j)) (k*(2*Fintype.card J))
  intro n
  obtain ⟨t, _, ht⟩ := exists_max_image univ (fun t : Digits k n => ‖coeff c e t‖)
    univ_nonempty
  have tri : ‖(∑ i, c i)^n‖ ≤ ((n:ℝ)+1)^k * ‖coeff c e t‖ := calc
    _ = ‖∑ v : Digits k n, coeff c e v‖ := by rw [mass]
    _ ≤ ∑ v : Digits k n, ‖coeff c e v‖ := norm_sum_le _ _
    _ ≤ ∑ _ : Digits k n, ‖coeff c e t‖ := sum_le_sum ht
    _ = _ := by simp [Digits]
  rw [norm_pow] at tri
  have a := pow_le_pow_left₀ (by positivity) tri (2*Fintype.card J)
  rw [← pow_mul, Nat.mul_comm n, pow_mul, mul_pow, ← pow_mul ((n:ℝ)+1)] at a
  exact a.trans (mul_le_mul_of_nonneg_left
    (product_bound c e r b bal bound t) (by positivity))

#print axioms separate
#print axioms coefficient_bound
#print axioms product_bound
#print axioms remove_loss
#print axioms interpolate
end FilterInterpolation
