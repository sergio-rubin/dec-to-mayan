# Conversor decimal a numeración maya — Tang Nano 1K

Implementación VHDL para capturar un número decimal de tres cifras mediante un
teclado matricial 4×4 y representarlo con dos discos mayas iluminados. El valor
máximo es `400`; en ese caso se apagan ambos discos y se enciende el LED superior
que representa la posición `20²`.

## Funcionamiento

1. Se introducen exactamente tres dígitos: centenas, decenas y unidades.
2. Sólo se aceptan valores `000`–`400`.
3. Las teclas `A`, `B`, `C`, `D` y `#` se ignoran.
4. `*` borra las tres cifras y vuelve a la posición de centenas.
5. Después del tercer dígito, el valor queda retenido hasta presionar `*`.
6. Las salidas permanecen apagadas hasta completar las tres cifras.

Debe presionarse una sola tecla a la vez; el escáner descarta combinaciones
simultáneas para evitar capturas ambiguas.

Ejemplos:

| Entrada | Disco superior | Disco inferior | LED 400 |
|---:|---:|---:|---:|
| `007` | 0 | 7 | apagado |
| `365` | 18 | 5 | apagado |
| `399` | 19 | 19 | apagado |
| `400` | apagado | apagado | encendido |

Cada dígito maya dispone de tres barras, cuatro puntos y un símbolo de cero.
Las salidas son acumulativas: el valor 3 enciende los puntos 1–3 y el valor 15
enciende las barras 1–3.

## Estructura

| Archivo | Responsabilidad |
|---|---|
| `src/keypad_4x4.vhd` | Escaneo, sincronización y antirrebote del teclado |
| `src/decimal_entry.vhd` | Memoria de centenas/decenas/unidades y límite 400 |
| `src/decimal_to_mayan.vhd` | Conversión decimal a dos dígitos base 20 |
| `src/mayan_decoder.vhd` | Decodificación a barras, puntos y cero maya |
| `src/dec_to_mayan_top.vhd` | Integración y reset de encendido |
| `constraints/tang_nano_1k.cst` | Pines físicos de la Tang Nano 1K |
| `sim/` | Pruebas unitarias y de integración |
| `docs/diagramas_logicos/` | Diagramas lógicos legibles por módulo (SVG, PNG y PDF) |

La conversión evita un divisor grande:

```text
N = 100H + 10T + U
superior = floor(N/20) = 5H + floor(T/2)
inferior = N mod 20 = U + 10·(T mod 2)
```

## Tarjeta objetivo

- Sipeed Tang Nano 1K.
- FPGA `GW1NZ-LV1QN48C6/I5`.
- Reloj integrado de 27 MHz en el pin 47.
- GPIO a 3.3 V (`LVCMOS33`).

Abre `dec_to_mayan.gprj` con Gowin EDA y ejecuta **Synthesize**, **Place & Route**
y **Program Device**. El proyecto selecciona `dec_to_mayan_top` como entidad
superior. También puedes generar `build/dec_to_mayan.fs` con `make bitstream`
usando las herramientas YoWASP del proyecto hermano `contador_fpga`.

Para programar con openFPGALoader:

```bash
make program-sram
```

Para escribir la memoria no volátil:

```bash
make program-flash
```

Si el programador USB aparece pero no se detecta el chip JTAG, ejecuta
`make detect`. La programación usa 1 MHz y requiere que aparezca un dispositivo
Gowin; la presencia del adaptador USB por sí sola no confirma esa conexión.

## Diagnóstico del teclado con el RGB integrado

`make diagnostic-sram` carga la prueba en SRAM; `make diagnostic-flash` la deja
en flash para poder reconectar la placa al circuito completo. Las salidas de
los discos no usadas por la prueba permanecen en `0` para apagar las entradas
de los ULN2803 descritos en `docs/conexion_hardware.md`.

Los pines 9, 10 y 11 también controlan tres canales externos mediante ULN2803.
El RGB integrado es activo en bajo: al arrancar sus tres colores están
encendidos y esos tres canales externos apagados. Cada color que se **apaga**
indica un nivel alto que enciende el canal externo correspondiente.

| Cifras aceptadas | Azul | Verde |
|---:|:---:|:---:|
| 0 | encendido | encendido |
| 1 | apagado | encendido |
| 2 | encendido | apagado |
| 3 | apagado | apagado |

El rojo cambia de estado con cada tecla que el escáner detecta. Desde el
encendido, `9` debe apagar solo el rojo: la tecla se detecta, pero se rechaza
como centena. `*` devuelve azul y verde a encendidos. Luego `0`, `0`, `9`
avanza por las tres filas restantes de la tabla. Los tres canales externos
compartidos pueden encenderse durante estas pruebas; el resto permanece apagado.

## Diagnóstico de los 17 LED externos

`make led-sequence-bitstream` verifica la secuencia y genera el firmware.
`make led-sequence-sram` lo carga temporalmente; `make led-sequence-flash` lo
guarda en flash. Se activa una sola salida cada 3 segundos y se repite al
terminar. Consulta [docs/secuencia_leds.md](docs/secuencia_leds.md) para el
orden, los pines y lo que debe encenderse en cada paso.

## Simulación

Con GHDL instalado, o con la copia local del proyecto hermano `contador_fpga`:

```bash
make test
make synth
```

Si GHDL está en otra ubicación, usa `make test GHDL=/ruta/a/ghdl`.

Las pruebas verifican:

- los 20 símbolos mayas;
- todos los valores de `000` a `400`;
- captura, bloqueo de valores inválidos y reset con `*`;
- escaneo/antirrebote del teclado;
- integración completa para `365` y `400`.

## Cableado

Consulta [docs/conexion_hardware.md](docs/conexion_hardware.md) para el orden de
las **25 señales externas**, la tabla pin por pin y la etapa ULN2803. Son 8 hilos
del teclado y 17 salidas de iluminación. La asignación número 26 del archivo
`.cst` es el reloj integrado de 27 MHz, por lo que no requiere cable externo.

Los diagramas de compuertas están en
[docs/diagramas_logicos/](docs/diagramas_logicos/README.md). Se separaron por
módulo para conservar etiquetas y conexiones legibles.

> **Importante:** las tiras de dos cables requieren fuente externa y un driver
> por canal. El GPIO sólo entrega la señal lógica de 3.3 V; no debe alimentar la
> tira ni recibir 5 V/12 V.

## Referencias de la tarjeta

- [Documentación oficial de Tang Nano 1K](https://en.wiki.sipeed.com/hardware/en/tang/Tang-Nano-1K/Nano-1k.html)
- [Ejemplos y constraints oficiales de Sipeed](https://github.com/sipeed/TangNano-1K-examples)
