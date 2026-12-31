/-!
# Conversaciones y tiempos de respuesta
-/
namespace Conversations

/-- Corta la lista de instantes donde el hueco supera `t`. -/
def segment (t : Nat) : List Nat → List (List Nat)
  | [] => []
  | [x] => [[x]]
  | x :: y :: r =>
    if y - x ≤ t then
      match segment t (y :: r) with
      | c :: cs => (x :: c) :: cs
      | [] => [[x]]
    else [x] :: segment t (y :: r)

/-- Número de huecos mayores que `t`. -/
def breaks (t : Nat) : List Nat → Nat
  | x :: y :: r => (if y - x ≤ t then 0 else 1) + breaks t (y :: r)
  | _ => 0

/-- No se pierde, repite ni reordena ningún mensaje. -/
theorem segment_flatten (t : Nat) : ∀ l, (segment t l).flatten = l
  | [] => rfl
  | [x] => rfl
  | x :: y :: r => by
    have ih := segment_flatten t (y :: r)
    simp only [segment]
    split
    · split
      · next h => simp [h] at ih ⊢; exact ih
      · next h => simp [h] at ih
    · simp [ih]

/-- Dentro de una conversación ningún hueco supera el umbral. -/
theorem segment_gaps (t : Nat) : ∀ l, ∀ c ∈ segment t l, breaks t c = 0
  | [] => by simp [segment]
  | [x] => by simp [segment, breaks]
  | x :: y :: r => by
    have ih := segment_gaps t (y :: r)
    have hf := segment_flatten t (y :: r)
    simp only [segment]
    split
    · next hxy =>
      split
      · next c cs h =>
        rw [h] at ih hf
        intro d hd
        rcases List.mem_cons.mp hd with rfl | hd
        · have hc := ih c (by simp)
          cases c with
          | nil => simp [breaks]
          | cons z zs =>
            have : z = y := by simp at hf; exact hf.1
            subst this
            simp [breaks, hxy, hc]
        · exact ih d (List.mem_cons_of_mem _ hd)
      · simp [breaks]
    · intro d hd
      rcases List.mem_cons.mp hd with rfl | hd
      · simp [breaks]
      · exact ih d hd

/-- Hay exactamente una conversación más que huecos largos. -/
theorem segment_length (t : Nat) : ∀ x r, (segment t (x :: r)).length = breaks t (x :: r) + 1
  | x, [] => rfl
  | x, y :: r => by
    have ih := segment_length t y r
    simp only [segment, breaks]
    split
    · split
      · next h => simp [h] at ih ⊢; omega
      · next h => simp [h] at ih
    · simp [ih]; omega

/-! ## El umbral "natural" era circular -/

theorem countP_gt_le (l : List Nat) (hs : l.Pairwise (· ≤ ·)) (i : Nat) (hi : i < l.length) :
    l.countP (fun x => decide (l[i] < x)) ≤ l.length - 1 - i := by
  induction l generalizing i with
  | nil => simp at hi
  | cons a as ih =>
    rw [List.pairwise_cons] at hs
    cases i with
    | zero =>
      simp only [List.getElem_cons_zero, List.countP_cons]
      have := List.countP_le_length (p := fun x => decide (a < x)) (l := as)
      simp; exact this
    | succ i =>
      have hi' : i < as.length := by simpa using hi
      have h1 : ¬ as[i] < a := by have := hs.1 _ (List.getElem_mem hi'); omega
      have := ih hs.2 i hi'
      simp only [List.getElem_cons_succ, List.countP_cons, h1, decide_false,
        List.length_cons]
      simp; omega

/-- Si los huecos son distintos, por encima del que ocupa la posición `i` hay exactamente
`n - 1 - i`. Con el percentil 90, el 10 % de los huecos eran siempre "cortes": el número de
conversaciones dependía de cuántos mensajes había, no de las pausas del chat. -/
theorem percentile_is_circular (l : List Nat) (hs : l.Pairwise (· < ·)) (i : Nat)
    (hi : i < l.length) :
    l.countP (fun x => decide (l[i] < x)) = l.length - 1 - i := by
  induction l generalizing i with
  | nil => simp at hi
  | cons a as ih =>
    rw [List.pairwise_cons] at hs
    cases i with
    | zero =>
      simp only [List.getElem_cons_zero, List.countP_cons]
      have : as.countP (fun x => decide (a < x)) = as.length := by
        rw [List.countP_eq_length]; intro x hx; simpa using hs.1 x hx
      simp [this]
    | succ i =>
      have hi' : i < as.length := by simpa using hi
      have h1 : ¬ as[i] < a := by have := hs.1 _ (List.getElem_mem hi'); omega
      have := ih hs.2 i hi'
      simp only [List.getElem_cons_succ, List.countP_cons, h1, decide_false,
        List.length_cons]
      simp; omega

/-! ## Mediana en lugar de media -/

theorem countP_le_of_lt (c : Nat) (l : List Nat) (hs : l.Pairwise (· ≤ ·)) (i : Nat)
    (hi : i < l.length) (hc : c < l[i]) : l.countP (fun x => decide (x ≤ c)) ≤ i := by
  induction l generalizing i with
  | nil => simp at hi
  | cons a as ih =>
    rw [List.pairwise_cons] at hs
    cases i with
    | zero =>
      simp only [List.getElem_cons_zero] at hc
      have : (a :: as).countP (fun x => decide (x ≤ c)) = 0 := by
        rw [List.countP_eq_zero]
        intro x hx
        rcases List.mem_cons.mp hx with rfl | hx
        · simp; omega
        · have := hs.1 x hx; simp; omega
      omega
    | succ i =>
      have := ih hs.2 i (by simpa using hi) (by simpa using hc)
      rw [List.countP_cons]
      split <;> omega

/-- Si más de la mitad de las respuestas tardan como mucho `c`, la mediana también. -/
theorem median_le (l : List Nat) (hs : l.Pairwise (· ≤ ·)) (c : Nat)
    (hl : l.length / 2 < l.length)
    (h : l.length / 2 < l.countP (fun x => decide (x ≤ c))) : l[l.length / 2] ≤ c :=
  Nat.le_of_not_lt fun hc => Nat.not_le_of_lt h (countP_le_of_lt c l hs _ hl hc)

/-- La media no cumple eso: cuatro respuestas de 1 minuto y una de 10 horas "promedian"
más de 2 horas. -/
example : [1, 1, 1, 1, 600].sum / 5 = 120 := by decide

/-- WhatsApp solo guarda el minuto: el error de un tiempo de respuesta es menor de 60 s. -/
theorem minute_resolution (a b : Nat) (h : a ≤ b) :
    b - a < (b / 60 - a / 60) * 60 + 60 ∧ (b / 60 - a / 60) * 60 < b - a + 60 := by omega

end Conversations
