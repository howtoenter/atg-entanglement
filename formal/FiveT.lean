import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! The five census rows, sign choices in a commuting-measurement
decision tree, and the sharp probability at the conditional optimum.
The census itself and its stabilizer interpretation are external. -/
noncomputable section
namespace FiveT

def gain (t : ℝ) := (5+3*t)/7
def cost (t : ℝ) := (t-1)/4
def ready (t : ℝ) := (4-t)/8

theorem root :
    let t := Real.sqrt 2
    t^2 = 2 ∧ 141/100 < t ∧ t < 142/100 := by
  have e := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have h := Real.sqrt_nonneg 2
  dsimp
  exact ⟨e, by nlinarith, by nlinarith⟩

inductive Row
| doubleFive | doubleFour | oneFive | earlyFive | mixed

def ray (t : ℝ) : Row → ℝ
| .doubleFive => 16+8*t
| .doubleFour => 10+7*t
| .oneFive | .earlyFive => 18+9*t
| .mixed => 26+7*t

def code (t : ℝ) : Row → ℝ
| .doubleFive => 8-2*t
| .doubleFour => 4
| .oneFive | .earlyFive => 8-t
| .mixed => 10-t

def depthFactor : Row → ℝ
| .earlyFive => 1
| _ => 2

theorem rows (t : ℝ) (ht : t^2 = 2) (hl : 141/100 < t) (hu : t < 142/100) (j : Row) :
    0 < code t j ∧ 4*code t j < ray t j ∧ ray t j ≤ gain t * (4*code t j) ∧
    ray t j - 4*code t j ≤ cost t * 64 := by
  cases j <;> simp only [code,ray,gain,cost] <;> refine ⟨?_, ?_, ?_, ?_⟩ <;> nlinarith

theorem excess (t : ℝ) (ht : t^2 = 2) (hl : 141/100 < t) (hu : t < 142/100) (j : Row) :
    (ray t j - 4*code t j) / (64*depthFactor j) ≤ cost t / depthFactor j := by
  have h := (rows t ht hl hu j).2.2.2
  cases j <;> simp only [depthFactor] <;> linarith

/-- A signed weight is zero when that Pauli has zero expectation.
The three entries are the signs and weights for P, Q and PQ, omitting I. -/
def shape (a b c : ℤ) : Prop :=
  (a = -5 ∧ b = -5 ∧ c = 0) ∨ (a = -4 ∧ b = -4 ∧ c = 0) ∨
  (a = -5 ∧ b = 0 ∧ c = 0) ∨ (a = -5 ∧ b = 4 ∧ c = 0)

def allowed (a b c : ℤ) : Prop :=
  shape a b c ∨ shape a c b ∨ shape b a c ∨ shape b c a ∨ shape c a b ∨ shape c b a

theorem visible {a b c : ℤ} (h : allowed a b c) : a ≠ 5 := by
  unfold allowed shape at h
  omega

theorem siblings {a b c : ℤ} (h : allowed a b c) (h' : allowed a (-b) (-c)) :
    a = -5 := by
  unfold allowed shape at h h'
  omega

/-- x is the positive excess assigned to one child, with nonpositive
subtrees replaced by zero. A rank-two leaf carries at most half the budget. -/
def child (D x : ℝ) (a b c : ℤ) : Prop :=
  x ≤ 0 ∨ (allowed a b c ∧ x ≤ D/2)

def side (D x : ℝ) (a : ℤ) : Prop :=
  x ≤ 0 ∨ (a = -5 ∧ x ≤ D) ∨
  ∃ (b c : ℤ) (y z : ℝ), child D y a b c ∧ child D z a (-b) (-c) ∧ x ≤ y+z

theorem sideLimit {D x : ℝ} (hd : 0 ≤ D) {a : ℤ} (h : side D x a) :
    x ≤ D ∧ (a = 5 → x ≤ 0) ∧ (a ≠ -5 → x ≤ D/2) := by
  rcases h with hx | ⟨ha,hx⟩ | ⟨b,c,y,z,hy,hz,hx⟩
  · exact ⟨by linarith, fun _ => hx, fun _ => by linarith⟩
  · exact ⟨hx, by omega, fun h => (h ha).elim⟩
  · rcases hy with hy | ⟨u,hy⟩ <;> rcases hz with hz | ⟨v,hz⟩
    · exact ⟨by linarith, fun _ => by linarith, fun _ => by linarith⟩
    · exact ⟨by linarith, fun h => (visible v h).elim, fun _ => by linarith⟩
    · exact ⟨by linarith, fun h => (visible u h).elim, fun _ => by linarith⟩
    · exact ⟨by linarith, fun h => (visible u h).elim, fun h => (h (siblings u v)).elim⟩

theorem tree {D x y : ℝ} (hd : 0 ≤ D) {a : ℤ} (hx : side D x a) (hy : side D y (-a)) :
    x+y ≤ D := by
  obtain ⟨x1,x2,x3⟩ := sideLimit hd hx
  obtain ⟨y1,y2,y3⟩ := sideLimit hd hy
  by_cases h : a = -5
  · linarith only [x1, y2 (by omega)]
  by_cases k : a = 5
  · linarith only [y1, x2 k]
  linarith only [x3 h, y3 (by omega)]

theorem sharp (t : ℝ) (ht : t^2 = 2) :
    gain t * (4 * code t .doubleFive) = ray t .doubleFive ∧
    (gain t - 1)*ready t = cost t ∧
    8 * (1 + (t-1)^2) * ready t = 2 + 6*(t-1)^2 ∧
    (2+2*(t-1))^2 = 2*(2+6*(t-1)^2)*gain t := by
  simp only [gain,code,ray,cost,ready]
  have cube : t^3 = 2*t := by rw [pow_succ,ht]
  refine ⟨?_,?_,?_,?_⟩ <;> nlinarith

theorem knee {p t : ℝ} (ht : t^2 = 2) (hl : 141/100 < t)
    (h : gain t * p ≤ p + cost t) : p ≤ ready t := by
  have g : 0 < gain t - 1 := by unfold gain; linarith
  apply le_of_mul_le_mul_left _ g
  linarith only [(sharp t ht).2.1,h]

#print axioms root
#print axioms rows
#print axioms excess
#print axioms visible
#print axioms siblings
#print axioms tree
#print axioms sharp
#print axioms knee
end FiveT
