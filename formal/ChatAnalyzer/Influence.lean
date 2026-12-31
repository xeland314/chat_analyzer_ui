/-!
# "Podio de influencia" (PageRank)

`w i j` es el número de respuestas de `i` a `j`. PageRank sigue la cadena de Markov
`P i j = w i j / (fila i)`. Se demuestra que, si el flujo está equilibrado (y `Flow.flow`
dice que lo está salvo un mensaje por conversación), la distribución estacionaria es
proporcional al número de respuestas dadas: "influencia" era actividad con otro nombre.
-/
namespace Influence
variable {ι : Type}

def sumR (L : List ι) (f : ι → Rat) : Rat := (L.map f).sum

theorem sumR_congr {L : List ι} {f g : ι → Rat} (h : ∀ i ∈ L, f i = g i) :
    sumR L f = sumR L g := by
  unfold sumR
  rw [List.map_congr_left h]

theorem sumR_div (L : List ι) (f : ι → Rat) (c : Rat) :
    sumR L (fun i => f i / c) = sumR L f / c := by
  unfold sumR
  induction L with
  | nil => simp [Rat.div_def]
  | cons x xs ih => simp only [List.map_cons, List.sum_cons, ih]; grind

/-- Si por filas y por columnas suma lo mismo, `π i = fila i / total` es estacionaria. -/
theorem stationary_is_activity (L : List ι) (w : ι → ι → Rat) (total : Rat)
    (zero_row : ∀ i ∈ L, sumR L (w i) = 0 → ∀ j ∈ L, w i j = 0)
    (balanced : ∀ j ∈ L, sumR L (fun i => w i j) = sumR L (w j)) :
    ∀ j ∈ L, sumR L (fun i => sumR L (w i) / total * (w i j / sumR L (w i)))
      = sumR L (w j) / total := by
  intro j hj
  rw [← balanced j hj, ← sumR_div]
  apply sumR_congr
  intro i hi
  by_cases h : sumR L (w i) = 0
  · rw [zero_row i hi h j hj, h]; grind
  · grind

/-! ## Tasa de respuesta

La sustituye `k / n`: de los `n` turnos de una persona, cuántos (`k`) recibieron respuesta. (Por
`Flow.flow`, los que no la recibieron son justo los que cierran una conversación.)
Se ordena por `(k + 1) / (n + 2)`, para que un solo turno afortunado no gane el podio. -/

/-- Está estrictamente entre 0 y 1. -/
theorem smoothed_bounds {k n : Nat} (h : k ≤ n) : 0 < k + 1 ∧ k + 1 < n + 2 := by omega

/-- Más respuestas con los mismos turnos nunca empeora el puesto. -/
theorem smoothed_mono {k k' n : Nat} (h : k ≤ k') :
    (k + 1) * (n + 2) ≤ (k' + 1) * (n + 2) := Nat.mul_le_mul_right _ (by omega)

/-- Con una tasa bruta perfecta, más evidencia siempre puntúa más. -/
theorem smoothed_evidence {n m : Nat} (h : n < m) :
    (n + 1) * (m + 2) < (m + 1) * (n + 2) := by
  simp only [Nat.add_mul, Nat.mul_add, Nat.mul_comm m n]; omega

end Influence
