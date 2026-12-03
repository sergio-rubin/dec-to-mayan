# Conexión física

## Conteo correcto de señales

El prototipo usa **25 señales externas de la FPGA**:

- 8 hilos del teclado matricial: 4 salidas de barrido y 4 entradas de lectura;
- 8 salidas para el disco inferior;
- 8 salidas para el disco superior;
- 1 salida para el LED de la posición 400.

El archivo de constraints contiene 26 asignaciones porque también incluye
`clk_27m` en el pin 47. Ese reloj ya está soldado en la Tang Nano 1K y **no se
cablea externamente**. Los positivos, negativos y tierras de potencia de las
tiras tampoco se cuentan entre estas 25 señales lógicas.

## Tabla única de las 25 conexiones externas

| N.º | Señal VHDL | Dirección en FPGA | Conectar físicamente a | Pin FPGA |
|---:|---|:---:|---|---:|
| 1 | `keypad_rows_n(0)` | Salida | Teclado hilo 1, D11/1f: fila `1 2 3 A` | 24 |
| 2 | `keypad_rows_n(1)` | Salida | Teclado hilo 2, D10/2f: fila `4 5 6 B` | 23 |
| 3 | `keypad_rows_n(2)` | Salida | Teclado hilo 3, D09/3f: fila `7 8 9 C` | 22 |
| 4 | `keypad_rows_n(3)` | Salida | Teclado hilo 4, D08/4f: fila `* 0 # D` | 18 |
| 5 | `keypad_cols_n(0)` | Entrada | Teclado hilo 5, D07/5c: columna `1 4 7 *` | 17 |
| 6 | `keypad_cols_n(1)` | Entrada | Teclado hilo 6, D06/6c: columna `2 5 8 0` | 16 |
| 7 | `keypad_cols_n(2)` | Entrada | Teclado hilo 7, D05/7c: columna `3 6 9 #` | 13 |
| 8 | `keypad_cols_n(3)` | Entrada | Teclado hilo 8, D04/8c: columna `A B C D` | 44 |
| 9 | `lower_bars(0)` | Salida | Driver de la barra 1 del disco inferior | 15 |
| 10 | `lower_bars(1)` | Salida | Driver de la barra 2 del disco inferior | 27 |
| 11 | `lower_bars(2)` | Salida | Driver de la barra 3 del disco inferior | 28 |
| 12 | `lower_dots(0)` | Salida | Driver del punto 1 del disco inferior | 40 |
| 13 | `lower_dots(1)` | Salida | Driver del punto 2 del disco inferior | 41 |
| 14 | `lower_dots(2)` | Salida | Driver del punto 3 del disco inferior | 38 |
| 15 | `lower_dots(3)` | Salida | Driver del punto 4 del disco inferior | 39 |
| 16 | `lower_zero` | Salida | Driver del cero maya del disco inferior | 35 |
| 17 | `upper_bars(0)` | Salida | Driver de la barra 1 del disco superior | 34 |
| 18 | `upper_bars(1)` | Salida | Driver de la barra 2 del disco superior | 20 |
| 19 | `upper_bars(2)` | Salida | Driver de la barra 3 del disco superior | 19 |
| 20 | `upper_dots(0)` | Salida | Driver del punto 1 del disco superior | 29 |
| 21 | `upper_dots(1)` | Salida | Driver del punto 2 del disco superior | 30 |
| 22 | `upper_dots(2)` | Salida | Driver del punto 3 del disco superior | 31 |
| 23 | `upper_dots(3)` | Salida | Driver del punto 4 del disco superior | 9 |
| 24 | `upper_zero` | Salida | Driver del cero maya del disco superior | 10 |
| 25 | `top_400` | Salida | Driver del único LED superior (posición 400) | 11 |

En cada una de las salidas 9--25, “driver” corresponde al canal del ULN2803
del montaje actual. **No conectes la tira LED directamente al pin de la FPGA.**

## Teclado matricial 4×4

El conector del teclado de la referencia tiene primero cuatro filas y después
cuatro columnas. No se conecta a 5 V: es una matriz pasiva de contactos.

| Cable del teclado | Marca de la imagen | Función | Pin FPGA |
|---:|---|---|---:|
| 1 | D11 / 1f | Fila `1 2 3 A` | 24 |
| 2 | D10 / 2f | Fila `4 5 6 B` | 23 |
| 3 | D09 / 3f | Fila `7 8 9 C` | 22 |
| 4 | D08 / 4f | Fila `* 0 # D` | 18 |
| 5 | D07 / 5c | Columna `1 4 7 *` | 17 |
| 6 | D06 / 6c | Columna `2 5 8 0` | 16 |
| 7 | D05 / 7c | Columna `3 6 9 #` | 13 (`KEY_A`) |
| 8 | D04 / 8c | Columna `A B C D` | 44 (`KEY_B`) |

Los botones integrados `KEY_A` y `KEY_B` comparten los pines 13 y 44 con las
dos últimas columnas. Son entradas con pull-up y no existe riesgo de corto,
pero no deben presionarse durante el uso normal porque generarían una lectura
falsa del teclado.

## Salidas hacia los símbolos mayas

Cada señal es activa en alto: `1` enciende la sección de tira correspondiente.
Los índices aumentan de izquierda a derecha en los puntos y de abajo hacia
arriba en las barras, siempre que se conserve el mismo orden físicamente.

| Salida | Símbolo | Pin FPGA |
|---|---|---:|
| `lower_bars(0..2)` | Barras 1–3 del disco inferior | 15, 27, 28 |
| `lower_dots(0..3)` | Puntos 1–4 del disco inferior | 40, 41, 38, 39 |
| `lower_zero` | Cero maya del disco inferior | 35 |
| `upper_bars(0..2)` | Barras 1–3 del disco superior | 34, 20, 19 |
| `upper_dots(0..3)` | Puntos 1–4 del disco superior | 29, 30, 31, 9 |
| `upper_zero` | Cero maya del disco superior | 10 |
| `top_400` | LED único de la posición 400 | 11 |

Los pines 9, 10 y 11 también están conectados al RGB integrado de la tarjeta.
Ese RGB puede iluminarse con polaridad inversa a la tira externa; esto no cambia
las señales del prototipo.

## Etapa de potencia obligatoria

En el montaje actual se usan chips ULN2803. Cada salida de la FPGA va a una
entrada del ULN2803; el cátodo del LED va a la salida correspondiente del chip.
El ánodo va a la alimentación positiva a través de su resistencia limitadora.
El pin GND del ULN2803 y el GND de la FPGA deben compartir referencia.
Una salida FPGA en `1` enciende ese canal y una salida en `0` lo apaga.

El circuito con MOSFET individual de abajo es una alternativa, no el cableado
actual:

```text
Pin FPGA ── 220 Ω ── Gate MOSFET N lógico
                       │
                      10 kΩ
                       │
GND FPGA ──────────────┴──── Source MOSFET
                              Drain ─── negativo de la tira

Fuente externa +5 V/+12 V ─────────── positivo de la tira
Fuente externa GND ────────────────── GND FPGA
```

Se requiere un canal por salida (17 canales). Se puede usar un MOSFET lógico
por canal o módulos de control equivalentes compatibles con entradas de 3.3 V.
La fuente externa debe coincidir con el voltaje nominal de las tiras y soportar
la suma de sus corrientes. Nunca se deben aplicar 5 V o 12 V a un GPIO.
