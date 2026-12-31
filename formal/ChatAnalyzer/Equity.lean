/-!
# Equidad de participación (índice de Gini)

`pairSum l` suma `|x - y|` sobre los pares no ordenados. El índice normalizado que usa la
app es `pairSum l / ((n - 1) * sum l)`, y la equidad mostrada es su complemento a 1.
-/
namespace Equity

def dist (a b : Nat) : Nat := (a - b) + (b - a)

def distTo (x : Nat) : List Nat → Nat
  | [] => 0
  | y :: ys => dist x y + distTo x ys

def pairSum : List Nat → Nat
  | [] => 0
  | x :: xs => distTo x xs + pairSum xs

theorem distTo_le (x : Nat) (l : List Nat) : distTo x l ≤ l.length * x + l.sum := by
  induction l with
  | nil => simp [distTo]
  | cons y ys ih =>
    simp only [distTo, dist, List.length_cons, List.sum_cons, Nat.add_mul, Nat.one_mul]
    omega

/-- Cota superior: `pairSum l ≤ (n - 1) * sum l`, escrita sin restas. El índice
normalizado está, por tanto, en `[0, 1]`. -/
theorem pairSum_le (l : List Nat) : pairSum l + l.sum ≤ l.length * l.sum := by
  induction l with
  | nil => simp [pairSum]
  | cons x xs ih =>
    have h := distTo_le x xs
    simp only [pairSum, List.length_cons, List.sum_cons, Nat.add_mul, Nat.mul_add, Nat.one_mul]
    omega

theorem distTo_replicate_zero (t k : Nat) : distTo t (List.replicate k 0) = k * t := by
  induction k with
  | zero => simp [distTo]
  | succ k ih =>
    simp only [List.replicate_succ, distTo, dist, ih, Nat.add_mul]
    omega

theorem pairSum_replicate (c k : Nat) : pairSum (List.replicate k c) = 0 := by
  have h : ∀ k, distTo c (List.replicate k c) = 0 := by
    intro k
    induction k with
    | zero => rfl
    | succ k ih => simp [List.replicate_succ, distTo, dist, ih]
  induction k with
  | zero => rfl
  | succ k ih => simp [List.replicate_succ, pairSum, h, ih]

/-- La cota se alcanza: si una sola persona escribe todo, el índice normalizado es 1. -/
theorem pairSum_monopoly (t k : Nat) : pairSum (t :: List.replicate k 0) = k * t := by
  simp [pairSum, distTo_replicate_zero, pairSum_replicate]

theorem distTo_eq_zero {x : Nat} {l : List Nat} : distTo x l = 0 ↔ ∀ y ∈ l, x = y := by
  induction l with
  | nil => simp [distTo]
  | cons y ys ih =>
    simp only [distTo, Nat.add_eq_zero_iff, ih, List.mem_cons, forall_eq_or_imp, dist]
    constructor
    · rintro ⟨h, t⟩; exact ⟨by omega, t⟩
    · rintro ⟨h, t⟩; exact ⟨by omega, t⟩

/-- El índice es 0 exactamente cuando todos participan por igual. -/
theorem pairSum_eq_zero (l : List Nat) : pairSum l = 0 ↔ ∀ x ∈ l, ∀ y ∈ l, x = y := by
  induction l with
  | nil => simp [pairSum]
  | cons a as ih =>
    simp only [pairSum, Nat.add_eq_zero_iff, distTo_eq_zero, ih, List.mem_cons]
    constructor
    · rintro ⟨h, t⟩ x (rfl | hx) y (rfl | hy)
      · rfl
      · exact h y hy
      · exact (h x hx).symm
      · exact t x hx y hy
    · intro h
      exact ⟨fun y hy => h a (.inl rfl) y (.inr hy),
        fun x hx y hy => h x (.inr hx) y (.inr hy)⟩

/-! ## La fórmula anterior era incorrecta

La app calculaba `(2 * pairSum) / (2 * n² * sum)`: dividía por la suma en vez de por la
media. -/

/-- Con esa fórmula el resultado nunca pasa de `1 / n` (numerador · n ≤ denominador):
con 10 personas, el monopolio total daba menos de 0,1, "casi igualdad perfecta". -/
theorem old_gini_le (l : List Nat) :
    (2 * pairSum l) * l.length ≤ 2 * l.length * l.length * l.sum := by
  have h : pairSum l ≤ l.length * l.sum := by have := pairSum_le l; omega
  calc (2 * pairSum l) * l.length ≤ (2 * (l.length * l.sum)) * l.length :=
        Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ h)
    _ = 2 * l.length * l.length * l.sum := by
        simp [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]

/-- Monopolio entre cuatro: antes 600/3200 = 0,1875; ahora 300/300 = 1. -/
example : 2 * pairSum [100, 0, 0, 0] = 600 ∧ 2 * 4 * 4 * [100, 0, 0, 0].sum = 3200 ∧
    pairSum [100, 0, 0, 0] = (4 - 1) * [100, 0, 0, 0].sum := by decide

end Equity
