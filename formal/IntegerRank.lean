import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Topology.Order.Compact
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Cubic inequality for finite singular-value lists in the Bell routing bound.
We minimize on the simplex and maximize the second moment among minimizers. -/
open Finset
noncomputable section
namespace IntegerRank

variable {ι : Type} [Fintype ι]

def cost (k : ℝ) (x : ℝ) := x*(1-k*x)*(1-(k+1)*x)

def replacePair [DecidableEq ι] (v : ι → ℝ) (i j : ι) (x y : ℝ) (l : ι) :=
  if l = i then x else if l = j then y else v l

theorem change [DecidableEq ι] (v : ι → ℝ) {i j : ι} (ne : i ≠ j)
    (x y : ℝ) (f : ℝ → ℝ) :
    ∑ l, f (replacePair v i j x y l) =
      (∑ l, f (v l)) + (f x + f y - (f (v i) + f (v j))) := by
  have point (l : ι) : f (replacePair v i j x y l) =
      f (v l) + (if i = l then f x - f (v i) else 0) +
        (if j = l then f y - f (v j) else 0) := by
    by_cases a : l = i
    · subst l
      simp [replacePair, ne.symm]
    by_cases b : l = j
    · subst l
      simp [replacePair, ne, ne.symm]
    simp [replacePair, a, b, Ne.symm a, Ne.symm b]
  simp only [point, sum_add_distrib, sum_ite_eq, mem_univ, if_true]
  ring

def box (ι : Type) [Fintype ι] : Set (ι → ℝ) :=
  Set.Icc (fun _ => 0) (fun _ => 1) ∩ {v | ∑ i, v i = 1}

theorem simplex {v : ι → ℝ} (hv : ∀ i, 0 ≤ v i) (s : ∑ i, v i = 1) :
    v ∈ box ι := by
  refine ⟨⟨hv, fun i => ?_⟩, s⟩
  exact (single_le_sum (f := v) (fun j _ => hv j) (mem_univ i)).trans s.le

theorem replace_ok [DecidableEq ι] {v : ι → ℝ} (hv : v ∈ box ι)
    {i j : ι} (ne : i ≠ j) {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (s : x + y = v i + v j) : replacePair v i j x y ∈ box ι := by
  apply simplex
  · intro l
    unfold replacePair
    split_ifs <;> first | exact hx | exact hy | exact hv.1.1 l
  · have h := change v ne x y (fun a => a)
    have z : ∑ l, v l = 1 := hv.2
    linarith only [h,z,s]

theorem pair {a b k : ℝ} (ha : 0 < a) (hb : 0 < b)
    (avg : cost k a + cost k b ≤ cost k ((a+b)/2) + cost k ((a+b)/2))
    (merge : cost k a + cost k b < cost k (a+b) + cost k 0) :
    a = b := by
  let r := 3*k*(k+1)*(a+b)-2*(2*k+1)
  have e : cost k (a+b)+cost k 0-(cost k a+cost k b) = a*b*r := by
    unfold r cost
    ring
  have h : 0 < r := pos_of_mul_pos_right (by linarith only [e,merge] : 0 < a*b*r)
    (mul_pos ha hb).le
  have f : cost k a + cost k b - (cost k ((a+b)/2)+cost k ((a+b)/2)) =
      (a-b)^2*r/4 := by
    unfold r cost
    ring
  by_contra ne
  have p := mul_pos (sq_pos_of_ne_zero (sub_ne_zero.mpr ne)) h
  linarith only [p,f,avg]

theorem flat {v : ι → ℝ} (k : ℕ) (hv : v ∈ box ι)
    (equal : ∀ i j, 0 < v i → 0 < v j → v i = v j) :
    0 ≤ ∑ i, cost k (v i) := by
  classical
  let s := univ.filter (fun i => 0 < v i)
  have rest : ∀ i ∈ univ, i ∉ s → v i = 0 := by
    intro i _ h
    simp only [s, mem_filter, mem_univ, true_and, not_lt] at h
    exact le_antisymm h (hv.1.1 i)
  have hs : ∑ i ∈ s, v i = 1 :=
    (sum_subset (filter_subset _ _) rest).trans hv.2
  apply sum_nonneg
  intro i _
  rcases (hv.1.1 i : 0 ≤ v i).eq_or_lt with h | h
  · simp [← h, cost]
  have e : (s.card : ℝ) * v i = 1 := by
    rw [← hs, ← nsmul_eq_mul, ← sum_const]
    exact sum_congr rfl fun j hj => equal i j h (mem_filter.mp hj).2
  have t : cost k (v i) = (v i)^3 * ((s.card : ℝ)-k) * ((s.card : ℝ)-((k:ℝ)+1)) := by
    unfold cost
    have z : 1-(k:ℝ)*v i = v i *((s.card : ℝ)-k) := by linarith
    have w : 1-((k:ℝ)+1)*v i = v i *((s.card : ℝ)-((k:ℝ)+1)) := by linarith
    rw [z, w]
    ring
  rw [t, mul_assoc]
  apply mul_nonneg (by positivity)
  rcases le_or_gt s.card k with h | h
  · have a : (s.card : ℝ) ≤ k := by exact_mod_cast h
    exact mul_nonneg_of_nonpos_of_nonpos (by linarith) (by linarith)
  · have a : (k:ℝ)+1 ≤ s.card := by exact_mod_cast (show k+1 ≤ s.card from h)
    exact mul_nonneg (by linarith) (by linarith)

theorem cubic (k : ℕ) (z : ι → ℝ) (hz : ∀ i, 0 ≤ z i) (hz1 : ∑ i, z i = 1) :
    0 ≤ ∑ i, cost k (z i) := by
  classical
  let f := fun v : ι → ℝ => ∑ i, cost k (v i)
  let g := fun v : ι → ℝ => ∑ i, v i ^ 2
  have cf : Continuous f := by
    unfold f cost
    fun_prop
  have cg : Continuous g := by
    unfold g
    fun_prop
  have K : IsCompact (box ι) :=
    isCompact_Icc.inter_right (isClosed_eq (show Continuous (fun v : ι → ℝ =>
      ∑ i, v i) by fun_prop) continuous_const)
  have zmem := simplex hz hz1
  obtain ⟨u, hu, small⟩ := K.exists_isMinOn ⟨z,zmem⟩ cf.continuousOn
  have K' : IsCompact (box ι ∩ {v | f v ≤ f u}) :=
    K.inter_right (isClosed_le cf continuous_const)
  obtain ⟨v, hv, large⟩ := K'.exists_isMaxOn ⟨u,hu,show f u ≤ f u from le_rfl⟩ cg.continuousOn
  have hmin (w : ι → ℝ) (h : w ∈ box ι) : f v ≤ f w :=
    le_trans hv.2 (small h)
  refine le_trans (flat k hv.1 ?_) (hmin z zmem)
  intro i j hi hj
  by_cases ne : i = j
  · rw [ne]
  apply pair (k := k) hi hj
  · let t := (v i + v j)/2
    have ht : 0 ≤ t := by unfold t; positivity
    have l := hmin _ (replace_ok hv.1 ne ht ht (by unfold t; ring))
    unfold f at l
    rw [change v ne] at l
    unfold t at l
    linarith only [l]
  · let m := replacePair v i j (v i + v j) 0
    have hm : m ∈ box ι := replace_ok hv.1 ne (add_pos hi hj).le le_rfl (by ring)
    by_contra! bad
    have le : f m ≤ f v := by
      unfold f m
      rw [change v ne]
      linarith only [bad]
    have e : g m ≤ g v := large ⟨hm,le_trans le hv.2⟩
    unfold g m at e
    rw [change v ne _ _ (fun x => x^2)] at e
    linarith only [e,mul_pos hi hj]

/-- Set sᵢ = uᵢ³ to avoid fractional powers. The only matrix input
needed later is a bound on the cube of the sum of uᵢ². -/
theorem rounded (k : ℕ) (u : ι → ℝ) (hp : 0 < ∑ i, u i^2) :
    (2*(k:ℝ)+1)*(∑ i, u i^3)^2 ≤
      (k:ℝ)*(k+1)*(∑ i, u i^6)+(∑ i, u i^2)^3 := by
  let a := ∑ i, u i^2
  have ha : 0 < a := hp
  have unit : ∑ i, (u i)^2/a = 1 := by
    simp only [div_eq_mul_inv, ← sum_mul]
    exact mul_inv_cancel₀ ha.ne'
  have h := cubic k (fun i => (u i)^2/a) (fun i => by positivity) unit
  have e (i : ι) : a^3 * cost k (u i^2/a) =
      a^2*u i^2 - (2*(k:ℝ)+1)*a*u i^4 + (k:ℝ)*(k+1)*u i^6 := by
    unfold cost
    field_simp
    ring
  have d := mul_nonneg (pow_nonneg ha.le 3) h
  rw [mul_sum] at d
  simp only [e, sum_add_distrib, sum_sub_distrib, ← mul_sum] at d
  have cs : (∑ i, u i^3)^2 ≤ (∑ i, u i^2)*(∑ i, u i^4) := by
    have t := sum_mul_sq_le_sq_mul_sq univ u (fun i => u i^2)
    simpa only [← pow_mul, ← pow_succ', show 2*2 = 4 by rfl] using t
  have r := mul_le_mul_of_nonneg_left cs (show (0:ℝ) ≤ 2*(k:ℝ)+1 by positivity)
  unfold a at d
  linarith only [r,d]

#print axioms rounded
#print axioms change
#print axioms pair
#print axioms flat
#print axioms cubic
end IntegerRank
