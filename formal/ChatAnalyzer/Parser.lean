/-!
# Lectura del chat exportado

Una línea es una cabecera ("fecha - autor: texto") o la continuación del mensaje anterior.
`head` decide cuál de las dos cosas es: `some m` si es cabecera, `none` si no.
-/
namespace Parser
variable {L M : Type}

/-- Un mensaje: su cabecera y sus líneas de continuación. -/
abbrev Entry (M L : Type) := M × List L

/-- Líneas anteriores a la primera cabecera, y mensajes. Recorre el archivo una sola vez. -/
def parse (head : L → Option M) : List L → List L × List (Entry M L)
  | [] => ([], [])
  | l :: ls =>
    let (pre, es) := parse head ls
    match head l with
    | some m => ([], (m, pre) :: es)
    | none => (l :: pre, es)

/-- Escribe los mensajes como lo hace WhatsApp. -/
def render (line : M → L) (es : List (Entry M L)) : List L :=
  es.flatMap fun e => line e.1 :: e.2

/-- **No se pierde ni se inventa nada**: las líneas leídas, puestas en orden, son el
archivo. El parser anterior borraba líneas del usuario que contuvieran "creó el grupo". -/
theorem parse_lossless (head : L → Option M) (line : M → L)
    (sound : ∀ l m, head l = some m → line m = l) (ls : List L) :
    (parse head ls).1 ++ render line (parse head ls).2 = ls := by
  induction ls with
  | nil => rfl
  | cons l ls ih =>
    simp only [parse]
    split
    · next m h => simp [render, sound l m h] at ih ⊢; exact ih
    · simp at ih ⊢; exact ih

theorem parse_append_plain (head : L → Option M) (xs ls : List L)
    (h : ∀ x ∈ xs, head x = none) :
    parse head (xs ++ ls) = (xs ++ (parse head ls).1, (parse head ls).2) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    have hx := h x (by simp)
    have := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    simp [parse, hx, this]

/-- **Corrección**: leer lo que WhatsApp escribió devuelve los mensajes originales, en su
orden, siempre que ninguna línea de continuación parezca una cabecera. -/
theorem parse_render (head : L → Option M) (line : M → L)
    (complete : ∀ m, head (line m) = some m) (es : List (Entry M L))
    (plain : ∀ e ∈ es, ∀ l ∈ e.2, head l = none) :
    parse head (render line es) = ([], es) := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    have he := plain e (by simp)
    have := ih (fun d hd => plain d (List.mem_cons_of_mem _ hd))
    have hr : render line (e :: es) = line e.1 :: (e.2 ++ render line es) := by
      simp [render]
    rw [hr]
    simp [parse, complete, parse_append_plain head _ _ he, this]

/-- **Esa condición no se puede quitar.** Un mensaje cuya segunda línea imita una cabecera
y dos mensajes seguidos producen el mismo archivo: ningún parser puede distinguirlos. -/
theorem format_is_ambiguous (line : M → L) (a b : M) :
    render line [(a, [line b])] = render line [(a, []), (b, [])] ∧
    [((a, [line b]) : Entry M L)] ≠ [(a, []), (b, [])] := by
  constructor
  · simp [render]
  · intro h; simpa using congrArg List.length h

/-- El archivo se puede cortar antes de cualquier cabecera y leer las partes por separado. -/
theorem parse_split (head : L → Option M) (xs ys : List L) (h : (parse head ys).1 = []) :
    parse head (xs ++ ys) =
      ((parse head xs).1, (parse head xs).2 ++ (parse head ys).2) := by
  induction xs with
  | nil => simp only [List.nil_append, parse]; rw [← h]
  | cons x xs ih =>
    simp only [List.cons_append, parse, ih]
    split <;> simp

/-! ## Autor y texto -/

/-- Corta en el primer ": ". -/
def splitAuthor : List Char → Option (List Char × List Char)
  | ':' :: ' ' :: t => some ([], t)
  | c :: t => (splitAuthor t).map fun (a, x) => (c :: a, x)
  | [] => none

/-- Si el nombre no contiene ':', se recuperan exactamente el autor y el texto, aunque el
texto tenga más ": ". -/
theorem splitAuthor_correct (a x : List Char) (h : ':' ∉ a) :
    splitAuthor (a ++ ':' :: ' ' :: x) = some (a, x) := by
  induction a with
  | nil => simp [splitAuthor]
  | cons c a ih =>
    have hc : c ≠ ':' := fun e => h (by simp [e])
    have := ih (fun hm => h (List.mem_cons_of_mem _ hm))
    rw [List.cons_append, splitAuthor, this]
    · rfl
    · intro _ e _; exact hc e

/-! ## Fechas: ¿día/mes o mes/día? -/

def validDM (a b : Nat) : Prop := 1 ≤ a ∧ a ≤ 31 ∧ 1 ≤ b ∧ b ≤ 12

/-- Basta una fecha cuyo primer número pase de 12 para descartar mes/día en todo el
archivo (y al revés). -/
theorem order_decided {a b : Nat} (h : 12 < a) : ¬ validDM b a := by
  unfold validDM; omega

/-- Si ambos números son ≤ 12 la fecha sola no decide: las dos lecturas son válidas. -/
theorem order_ambiguous {a b : Nat} (ha : 1 ≤ a ∧ a ≤ 12) (hb : 1 ≤ b ∧ b ≤ 12) :
    validDM a b ∧ validDM b a := by
  unfold validDM; omega

/-! ## Reloj de 12 horas -/

def to24 (h : Nat) (pm : Bool) : Nat := h % 12 + if pm then 12 else 0

theorem to24_correct : ∀ h : Fin 24,
    to24 (if h.val % 12 = 0 then 12 else h.val % 12) (decide (12 ≤ h.val)) = h.val := by
  decide

end Parser
