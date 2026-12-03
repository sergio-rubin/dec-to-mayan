# Diagnóstico secuencial de LED

Este programa usa las 17 salidas del conversor, una por una. Cada salida permanece en nivel alto durante 3 segundos, que debe encender el LED externo conectado a su entrada del ULN2803. Primero recorre el disco 1 (inferior), luego el disco 2 (superior) y al final el LED de 400. El ciclo completo dura 51 segundos y se repite desde el cero del disco 1. No es necesario pulsar el teclado; sus cuatro filas permanecen en nivel alto.

| Paso | Tiempo desde el arranque | Salida activa | Pin FPGA | LED esperado |
| ---: | ---: | --- | ---: | --- |
| 1 | 0–3 s | `lower_zero` | 35 | Cero del disco 1 |
| 2 | 3–6 s | `lower_bars(0)` | 15 | Barra 1 del disco 1 |
| 3 | 6–9 s | `lower_bars(1)` | 27 | Barra 2 del disco 1 |
| 4 | 9–12 s | `lower_bars(2)` | 28 | Barra 3 del disco 1 |
| 5 | 12–15 s | `lower_dots(0)` | 40 | Punto 1 del disco 1 |
| 6 | 15–18 s | `lower_dots(1)` | 41 | Punto 2 del disco 1 |
| 7 | 18–21 s | `lower_dots(2)` | 38 | Punto 3 del disco 1 |
| 8 | 21–24 s | `lower_dots(3)` | 39 | Punto 4 del disco 1 |
| 9 | 24–27 s | `upper_zero` | 10 | Cero del disco 2 |
| 10 | 27–30 s | `upper_bars(0)` | 34 | Barra 1 del disco 2 |
| 11 | 30–33 s | `upper_bars(1)` | 20 | Barra 2 del disco 2 |
| 12 | 33–36 s | `upper_bars(2)` | 19 | Barra 3 del disco 2 |
| 13 | 36–39 s | `upper_dots(0)` | 29 | Punto 1 del disco 2 |
| 14 | 39–42 s | `upper_dots(1)` | 30 | Punto 2 del disco 2 |
| 15 | 42–45 s | `upper_dots(2)` | 31 | Punto 3 del disco 2 |
| 16 | 45–48 s | `upper_dots(3)` | 9 | Punto 4 del disco 2 |
| 17 | 48–51 s | `top_400` | 11 | LED de 400 |

Los pines 9, 10 y 11 también están unidos al RGB integrado de la Tang Nano 1K. El RGB integrado se activa con nivel bajo, al contrario de los ULN2803: sus colores pueden verse encendidos cuando las salidas externas están apagadas. Para esta prueba, observa los LED externos de la tabla.

Compilar y simular: `make led-sequence-bitstream`. Cargar temporalmente en SRAM: `make led-sequence-sram`. Guardar en flash: `make led-sequence-flash`. La prueba sustituye al conversor mientras esté cargada; para restaurar el conversor en flash, usa `make program-flash`.

Si un LED externo queda encendido durante varios pasos, se encienden dos a la vez o se enciende otro que el esperado, anota el número de paso y cuál LED ves. Así podremos separar el problema de conexiones del procesamiento del teclado y la conversión decimal a maya.
