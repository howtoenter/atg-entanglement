import Std

/-!
The integer core of the three-reader and four-reader peeling proof.
All real decompositions used there may be chosen rational: solve the
rational system on a minimal support. q is a common positive denominator.
The tests on the actual list of prices are in routing_prices.py.
-/
namespace LabelPeeling

/-- Nonnegative charge is at most two. If the current integral
slack cannot pay for a whole unit but pays a positive fraction, it is one. -/
theorem blocker {charge slack : Int} (small : charge ≤ 2) (positive : 0 < slack)
    (blocked : slack < charge) : charge = 2 ∧ slack = 1 := by
  omega

/-- Choose a largest coefficient x. A blocker paying (2,0,1)
forces a tie with y, exhausts the available slack and forces one triple. -/
theorem triple {q x y z rest : Int}
    (sum : q ≤ x+y+z) (largest : y ≤ x)
    (other : 0 ≤ rest) (eq : 2*x+z+rest = q) :
    x = y ∧ x+y+z = q ∧ rest = 0 := by
  omega

/-- The finite common-face check makes the scaled AB difference
an integer multiple of the denominator. A largest tied part cannot be one. -/
theorem impossibleFraction {q x y z a : Int}
    (pos : 0 < q) (px : 0 < x) (pz : 0 ≤ z)
    (tied : x = y) (total : x+y+z = q) (integer : x = q*a) : False := by
  by_cases h : a ≤ 0
  · have b : q*a ≤ q*0 := Int.mul_le_mul_of_nonneg_left h (by omega)
    omega
  · have b : q*1 ≤ q*a := Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
    omega

/-- In the all-party step a charge-two blocker is a sum of three
slacks minus the common-label count. -/
theorem fourSlack {g h u v : Int}
    (ph : 1 ≤ h) (pu : 1 ≤ u) (pv : 1 ≤ v) (s : h+u+v-g = 1) :
    2 ≤ g ∧ (g = 2 → h = 1 ∧ u = 1 ∧ v = 1) := by
  omega

/-- The two largest matching totals are exhausted. Each of their
edge coefficients must be one half of a unit. -/
theorem halves {q a b c d t : Int}
    (pt : 0 ≤ t) (supply : 2*q ≤ a+b+c+d+t)
    (ba : 2*a+t ≤ q) (bb : 2*b+t ≤ q)
    (bc : 2*c+t ≤ q) (bd : 2*d+t ≤ q) :
    t = 0 ∧ 2*a = q ∧ 2*b = q ∧ 2*c = q ∧ 2*d = q := by
  omega

/-- The signed base cone intersects the four tight degree walls
only at the origin. The link order here is AB, CD, AC, BD, AD, BC. -/
theorem tight {p q r a b c d e f : Int}
    (hp : 0 ≤ p) (hq : 0 ≤ q) (hr : 0 ≤ r)
    (dA : a+c+e = p+q+r) (dB : a+d+f = p+q+r)
    (dC : b+c+f = p+q+r) (dD : b+d+e = p+q+r)
    (tp : a+b+c+d+e+f ≤ p+2*q+2*r)
    (tq : a+b+c+d+e+f ≤ 2*p+q+2*r)
    (tr : a+b+c+d+e+f ≤ 2*p+2*q+r)
    (cp : c+d+e+f ≤ p+2*q+2*r) (cq : a+b+e+f ≤ 2*p+q+2*r)
    (cr : a+b+c+d ≤ 2*p+2*q+r) :
    p = 0 ∧ q = 0 ∧ r = 0 ∧ a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 ∧ e = 0 ∧ f = 0 := by
  omega

#print axioms blocker
#print axioms triple
#print axioms impossibleFraction
#print axioms fourSlack
#print axioms halves
#print axioms tight
end LabelPeeling
