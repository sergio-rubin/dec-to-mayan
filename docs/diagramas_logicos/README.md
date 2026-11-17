# Diagramas lógicos por módulo

Estos diagramas representan la lógica implementada en los archivos VHDL del
proyecto. Se dividieron por función para que los nombres y las conexiones sean
legibles. Cada dibujo está disponible en SVG, PNG y PDF; el archivo DOT queda
como fuente editable de Graphviz.

## Orden recomendado

1. [`01_arquitectura_general.svg`](01_arquitectura_general.svg)
2. [`02_barrido_teclado.svg`](02_barrido_teclado.svg)
3. [`03_captura_validacion.svg`](03_captura_validacion.svg)
4. [`04_conversion_base20.svg`](04_conversion_base20.svg)
5. [`05_decodificador_maya.svg`](05_decodificador_maya.svg)
6. [`06_etapa_salida_led.svg`](06_etapa_salida_led.svg)

## Convenciones

- `&` es una compuerta AND y `>=1` una OR.
- `NOT` es un inversor; `=`, `<=` y `>=` son comparadores digitales.
- `MUX` selecciona una de sus entradas.
- `D/Q` representa un flip-flop D; `4 x D/Q` son cuatro flip-flops iguales.
- Una línea gruesa azul representa un bus de varios bits.
- El sufijo `_n` indica señal activa en bajo.

Los buses repetidos se dibujan una sola vez. Por ejemplo, el registro BCD de
cuatro bits aparece como `4 x D/Q`: son cuatro celdas D en paralelo, no una
función oculta. La síntesis de Gowin puede reagrupar estas ecuaciones en LUTs,
pero conserva el comportamiento lógico.

Para regenerar las imágenes:

```bash
make diagrams
```

