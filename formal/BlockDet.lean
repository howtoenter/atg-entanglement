import Mathlib.LinearAlgebra.Matrix.Kronecker

/-!
The block determinant identity in Sec. S5d, before absolute values.
All three coordinates have the same finite index type I. The two matrices
B, G below already include the transposes on the BC wire. The proof does
not assume that any of the blocks are nonsingular.
-/
open Matrix
open scoped Kronecker
noncomputable section
namespace BlockDet

variable {I R : Type} [DecidableEq I] [CommRing R]
abbrev Wire (I R : Type) := Matrix (I × I) (I × I) R

def swapAux (I : Type) : (I × I) × I ≃ (I × I) × I where
  toFun x := ((x.1.1, x.2), x.1.2)
  invFun x := ((x.1.1, x.2), x.1.2)
  left_inv _ := rfl
  right_inv _ := rfl

def leftWire (M : Wire I R) := M ⊗ₖ (1 : Matrix I I R)
def rightWire (M : Wire I R) :=
  reindex (swapAux I) (swapAux I) (leftWire M)

def control (A : I → Matrix I I R) : Wire I R :=
  reindex (Equiv.prodComm I I) (Equiv.prodComm I I) (blockDiagonal A)

theorem left_entry (M : Wire I R) (i a b j c d : I) :
    leftWire M ((i,a),b) ((j,c),d) = M (i,a) (j,c) * (if b = d then 1 else 0) := by
  rw [leftWire, kronecker_apply, one_apply]

theorem right_entry (M : Wire I R) (i a b j c d : I) :
    rightWire M ((i,a),b) ((j,c),d) = M (i,b) (j,d) * (if a = c then 1 else 0) :=
  left_entry M i b a j d c

theorem control_entry (A : I → Matrix I I R) (i a j b : I) :
    control A (i,a) (j,b) = if i = j then A i a b else 0 := rfl

variable [Fintype I]

theorem left_det (M : Wire I R) : (leftWire M).det = M.det ^ Fintype.card I := by
  simp [leftWire, det_kronecker]

theorem right_det (M : Wire I R) : (rightWire M).det = M.det ^ Fintype.card I := by
  rw [rightWire, det_reindex_self, left_det]

theorem control_det (A : I → Matrix I I R) : (control A).det = ∏ i, (A i).det := by
  rw [control, det_reindex_self, det_blockDiagonal]

theorem measured (B E : Wire I R) (i x c j a y : I) :
    (rightWire B * leftWire E) ((i,x),c) ((j,a),y) =
      ∑ l, B (i,c) (l,y) * E (l,x) (j,a) := by
  simp [Matrix.mul_apply, Fintype.sum_prod_type, left_entry, right_entry,
    mul_ite, ite_mul]

theorem phased (F : Matrix I I R) (A G : I → Matrix I I R) (i x c j a y : I) :
    (leftWire (control A) * leftWire (F ⊗ₖ (1 : Matrix I I R)) *
      rightWire (control G)) ((i,x),c) ((j,a),y) = A i x a * F i j * G j c y := by
  simp [Matrix.mul_apply, Fintype.sum_prod_type, left_entry, right_entry,
    control_entry, one_apply, mul_ite, ite_mul]

theorem factor (B E : Wire I R) (F : Matrix I I R) (A G : I → Matrix I I R)
    (h : ∀ i x c j a y, (∑ l, B (i,c) (l,y) * E (l,x) (j,a)) =
      A i x a * F i j * G j c y) :
    rightWire B * leftWire E = leftWire (control A) *
      leftWire (F ⊗ₖ (1 : Matrix I I R)) * rightWire (control G) := by
  apply Matrix.ext
  rintro ⟨⟨i,x⟩,c⟩ ⟨⟨j,a⟩,y⟩
  rw [measured, phased, h]

theorem identity (B E : Wire I R) (F : Matrix I I R) (A G : I → Matrix I I R)
    (h : ∀ i x c j a y, (∑ l, B (i,c) (l,y) * E (l,x) (j,a)) =
      A i x a * F i j * G j c y) :
    (B.det * E.det) ^ Fintype.card I =
      ((∏ i, (A i).det) * F.det ^ Fintype.card I *
        (∏ j, (G j).det)) ^ Fintype.card I := by
  have t := congrArg Matrix.det (factor B E F A G h)
  simpa only [det_mul, right_det, left_det, control_det, det_kronecker,
    det_one, one_pow, mul_one, mul_pow] using t

#print axioms factor
#print axioms identity
end BlockDet
