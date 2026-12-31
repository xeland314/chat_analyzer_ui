/-!
# Quién responde a quién

Una conversación es la lista de autores en orden. Una "respuesta" es un cambio de autor
entre mensajes consecutivos.
-/
namespace Flow
variable {α : Type} [DecidableEq α]

/-- Veces que alguien escribe después de `a` (a `a` le responden). -/
def leaves (a : α) : List α → Nat
  | x :: y :: t => (if x = a ∧ y ≠ a then 1 else 0) + leaves a (y :: t)
  | _ => 0

/-- Veces que `a` escribe después de otra persona (`a` responde). -/
def enters (a : α) : List α → Nat
  | x :: y :: t => (if x ≠ a ∧ y = a then 1 else 0) + enters a (y :: t)
  | _ => 0

/-- Veces que `b` escribe justo después de `a`. -/
def trans (a b : α) : List α → Nat
  | x :: y :: t => (if x = a ∧ y = b then 1 else 0) + trans a b (y :: t)
  | _ => 0

def starts (a : α) : List α → Nat
  | [] => 0
  | x :: _ => if x = a then 1 else 0

def ends (a : α) : List α → Nat
  | [] => 0
  | [x] => if x = a then 1 else 0
  | _ :: y :: t => ends a (y :: t)

theorem starts_le (a : α) (l : List α) : starts a l ≤ 1 := by
  cases l with
  | nil => simp [starts]
  | cons => simp only [starts]; split <;> omega

theorem ends_le (a : α) : ∀ l : List α, ends a l ≤ 1
  | [] => by simp [ends]
  | [x] => by simp only [ends]; split <;> omega
  | _ :: y :: t => by simpa only [ends] using ends_le a (y :: t)

/-- **Conservación del flujo.** Respuestas dadas + inicios = respuestas recibidas + cierres. -/
theorem flow (a : α) : ∀ l : List α, enters a l + starts a l = leaves a l + ends a l
  | [] => by simp [enters, leaves, starts, ends]
  | [x] => by simp [enters, leaves, starts, ends]
  | x :: y :: t => by
    have ih := flow a (y :: t)
    simp only [enters, leaves, starts, ends] at ih ⊢
    by_cases hx : x = a <;> by_cases hy : y = a <;> simp [hx, hy] at ih ⊢ <;> omega

/-- En todo el chat, responder y ser respondido difieren como mucho en el número de
conversaciones. Por eso "equidad al hablar" y "equidad al escuchar" medían lo mismo. -/
theorem speaking_eq_listening (a : α) (cs : List (List α)) :
    (cs.map (enters a)).sum ≤ (cs.map (leaves a)).sum + cs.length ∧
    (cs.map (leaves a)).sum ≤ (cs.map (enters a)).sum + cs.length := by
  induction cs with
  | nil => simp
  | cons c cs ih =>
    have h := flow a c
    have := starts_le a c
    have := ends_le a c
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    omega

/-- **En un chat de dos la reciprocidad es forzosa.** `a → b` y `b → a` se alternan, así que
difieren como mucho en 1 por conversación: "par fuerte" salía siempre, dijera lo que dijera
el chat, y "monólogo" casi nunca podía salir. -/
theorem two_person_reciprocity {a b : α} (hab : a ≠ b) :
    ∀ l : List α, (∀ x ∈ l, x = a ∨ x = b) →
      trans a b l + starts b l = trans b a l + ends b l
  | [], _ => by simp [trans, starts, ends]
  | [x], _ => by simp [trans, starts, ends]
  | x :: y :: t, h => by
    have ih := two_person_reciprocity hab (y :: t) (fun z hz => h z (List.mem_cons_of_mem _ hz))
    have hx := h x (by simp)
    have hy := h y (by simp)
    have hba : b ≠ a := fun e => hab e.symm
    simp only [trans, starts, ends] at ih ⊢
    rcases hx with rfl | rfl <;> rcases hy with rfl | rfl <;>
      simp [hab, hba] at ih ⊢ <;> omega

/-- Lo mismo para el chat completo. -/
theorem two_person_reciprocity_chat {a b : α} (hab : a ≠ b) (cs : List (List α))
    (h : ∀ c ∈ cs, ∀ x ∈ c, x = a ∨ x = b) :
    (cs.map (trans a b)).sum ≤ (cs.map (trans b a)).sum + cs.length ∧
    (cs.map (trans b a)).sum ≤ (cs.map (trans a b)).sum + cs.length := by
  induction cs with
  | nil => simp
  | cons c cs ih =>
    have := two_person_reciprocity hab c (h c (by simp))
    have := ih (fun d hd => h d (List.mem_cons_of_mem _ hd))
    have := starts_le b c
    have := ends_le b c
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    omega

end Flow
