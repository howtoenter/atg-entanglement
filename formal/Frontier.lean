import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Scalar part of the four-segment fidelity region in gap.pdf.
The quantum reductions and the finite ceilings are external hypotheses.
All variables p,q refer to probability and joint score, respectively. -/
noncomputable section
namespace Frontier

def p₁ (t : ℝ) := (4-t)/8
def p₂ (t : ℝ) := (6-t)/8
def p₃ (t : ℝ) := (30-t)/32
def q₁ (t : ℝ) := (2+t)/16
def q₂ (t : ℝ) := (4+t)/16
def q₃ (t : ℝ) := 9*(2+t)/64
def q₄ (t : ℝ) := 19*(2+t)/128
def slope (t : ℝ) := (4*t-3)/6
def line₁ (t p : ℝ) := (5+3*t)*p/14
def line₂ (t p : ℝ) := (p+(t-1)/4)/2
def line₃ (t p : ℝ) := slope t*p+(19-12*t)/24
def line₄ (t p : ℝ) := p/4+(6+19*t)/128

theorem root :
    let t := Real.sqrt 2
    t^2 = 2 ∧ 141421/100000 < t ∧ t < 141422/100000 := by
  have e := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have h := Real.sqrt_nonneg 2
  dsimp
  exact ⟨e, by nlinarith, by nlinarith⟩

theorem order {t : ℝ} (hl : 141421/100000 < t) (hu : t < 141422/100000) :
    0 < p₁ t ∧ p₁ t < p₂ t ∧ p₂ t < p₃ t ∧ p₃ t < 1 ∧
    1/4 < slope t ∧ slope t < 1/2 ∧ 1/2 < (5+3*t)/14 ∧ 1/2 < q₄ t := by
  simp only [p₁,p₂,p₃,slope,q₄]
  refine ⟨?_,?_,?_,?_,?_,?_,?_,?_⟩ <;> linarith

theorem lines {t : ℝ} (ht : t^2 = 2) :
    line₁ t 0 = 0 ∧ line₁ t (p₁ t) = q₁ t ∧ line₂ t (p₁ t) = q₁ t ∧
    line₂ t (p₂ t) = q₂ t ∧ line₃ t (p₂ t) = q₂ t ∧ line₃ t (p₃ t) = q₃ t ∧
    line₄ t (p₃ t) = q₃ t ∧ line₄ t 1 = q₄ t := by
  simp only [p₁,p₂,p₃,q₁,q₂,q₃,q₄,line₁,line₂,line₃,line₄,slope]
  refine ⟨?_,?_,?_,?_,?_,?_,?_,?_⟩ <;> nlinarith

/-- If a supporting line is attained twice, randomizing the two
protocols gives equality at any prescribed intermediate acceptance. -/
theorem interpolate {a b x y m c z : ℝ} (h : a < b) (ha : a ≤ z) (hb : z ≤ b)
    (hx : x = m*a+c) (hy : y = m*b+c) :
    ∃ u : ℝ, 0 ≤ u ∧ u ≤ 1 ∧ (1-u)*a+u*b = z ∧ (1-u)*x+u*y = m*z+c := by
  have hp : 0 < b-a := by linarith
  let u := (z-a)/(b-a)
  have e : u*(b-a) = z-a := div_mul_cancel₀ _ hp.ne'
  refine ⟨u, div_nonneg (by linarith) hp.le, (div_le_iff₀ hp).mpr (by linarith), ?_, ?_⟩
  · linarith
  · rw [hx,hy]
    linarith only [congrArg (fun w : ℝ => m*w) e]

/-- Normalizations in the two new protocol calculations. -/
theorem circuits {t : ℝ} (ht : t^2 = 2) :
    let v := t-1
    let z := 8*(1+v^2)
    p₂ t = p₁ t+1/4 ∧ q₂ t = q₁ t+1/8 ∧
    z*p₃ t = (3+5*v^2)+3*v^2+4 ∧ 4*z*q₃ t = 9+1+8 ∧
    z*(1-p₃ t) = 1 ∧ 4*z*q₄ t = 9+1+9 ∧
    q₄ t-q₃ t = (1-p₃ t)/4 ∧ (t*v+v)^2 = 1 := by
  have cube : t^3 = 2*t := by rw [pow_succ,ht]
  have four : t^4 = 4 := by rw [show (4:ℕ) = 2+2 from rfl, pow_add,ht]; norm_num
  simp only [p₁,p₂,p₃,q₁,q₂,q₃,q₄]
  refine ⟨?_,?_,?_,?_,?_,?_,?_,?_⟩ <;> nlinarith

/-- An affine trace comparison and the record ceiling meet at x.
Only the two upper inequalities, not attainability, are used here. -/
theorem crossing {p q x c b l : ℝ} (h₁ : q ≤ p/2) (h₂ : q ≤ b-c*(1-p)/4)
    (hx : x/2 = b-c*(1-x)/4) (hlo : c/4 ≤ l) (hhi : l ≤ 1/2) :
    q-l*p ≤ (1/2-l)*x := by
  rcases le_total p x with h | h
  · linarith only [h₁, mul_nonneg (sub_nonneg.mpr hhi) (sub_nonneg.mpr h)]
  · linarith only [h₂,hx,mul_nonneg (sub_nonneg.mpr hlo) (sub_nonneg.mpr h)]

def capA (t : ℝ) := (36323+15567*t)/124000
def capD (t : ℝ) := (7287+3123*t)/24800
def meetA (t : ℝ) := (capA t-1/8)*8/3
def meetD (t : ℝ) := (capD t-1/6)*3

theorem comparisons {t : ℝ} (ht : t^2 = 2)
    (hl : 141421/100000 < t) (hu : t < 141422/100000) :
    4*(10+6*(t-1)^2)*capA t = 20756/1000 ∧
    4*(10+6*(t-1)^2)*capD t = 2082/100 ∧
    meetA t/2 = capA t - (1/2)*(1-meetA t)/4 ∧
    meetD t/2 = capD t - (2/3)*(1-meetD t)/4 ∧
    0 < meetD t ∧ meetD t < meetA t ∧ meetA t < 1 := by
  have cube : t^3 = 2*t := by rw [pow_succ,ht]
  simp only [meetA,meetD,capA,capD]
  refine ⟨?_,?_,?_,?_,?_,?_,?_⟩ <;> nlinarith

def first (t : ℝ) := (8-t)/16
def bad₁ (t : ℝ) := (845+1055*t)/7936
def bad₂ (t : ℝ) := (34-19*t)/62
def bound₁ (t : ℝ) := (6+19*t)/128
def bound₂ (t : ℝ) := (19-12*t)/24

theorem mix {t : ℝ} (ht : t^2 = 2) (hl : 141421/100000 < t) (hu : t < 141422/100000) :
    first t*bad₁ t+(1-first t)*(1/2-1/4)*meetA t < bound₁ t ∧
    first t*bad₂ t+(1-first t)*(1/2-slope t)*meetA t < bound₂ t ∧
    (43-28*t)/48 < bound₂ t ∧ 1/4 < bound₁ t := by
  have cube : t^3 = 2*t := by rw [pow_succ,ht]
  simp only [first,bad₁,bad₂,bound₁,bound₂,meetA,capA,slope]
  refine ⟨?_,?_,?_,?_⟩ <;> nlinarith

theorem charge {p u v a b : ℝ} (h : 0 ≤ p) (hp : p ≤ 1) (ha : u ≤ a) (hb : v ≤ b) :
    p*u+(1-p)*v ≤ p*a+(1-p)*b :=
  add_le_add (mul_le_mul_of_nonneg_left ha h)
    (mul_le_mul_of_nonneg_left hb (sub_nonneg.mpr hp))

#print axioms root
#print axioms order
#print axioms lines
#print axioms interpolate
#print axioms circuits
#print axioms crossing
#print axioms comparisons
#print axioms mix
#print axioms charge
end Frontier
