import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-! The stopped-history obstruction for the three-party example.
We assume the prefix mean identities over the family of stopped records.
Deriving these identities from a quantum protocol remains external. -/
noncomputable section
namespace Stopping

structure Point where
  x : ℝ
  u : ℝ
  y : ℝ
  v : ℝ

def Box (p : Point) : Prop :=
  0 ≤ p.x ∧ p.x ≤ 1 ∧ 0 ≤ p.u ∧ p.u ≤ 1 ∧
  0 ≤ p.y ∧ p.y ≤ 1 ∧ 0 ≤ p.v ∧ p.v ≤ 1

def Exit (p : Point) : Prop :=
  (p.x = 1 ∧ p.v = p.y^2 ∧ 2*p.u = 3*p.y - p.v) ∨
  (p.y = 1 ∧ p.u = p.x^2 ∧ p.v = 3*p.x - 2*p.u) ∨
  (p.x = 0 ∧ p.u = 0 ∧ p.y = 0 ∧ p.v = 0)

/-- All rows are active on the first change at C. Its two copies
agree, and both auxiliary q coordinates vanish. -/
theorem classify (p : Point) (box : Box p) (b c g r s a d : ℝ)
    (nz : b ≠ 0 ∨ c ≠ 0 ∨ g ≠ 0)
    (xb : (1-p.x)*b = 0) (yc : (1-p.y)*c = 0)
    (gx : (p.x+p.u)*g = 0) (gy : (p.y+p.v)*g = 0)
    (rb : r = p.y*b) (ar : a = p.y*r) (ab : a = p.v*b)
    (ub : 3*r-a = 2*(p.u*b))
    (sc : s = p.x*c) (ds : d = p.x*s) (dc : d = p.u*c)
    (vc : 3*s-2*d = p.v*c) : Exit p := by
  rcases nz with h | h | h
  · left
    have x := (mul_eq_zero.mp xb).resolve_right h
    refine ⟨by linarith, mul_right_cancel₀ h ?_, mul_right_cancel₀ h ?_⟩
    · rw [← ab, ar, rb]
      ring
    · rw [mul_assoc, ← ub, rb, ab]
      ring
  · right
    left
    have y := (mul_eq_zero.mp yc).resolve_right h
    refine ⟨by linarith, mul_right_cancel₀ h ?_, mul_right_cancel₀ h ?_⟩
    · rw [← dc, ds, sc]
      ring
    · rw [← vc, sc, dc]
      ring
  · right
    right
    have x := (mul_eq_zero.mp gx).resolve_right h
    have y := (mul_eq_zero.mp gy).resolve_right h
    obtain ⟨_,_,_,_,_,_,_,_⟩ := box
    exact ⟨by linarith, by linarith, by linarith, by linarith⟩

theorem zero_pair (p : Point) (box : Box p) (e : Exit p) :
    p.u = 0 ↔ p.v = 0 := by
  obtain ⟨_,_,_,_,_,_,_,_⟩ := box
  rcases e with ⟨_,v,u⟩ | ⟨_,u,v⟩ | ⟨_,u,_,v⟩
  · constructor
    · intro h
      nlinarith [mul_nonneg (show 0 ≤ p.y by linarith) (show 0 ≤ 1-p.y by linarith)]
    · intro h
      nlinarith
  · constructor
    · intro h
      nlinarith
    · intro h
      nlinarith [mul_le_mul_of_nonneg_left (show p.x ≤ 1 by linarith)
        (show 0 ≤ p.x by linarith)]
  · simp [u, v]

theorem upper_region (p : Point) (box : Box p) (e : Exit p) (hu : p.u ≠ 0) :
    1 ≤ p.x + p.y := by
  obtain ⟨_,_,_,_,_,_,_,_⟩ := box
  rcases e with ⟨_,_,_⟩ | ⟨_,_,_⟩ | ⟨_,h,_,_⟩
  · linarith
  · linarith
  · exact (hu h).elim

variable {ι : Type*}

theorem zero_transfer {a b : ι → ℝ} {A B : ℝ}
    (ma : HasSum a A) (mb : HasSum b B)
    (ha : ∀ i, 0 ≤ a i) (hab : ∀ i, a i = 0 → b i = 0)
    (zero : A = 0) : B = 0 := by
  subst A
  have hb : b = fun _ => 0 := by
    funext i
    exact hab i ((le_hasSum ma i (fun j _ => ha j)).antisymm (ha i))
  rw [hb] at mb
  exact mb.unique hasSum_zero

/-- Prefix weights are allowed to vanish outside that prefix. -/
theorem at_prefix (z : ι → Point) (box : ∀ i, Box (z i))
    (ex : ∀ i, Exit (z i)) (p : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (u v : ℝ)
    (mu : HasSum (fun i => p i * (z i).u) u)
    (mv : HasSum (fun i => p i * (z i).v) v) :
    u = 0 ↔ v = 0 := by
  have eq (i : ι) : p i * (z i).u = 0 ↔ p i * (z i).v = 0 := by
    simp only [mul_eq_zero, zero_pair _ (box i) (ex i)]
  exact ⟨zero_transfer mu mv (fun i => mul_nonneg (hp i) (box i).2.2.1)
           (fun i => (eq i).mp),
         zero_transfer mv mu (fun i => mul_nonneg (hp i) (box i).2.2.2.2.2.2.1)
           (fun i => (eq i).mpr)⟩

/-- An arbitrary collection of stopped histories, with possibly
unbounded stopping times. The initial sum x+y cannot be below one. -/
theorem obstruction (z : ι → Point) (box : ∀ i, Box (z i))
    (ex : ∀ i, Exit (z i))
    (mass : ι → ℝ) (hm : ∀ i, 0 ≤ mass i) (tot : HasSum mass 1)
    (first : ℝ) (mean : HasSum (fun i => mass i * ((z i).x + (z i).y)) first)
    (U V : ι → ℕ → ℝ) (T : ι → ℕ)
    (start : ∀ i, U i 0 ≠ 0)
    (step : ∀ i n, U i (n+1) = U i n ∨ V i (n+1) = V i n)
    (stop : ∀ i, U i (T i) = (z i).u)
    (p : ι → ℕ → ι → ℝ) (hp : ∀ i n j, 0 ≤ p i n j)
    (mu : ∀ i n, HasSum (fun j => p i n j * (z j).u) (U i n))
    (mv : ∀ i n, HasSum (fun j => p i n j * (z j).v) (V i n)) :
    1 ≤ first := by
  have eq (i : ι) (n : ℕ) := at_prefix z box ex (p i n) (hp i n)
    (U i n) (V i n) (mu i n) (mv i n)
  have live (i : ι) (n : ℕ) : U i n ≠ 0 := by
    induction n with
    | zero => exact start i
    | succ n ih =>
      rcases step i n with hx | hy
      · rwa [hx]
      · intro h
        exact ih ((eq i n).mpr (hy ▸ (eq i (n+1)).mp h))
  refine hasSum_le (fun i => ?_) tot mean
  have h := live i (T i)
  rw [stop i] at h
  exact le_mul_of_one_le_right (hm i) (upper_region _ (box i) (ex i) h)

#print axioms classify
#print axioms zero_pair
#print axioms upper_region
#print axioms zero_transfer
#print axioms at_prefix
#print axioms obstruction

end Stopping
