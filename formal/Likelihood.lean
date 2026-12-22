import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! A comparison of two laws on the leaves of arbitrary finite trees.

The three masses are the source probability p, the reference probability q
and the source mass b of bad leaves. The quantum inputs are the single-step
likelihood bound and a lower bound on reference mass for continuations
carrying half the source mass in good leaves. They are specified in Rules.
All cuts, their estimates and iteration on any finite tree are below.
-/
noncomputable section
open Finset
open scoped Classical
namespace Likelihood

inductive Tree where
  | leaf (p q b : ℝ)
  | node (n : ℕ) (cs : Fin n → Tree)

namespace Tree

def p : Tree → ℝ
  | leaf a _ _ => a
  | node _ cs => ∑ i, p (cs i)

def q : Tree → ℝ
  | leaf _ a _ => a
  | node _ cs => ∑ i, q (cs i)

def bad : Tree → ℝ
  | leaf _ _ a => a
  | node _ cs => ∑ i, bad (cs i)

def live (t : Tree) := 0 < t.p ∧ 4*t.bad ≤ t.p

/-- Mass of leaves whose path, including both endpoints, stays above x. -/
def safe (mass : Tree → ℝ) (x : ℝ) : Tree → ℝ
  | leaf a b c => if a ≤ x*b then 0 else mass (leaf a b c)
  | node n cs => if p (node n cs) ≤ x*q (node n cs) then 0 else
      ∑ i, safe mass x (cs i)

def good (t : Tree) := t.p - t.bad

/-- Q-mass reaching p/q ≤ x before any non-live node. -/
def reach (x : ℝ) : Tree → ℝ
  | leaf a b c => if (leaf a b c).live ∧ a ≤ x*b then b else 0
  | node n cs => if (node n cs).live then
      if p (node n cs) ≤ x*q (node n cs) then q (node n cs) else ∑ i, reach x (cs i)
    else 0

/-- Q-mass of leaves with terminal likelihood ≤ x. -/
def tail (x : ℝ) : Tree → ℝ
  | leaf a b _ => if a ≤ x*b then b else 0
  | node _ cs => ∑ i, tail x (cs i)

def lower (κ : ℝ) (t : Tree) :=
  t.live → ∀ y : ℝ, t.p ≤ 2 * safe good y t → κ*t.q ≤ safe q y t

def Rules (μ κ : ℝ) : Tree → Prop
  | leaf a b c => 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ c ≤ a ∧ lower κ (leaf a b c)
  | node n cs =>
    lower κ (node n cs) ∧
    (∀ i, Rules μ κ (cs i)) ∧
    ((node n cs).live → ∀ x : ℝ, x*q (node n cs) < p (node n cs) →
      ∀ i, μ*x*(cs i).q ≤ (cs i).p)

variable {μ κ : ℝ} {t : Tree}

theorem bounds (h : Rules μ κ t) (x : ℝ) :
    0 ≤ t.bad ∧ 0 ≤ t.q ∧ tail x t ≤ t.q ∧
    0 ≤ reach x t ∧ reach x t ≤ t.q ∧ reach x t + safe q x t ≤ t.q := by
  induction t with
  | leaf a b c =>
    simp only [Rules] at h
    simp only [q, bad, tail, reach, safe]
    by_cases e : a ≤ x*b
    · simp [e]
      split <;> simp [h.2.1, h.2.2.1]
    · simp [e, h.2.1, h.2.2.1]
  | node n cs ih =>
    simp only [Rules] at h
    have v := fun i => ih i (h.2.1 i)
    have b : 0 ≤ (node n cs).bad := sum_nonneg fun i _ => (v i).1
    have w : 0 ≤ (node n cs).q := sum_nonneg fun i _ => (v i).2.1
    have z : 0 ≤ ∑ i, reach x (cs i) := sum_nonneg fun i _ => (v i).2.2.2.1
    have r : ∑ i, reach x (cs i) ≤ (node n cs).q :=
      sum_le_sum fun i _ => (v i).2.2.2.2.1
    have s : (∑ i, reach x (cs i)) + (∑ i, safe q x (cs i)) ≤ (node n cs).q := by
      rw [← sum_add_distrib]
      exact sum_le_sum fun i _ => (v i).2.2.2.2.2
    refine ⟨b, w, sum_le_sum fun i _ => (v i).2.2.1, ?_⟩
    rw [reach, safe]
    split_ifs <;> exact ⟨by linarith, by linarith, by linarith⟩

/-- P-cost of the first crossing of y is at most y times the Q-mass. -/
theorem crossing (h : Rules μ κ t) {y : ℝ} (hy : 0 ≤ y) :
    t.p - t.bad ≤ safe good y t + y*t.q := by
  induction t with
  | leaf a b c =>
    simp only [Rules] at h
    have z := mul_nonneg hy h.2.1
    simp only [safe, good, bad, p, q]
    split <;> linarith [h.2.2.1]
  | node n cs ih =>
    simp only [Rules] at h
    rw [safe]
    split
    · have b : 0 ≤ (node n cs).bad := sum_nonneg fun i _ => (bounds (h.2.1 i) 0).1
      linarith
    · have u := sum_le_sum (s := univ) fun i _ => ih i (h.2.1 i)
      simpa only [sum_sub_distrib, sum_add_distrib, ← mul_sum, p, bad, q] using u

theorem reach_dead (h : ¬t.live) (x : ℝ) : reach x t = 0 := by
  cases t <;> simp only [reach, h, false_and, if_false]

theorem reach_live (h : t.live) {x : ℝ} (he : t.p ≤ x*t.q) : reach x t = t.q := by
  cases t with
  | leaf a b c =>
    change a ≤ x*b at he
    simp [reach, q, h, he]
  | node n cs => rw [reach, if_pos h, if_pos he]

theorem rule_lower (h : Rules μ κ t) : lower κ t := by
  cases t with
  | leaf _ _ _ => exact h.2.2.2.2
  | node _ _ => exact h.1

/-- At a live node, Q must assign at least κ of its mass to paths
that avoid a fourfold fall in likelihood. -/
theorem one_step (h : Rules μ κ t) (hl : t.live) {y : ℝ}
    (hy : 0 ≤ y) (he : 4*y*t.q ≤ t.p) :
    reach y t ≤ (1-κ)*t.q := by
  have r : t.p ≤ 2*safe good y t := by
    linarith only [crossing h hy, hl.2, he]
  linarith only [rule_lower h hl y r, (bounds h y).2.2.2.2.2]

/-- The first live crossing of x cannot overshoot to below μx. -/
theorem shrink (h : Rules μ κ t) (hμ : 0 < μ) (hμ' : μ ≤ 1)
    (hκ : κ ≤ 1) {x : ℝ} (hx : 0 ≤ x) (he : μ*x*t.q ≤ t.p) :
    reach (μ/4*x) t ≤ (1-κ)*reach x t := by
  induction t with
  | leaf a b c =>
    rw [reach]
    split
    · rename_i hp
      have hb := hp.1.1
      change 0 < a at hb
      change μ*x*b ≤ a at he
      linarith only [he, hp.2, hb]
    · exact mul_nonneg (sub_nonneg.mpr hκ) (bounds h x).2.2.2.1
  | node n cs ih =>
    by_cases hl : (node n cs).live
    · by_cases top : (node n cs).p ≤ x*(node n cs).q
      · rw [reach_live hl top]
        exact one_step h hl (by positivity) (by linarith only [he])
      · have u := h.2.2 hl x (lt_of_not_ge top)
        have top' : ¬ (node n cs).p ≤ μ/4*x*(node n cs).q := by
          have w := mul_nonneg hx (bounds h x).2.1
          linarith only [top, mul_nonneg (show 0 ≤ 4-μ by linarith) w]
        rw [reach, if_pos hl, if_neg top', reach, if_pos hl, if_neg top, mul_sum]
        exact sum_le_sum fun i _ => ih i (h.2.1 i) (u i)
    · simp only [reach_dead hl, mul_zero, le_refl]

/-- Non-live histories cost source mass at most four times their bad mass.
Above x the live parent bound suffices, irrespective of the child. -/
theorem charge (h : Rules μ κ t) (hμ : 0 < μ) {x : ℝ} (hx : 0 < x)
    (he : μ*x*t.q ≤ t.p) :
    μ*x*tail x t ≤ μ*x*reach x t + 4*t.bad := by
  induction t with
  | leaf a b c =>
    have u := bounds h x
    have l : 0 ≤ μ*x*reach x (leaf a b c) :=
      mul_nonneg (mul_pos hμ hx).le u.2.2.2.1
    by_cases hl : (leaf a b c).live
    · by_cases ha : a ≤ x*b
      · rw [reach_live hl ha]
        linarith only [u.1, mul_le_mul_of_nonneg_left u.2.2.1 (mul_pos hμ hx).le]
      · rw [tail, if_neg ha]
        linarith only [l, u.1]
    · have v : (leaf a b c).p ≤ 4*(leaf a b c).bad := by
        unfold live at hl
        by_contra! w
        exact hl ⟨by linarith [u.1], w.le⟩
      linarith only [he, v, l, mul_le_mul_of_nonneg_left u.2.2.1 (mul_pos hμ hx).le]
  | node n cs ih =>
    have u := bounds h x
    by_cases hl : (node n cs).live
    · by_cases top : (node n cs).p ≤ x*(node n cs).q
      · rw [reach_live hl top]
        linarith only [u.1, mul_le_mul_of_nonneg_left u.2.2.1 (mul_pos hμ hx).le]
      · have step := h.2.2 hl x (lt_of_not_ge top)
        have total := sum_le_sum (s := univ) fun i _ => ih i (h.2.1 i) (step i)
        rw [reach, if_pos hl, if_neg top, bad, tail]
        simpa only [sum_add_distrib, ← mul_sum] using total
    · have v : (node n cs).p ≤ 4*(node n cs).bad := by
        unfold live at hl
        by_contra! w
        exact hl ⟨by linarith [u.1], w.le⟩
      rw [reach_dead hl]
      linarith only [he, v, mul_le_mul_of_nonneg_left u.2.2.1 (mul_pos hμ hx).le]

theorem estimate (h : Rules μ κ t) (hp : t.p = 1) (hq : t.q = 1)
    (hμ : 0 < μ) (hμ' : μ ≤ 1) (hκ : κ ≤ 1) (k : ℕ) :
    tail ((μ/4)^k) t ≤ (1-κ)^k + 4*t.bad/(μ*(μ/4)^k) := by
  have base : ∀ j : ℕ, μ*(μ/4)^j*t.q ≤ t.p := by
    intro j
    rw [hp, hq, mul_one]
    exact mul_le_one₀ hμ' (by positivity) (pow_le_one₀ (by positivity) (by linarith))
  have cut : reach ((μ/4)^k) t ≤ (1-κ)^k := by
    induction k with
    | zero =>
      rw [pow_zero, pow_zero]
      exact (bounds h 1).2.2.2.2.1.trans_eq hq
    | succ j ih =>
      rw [pow_succ', pow_succ']
      exact (shrink h hμ hμ' hκ (by positivity) (base j)).trans
        (mul_le_mul_of_nonneg_left ih (sub_nonneg.mpr hκ))
  have pos : 0 < μ*(μ/4)^k := by positivity
  rw [← sub_le_iff_le_add', le_div_iff₀ pos]
  linarith only [charge h hμ (by positivity) (base k),
    mul_le_mul_of_nonneg_left cut pos.le]

#print axioms crossing
#print axioms one_step
#print axioms shrink
#print axioms charge
#print axioms estimate
end Tree
end Likelihood
