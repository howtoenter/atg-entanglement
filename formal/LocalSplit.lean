import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Diagonal rigidity, the scalar comparison for a single split and a
two-coordinate stopping inequality. The matrix reductions, passage to
compact mixtures and the application to protocols are separate proofs. -/
noncomputable section
namespace LocalSplit

structure Table where
  p : ℝ
  q : ℝ
  r : ℝ
  s : ℝ

def innerRow (x y : Table) := x.p*y.p + x.q*y.q
def flip (x : Table) : Table := ⟨x.r, x.s, x.p, x.q⟩
def adj (x : Table) : Table := ⟨x.q, x.p, x.s, x.r⟩
def X (t : ℝ) : Table := ⟨t, 1, 0, t⟩
def R (t : ℝ) : Table := ⟨t, t^2+1, t^2, t⟩

structure Vec where
  a : ℝ
  b : ℝ
  c : ℝ

def tests (t : ℝ) (x r : Table) : Vec :=
  let u := innerRow x (flip r)
  let v := innerRow (flip x) r
  let w := innerRow (adj x) r
  let z := innerRow (adj (flip x)) (flip r)
  ⟨u-v, w+z-u-v, w-z-2*t/(1+t^2)*(innerRow x r-innerRow (flip x) (flip r))⟩

def det (x y z : Vec) :=
  x.a*(y.b*z.c-z.b*y.c)-y.a*(x.b*z.c-z.b*x.c)+z.a*(x.b*y.c-y.b*x.c)

def minor (f : Table → Vec) :=
  det (f ⟨0,1,0,0⟩) (f ⟨0,0,1,0⟩) (f ⟨0,0,0,1⟩)

theorem seed (t : ℝ) :
    let v := tests t (X t) (R t)
    v.a = 0 ∧ v.b = 0 ∧ v.c = 0 := by
  dsimp [tests, innerRow, X, R, adj, flip]
  refine ⟨by ring, by ring, ?_⟩
  field_simp
  ring

theorem minors (t : ℝ) :
    minor (fun x => tests t x (R t)) = -2*t^2/(1+t^2) ∧
    minor (tests t (X t)) = 2*t^2/(1+t^2) := by
  dsimp [minor, det, tests, innerRow, X, R, adj, flip]
  constructor <;> field_simp <;> ring

/-- The second derivative of the penalty is bounded using a determinant
and the least eigenvalue of a partial Gram matrix. -/
theorem hessian {d f g h k l m : ℝ}
    (hd : 0 ≤ d) (hg : 0 ≤ g) (hk : 0 ≤ k) (hm : 0 ≤ m)
    (hf : f ≤ k*d) (hb : g ≤ m*l) (hl : l*d ≤ h) :
    0 ≤ 2*(k*m/2)*h - f*g := by
  have p := mul_le_mul hf hb hg (mul_nonneg hk hd)
  linarith only [p, mul_le_mul_of_nonneg_left hl (mul_nonneg hk hm)]

theorem split {a b u v f g h k : ℝ} (hs : a+b = 1)
    (hp : a*f+b*g-h ≤ k*a*b*(u-v)^2) :
    k*(a*u+b*v)^2-h ≤ a*(k*u^2-f)+b*(k*v^2-g) := by
  have e : (a*u+b*v)^2 + a*b*(u-v)^2 = a*u^2+b*v^2 := by
    rw [show b = 1-a by linarith]
    ring
  linarith only [hp, congrArg (fun y : ℝ => k*y) e]

theorem positive_part {a b u v : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    max 0 (a*u+b*v) ≤ a*max 0 u+b*max 0 v :=
  max_le (add_nonneg (mul_nonneg ha (le_max_left _ _)) (mul_nonneg hb (le_max_left _ _)))
    (add_le_add (mul_le_mul_of_nonneg_left (le_max_right _ _) ha)
      (mul_le_mul_of_nonneg_left (le_max_right _ _) hb))

/-- At the first entry into a small box, one of the two coordinates
was already small at the parent. -/
theorem barrier {u v : ℝ} (hu : u ≤ 1/2) (hv : 1/2 ≤ v) :
    1/2 ≤ max 0 (u+v-2*u*v) := by
  apply le_trans _ (le_max_right _ _)
  linarith only [mul_nonneg (sub_nonneg.mpr hu) (sub_nonneg.mpr hv)]

theorem others {u v k : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v)
    (hku : 2 ≤ k*u) (hkv : 2 ≤ k*v) :
    max 0 (u+v-k*u*v) = 0 := by
  apply max_eq_left
  linarith only [mul_le_mul_of_nonneg_right hku hv, mul_le_mul_of_nonneg_right hkv hu]

#print axioms seed
#print axioms minors
#print axioms hessian
#print axioms split
#print axioms positive_part
#print axioms barrier
#print axioms others
end LocalSplit
