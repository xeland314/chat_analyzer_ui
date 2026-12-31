/-!
# Medidas de cada mensaje

`p` y `n` son la carga positiva y negativa encontrada (enteros: décimas de punto) y `k` la
constante que suaviza.
-/
namespace Messages

/-! ## Valencia `(p - n) / (p + n + k)` -/

/-- Está estrictamente entre -1 y 1: no satura. -/
theorem valence_bounds (p n k : Int) (hp : 0 ≤ p) (hn : 0 ≤ n) (hk : 0 < k) :
    -(p + n + k) < p - n ∧ p - n < p + n + k := by omega

/-- Intercambiar cargas cambia el signo: no favorece a ningún lado. -/
theorem valence_symm (p n : Int) : n - p = -(p - n) := by omega

/-- Añadir carga positiva siempre sube la valencia (en productos cruzados). -/
theorem valence_mono (p p' n k : Int) (hn : 0 ≤ n) (hk : 0 < k) (h : p < p') :
    (p - n) * (p' + n + k) < (p' - n) * (p + n + k) := by
  have : 0 < (p' - p) * (2 * n + k) := Int.mul_pos (by omega) (by omega)
  grind

/-- La fórmula anterior recortaba a ±1. Con pesos de 1 a 5 una sola palabra ya saturaba:
"ok" (1,2) y "amor" (4,0) valían lo mismo. -/
theorem old_score_saturates (a b : Int) (ha : 10 ≤ a) (hb : 10 ≤ b) :
    min a 10 = min b 10 := by omega

/-! ## Ambivalencia `2 * min p n / (p + n)` -/

theorem mixed_bounds (p n : Nat) : 2 * min p n ≤ p + n := by omega

/-- Vale 1 solo si ambas cargas se igualan, y 0 solo si falta alguna. -/
theorem mixed_eq_one (p n : Nat) : 2 * min p n = p + n ↔ p = n := by omega

theorem mixed_eq_zero (p n : Nat) : 2 * min p n = 0 ↔ p = 0 ∨ n = 0 := by omega

/-! ## Intensidad `1 - Π (1 - xᵢ)` -/

def calm : List Rat → Rat
  | [] => 1
  | x :: xs => (1 - x) * calm xs

theorem calm_bounds (l : List Rat) (h : ∀ x ∈ l, 0 ≤ x ∧ x ≤ 1) :
    0 ≤ calm l ∧ calm l ≤ 1 := by
  induction l with
  | nil => simp [calm]; decide
  | cons x xs ih =>
    have hx := h x (by simp)
    have ⟨i0, i1⟩ := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    have a : 0 ≤ (1 - x) * calm xs := Rat.mul_nonneg (by grind) i0
    have b : 0 ≤ x * calm xs := Rat.mul_nonneg hx.1 i0
    simp only [calm]
    constructor <;> grind

/-- Una señal más nunca baja la intensidad. -/
theorem calm_antitone (x : Rat) (l : List Rat) (hx : 0 ≤ x)
    (h : ∀ y ∈ l, 0 ≤ y ∧ y ≤ 1) : calm (x :: l) ≤ calm l := by
  have b : 0 ≤ x * calm l := Rat.mul_nonneg hx (calm_bounds l h).1
  simp only [calm]; grind

/-! ## Variedad de vocabulario

Palabras distintas esperadas al sacar `s` al azar de `N`: una palabra que aparece `f`
veces falta con probabilidad `falling (N - f) s / falling N s`. -/

/-- `n * (n - 1) * ... ` (`s` factores): maneras de sacar `s` palabras en orden. -/
def falling (n : Nat) : Nat → Nat
  | 0 => 1
  | s + 1 => falling n s * (n - s)

/-- Es una probabilidad: el numerador no supera al denominador. -/
theorem absent_le_one (N f s : Nat) : falling (N - f) s ≤ falling N s := by
  induction s with
  | zero => exact Nat.le_refl _
  | succ s ih => exact Nat.mul_le_mul ih (by omega)

/-- Con al menos `s` palabras el denominador no es cero. -/
theorem falling_pos {N s : Nat} (h : s ≤ N) : 0 < falling N s := by
  induction s with
  | zero => exact Nat.one_pos
  | succ s ih => exact Nat.mul_pos (ih (by omega)) (by omega)

end Messages
