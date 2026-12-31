# Demostraciones

Proyecto de [Lean 4](https://lean-lang.org) sin dependencias que comprueba las fórmulas
de la app.

```bash
cd formal
lake build                             # comprueba todas las demostraciones
lake env lean ChatAnalyzer/Audit.lean  # axiomas usados; no debe aparecer sorryAx
```

| Archivo | Qué demuestra | Consecuencia en la app |
| --- | --- | --- |
| `Equity` | El Gini anterior nunca pasaba de 1/n; el índice normalizado va de 0 a 1 y alcanza ambos extremos | `lib/src/analysis/equity.dart` |
| `Flow` | Responder y ser respondido difieren como mucho en el número de conversaciones; en un chat de dos la reciprocidad es forzosa | Se quitó "equidad al escuchar"; "Relaciones clave" solo sale en grupos |
| `Influence` | Con flujo equilibrado, PageRank es proporcional a la actividad | El podio usa la tasa de respuesta |
| `Conversations` | La segmentación no pierde mensajes; un umbral por percentil es circular; la mediana resiste valores extremos | `interaction_analyzer.dart` |
| `Order` | Con solo el minuto no se puede recuperar el orden; con la posición en el archivo, sí | `ChatMessage.index` |
| `Messages` | Cotas de valencia, mezcla, intensidad y vocabulario | `message_metrics.dart` |
| `Parser` | No se pierde ninguna línea; se recuperan los mensajes originales si ninguna continuación imita una cabecera, y sin esa condición es imposible; el archivo se puede leer por partes | `chat_scanner.dart` |

## Qué no demuestra

- Que el código Dart sea idéntico a estas definiciones: se escribió siguiéndolas y
  `verified_properties_test.dart` y `chat_scanner_test.dart` comprueban las mismas
  propiedades con datos aleatorios.
- Que el sentimiento detectado sea el que quiso expresar la persona. Las fórmulas están
  acotadas y son coherentes, pero dependen de un diccionario y no entienden la ironía.
- Que una fecha como 1/5 sea 1 de mayo o 5 de enero cuando nada en el archivo lo
  aclara: se supone día/mes.
- Dónde termina una conversación: el umbral es una estimación.
