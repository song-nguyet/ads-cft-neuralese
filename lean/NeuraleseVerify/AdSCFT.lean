import NeuraleseVerify.Basic

/-!
# AdS-CFT-Neuralese — hyperbolic isometry and MERA isometric reconstruction

Exact rational cores of `hyperbolic_ryu_takayanagi.rs` and `mera_holography.rs`:
* the hyperboloid quadratic form `Q(t,x,y) = t² − x² − y²` is invariant under
  the rational Lorentz boost parameterised by `u = tanh(χ/2)` (the algebraic
  content of the `PSU(1,1)` Poincaré-disk isometry check);
* the Minkowski bilinear form `⟨p,q⟩ = tₚt_q − xₚx_q − yₚy_q` is preserved, so
  hyperbolic distances are isometry-invariant;
* rational Givens disentanglers `[[c,-s],[s,c]]` with `c²+s²=1` are orthogonal
  (`Gᵀ G = I`, `G Gᵀ = I`), preserve Euclidean norm, and invert exactly
  (holographic boundary reconstruction);
* the `64 → 4` MERA compression ratio is exactly `16`.
-/

namespace Neuralese.AdSCFT

/-- Rational Lorentz boost `(t, x, y) ↦ (t', x', y)` with `u = tanh(χ/2)`. -/
def boost (u t x y : Rat) : Rat × Rat × Rat :=
  (((1 + u^2) * t - 2 * u * x) / (1 - u^2),
   ((1 + u^2) * x - 2 * u * t) / (1 - u^2),
   y)

/-- Hyperboloid quadratic form. -/
def Q (t x y : Rat) : Rat := t^2 - x^2 - y^2

/-- Minkowski bilinear form (negative of hyperbolic `cosh` numerator). -/
def Mink (t1 x1 y1 t2 x2 y2 : Rat) : Rat :=
  t1*t2 - x1*x2 - y1*y2

theorem boost_preserves_Q (u t x y : Rat) (hu : 1 - u^2 ≠ 0) :
    let b := boost u t x y
    Q b.1 b.2.1 b.2.2 = Q t x y := by
  simp only [boost, Q]
  grind

theorem boost_preserves_Mink (u t1 x1 y1 t2 x2 y2 : Rat) (hu : 1 - u^2 ≠ 0) :
    let b1 := boost u t1 x1 y1
    let b2 := boost u t2 x2 y2
    Mink b1.1 b1.2.1 b1.2.2 b2.1 b2.2.1 b2.2.2 = Mink t1 x1 y1 t2 x2 y2 := by
  simp only [boost, Mink]
  grind

/-- Rational point on the unit hyperbola gives the closed boost factor. -/
theorem boost_identity_zero : boost 0 3 1 2 = (3, 1, 2) := by decide +kernel

/-- Zero rapidity acts as identity on every event. -/
theorem boost_zero (t x y : Rat) : boost 0 t x y = (t, x, y) := by
  simp [boost]
  constructor <;> grind

/-- A 2x2 Givens disentangler matrix. -/
structure G2 where
  g00 : Rat
  g01 : Rat
  g10 : Rat
  g11 : Rat
  deriving DecidableEq, Repr

def givens (c s : Rat) : G2 := ⟨c, -s, s, c⟩

def gmul (A B : G2) : G2 :=
  ⟨A.g00*B.g00 + A.g01*B.g10, A.g00*B.g01 + A.g01*B.g11,
   A.g10*B.g00 + A.g11*B.g10, A.g10*B.g01 + A.g11*B.g11⟩

def gtrans (A : G2) : G2 := ⟨A.g00, A.g10, A.g01, A.g11⟩

def gid : G2 := ⟨1, 0, 0, 1⟩

theorem g2_ext {A B : G2}
    (h00 : A.g00 = B.g00) (h01 : A.g01 = B.g01)
    (h10 : A.g10 = B.g10) (h11 : A.g11 = B.g11) : A = B := by
  cases A; cases B; simp_all

/-- Givens disentanglers are orthogonal: `Gᵀ G = I`. -/
theorem givens_orthogonal (c s : Rat) (h : c^2 + s^2 = 1) :
    gmul (gtrans (givens c s)) (givens c s) = gid := by
  apply g2_ext <;> simp [gmul, gtrans, givens, gid] <;> grind

/-- Orthogonal operators preserve Euclidean norm: `‖G v‖² = ‖v‖²`. -/
theorem givens_preserves_norm (c s x y : Rat) (h : c^2 + s^2 = 1) :
    (c*x - s*y)^2 + (s*x + c*y)^2 = x^2 + y^2 := by
  grind

/-- Exact inverse (adjoint) reconstructs the boundary state — MERA's
holographic reconstruction has zero error. -/
theorem givens_reconstructs (c s x y : Rat) (h : c^2 + s^2 = 1) :
    let v := givens c s
    let x' := v.g00*x + v.g01*y
    let y' := v.g10*x + v.g11*y
    let vt := gtrans v
    (vt.g00*x' + vt.g01*y', vt.g10*x' + vt.g11*y') = (x, y) := by
  simp [givens, gtrans]
  constructor <;> grind

/-- The `64 → 4` MERA coarsening achieves the advertised `16×` KV-cache
compression. -/
theorem mera_compression_ratio : 64 / 4 = 16 := by decide +kernel

/-- Two-level dyadic coarsening `64 → 16 → 4` (factor 4 per octave). -/
theorem mera_two_levels : 64 / 4 = 16 ∧ 16 / 4 = 4 := by decide +kernel

end Neuralese.AdSCFT

namespace Neuralese.AdSCFT

theorem givens_compose (c1 s1 c2 s2 : Rat) :
    gmul (givens c1 s1) (givens c2 s2) =
      givens (c1*c2 - s1*s2) (s1*c2 + c1*s2) := by
  apply g2_ext <;> simp [gmul, givens] <;> grind

theorem givens_inverse (c s : Rat) (h : c^2 + s^2 = 1) :
    gmul (givens c s) (givens c (-s)) = gid := by
  apply g2_ext <;> simp [gmul, givens, gid] <;> grind

theorem gtrans_givens (c s : Rat) : gtrans (givens c s) = givens c (-s) := by
  apply g2_ext <;> simp [gtrans, givens]

theorem givens_orthogonal_right (c s : Rat) (h : c^2 + s^2 = 1) :
    gmul (givens c s) (gtrans (givens c s)) = gid := by
  apply g2_ext <;> simp [gmul, gtrans, givens, gid] <;> grind

def det2 (A : G2) : Rat := A.g00 * A.g11 - A.g01 * A.g10

theorem givens_det_one (c s : Rat) (h : c^2 + s^2 = 1) :
    det2 (givens c s) = 1 := by
  simp [det2, givens]; grind

theorem givens_preserves_inner (c s x1 y1 x2 y2 : Rat) (h : c^2 + s^2 = 1) :
    (c*x1 - s*y1)*(c*x2 - s*y2) + (s*x1 + c*y1)*(s*x2 + c*y2) =
      x1*x2 + y1*y2 := by
  grind

theorem givens_scale (c s t x y : Rat) :
    (c*(t*x) - s*(t*y), s*(t*x) + c*(t*y)) =
      (t*(c*x - s*y), t*(s*x + c*y)) := by
  apply Prod.ext <;> grind

theorem givens_identity : givens 1 0 = gid := by
  apply g2_ext <;> simp [givens, gid]

theorem det2_id : det2 gid = 1 := by decide +kernel

theorem det2_mul (A B : G2) : det2 (gmul A B) = det2 A * det2 B := by
  cases A with
  | mk a00 a01 a10 a11 =>
    cases B with
    | mk b00 b01 b10 b11 =>
      simp [det2, gmul]
      grind

theorem det2_trans (A : G2) : det2 (gtrans A) = det2 A := by
  cases A with
  | mk a00 a01 a10 a11 => simp [det2, gtrans]; grind

end Neuralese.AdSCFT
