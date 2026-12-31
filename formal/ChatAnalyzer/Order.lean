/-!
# Orden de los mensajes

WhatsApp solo guarda el minuto. La app agrupaba por autor y reordenaba por fecha, con lo que
los mensajes del mismo minuto perdían su orden real.
-/
namespace Order

structure Msg where
  author : Nat
  minute : Nat
  index : Nat
deriving DecidableEq, Repr

/-- Orden real del archivo: 1, 2, 1, 2 en el mismo minuto (tres respuestas). -/
def chat : List Msg := [⟨1, 0, 0⟩, ⟨2, 0, 1⟩, ⟨1, 0, 2⟩, ⟨2, 0, 3⟩]

def byAuthor : List Msg := chat.filter (·.author = 1) ++ chat.filter (·.author = 2)

/-- Agrupar por autor deja una lista ya ordenada por minuto, pero con otro orden: ningún
algoritmo que solo mire la fecha puede recuperar el original. -/
theorem minute_sort_loses_order :
    byAuthor.Pairwise (·.minute ≤ ·.minute) ∧ byAuthor.Perm chat ∧ byAuthor ≠ chat := by
  decide

def before (a b : Msg) : Prop := a.minute < b.minute ∨ (a.minute = b.minute ∧ a.index < b.index)

/-- Con la posición en el archivo como desempate solo hay un resultado posible: cualquier
algoritmo de ordenación devuelve el orden original. -/
theorem order_recovered (l l' : List Msg) (hp : l'.Perm l)
    (h : l.Pairwise before) (h' : l'.Pairwise before) : l' = l := by
  apply List.Perm.eq_of_pairwise (le := before) _ h' h hp
  intro a b _ _ hab hba
  unfold before at hab hba
  omega

end Order
