# Calendarios antiguos · Calculadora de desplazamiento de fechas · ARA 3786

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="logo">

**Suma días en ciclos de calendarios antiguos desde un día del año inicial fijo: día del año final, años cruzados, horas totales y semanas.** Crystal, local-first, trilingual (EN/PT/ES).

## Qué hace

Suma días en ciclos de calendarios antiguos desde un día del año inicial fijo: día del año final, años cruzados, horas totales y semanas. La demo es offline y determinista: misma entrada, misma salida, siempre.

- El día del año 15 es el 15 de enero en cualquier año; la fecha de la demo es fija a propósito.
- Los años bisiestos tienen 366 días: el 29 de febrero desplaza cada día del año posterior en uno.
- Las semanas sumadas ignoran la duración de los meses; un mes no son cuatro semanas.
- Los calendarios históricos difieren: esto es conteo gregoriano proléptico, dicho claramente.

![Captura de la interfaz](assets/print.png)

## Cómo ejecutarlo

Necesitas [Crystal](https://crystal-lang.org/install/) 1.10+ (sin shards, solo stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Luego abre <http://127.0.0.1:37860> — EN by default, PT/ES in the selector (preference saved).

## Ejemplo real (demo determinista)

Entradas (see `exemplo/entrada.json`):

- **Día del año inicial (demo fija: 15 = 15 ene)** = `15.0`
- **Días a sumar** = `365.0`
- **Duración del año (365 o 366)** = `360.0`
- **Horas por día** = `24.0`

Salidas:

- **Día del año final**: `20.0`
- **Cambios de año cruzados**: `1.0`
- **Horas totales sumadas**: `8760.0`
- **Semanas sumadas**: `52.14`

```console
$ ./bin/ara3786 demo
Ancient Calendars Date Offset Calculator
{"agent": "ara3786", "name": "Ancient Calendars Date Offset Calculator", "inputs": [15.0, 365.0, 360.0, 24.0], "result": [20.0, 1.0, 8760.0, 52.14]}
$ ./bin/ara3786 calculate 15.0 365.0 360.0 24.0 3
```

![Cifra principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3786","port":37860}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitectura

Programa Crystal único: núcleo de cálculo puro, CLI y `HTTP::Server` de la stdlib solo en `127.0.0.1`. La página trilingüe (EN por defecto, PT, ES, preferencia guardada en `localStorage`) va incrustada en el binario; la misma fórmula corre en el navegador, la CLI y `POST /api/calculate`, y las specs fijan los tres a los mismos números.

## Privacidad

Local y privado: sin cuenta, sin nube, sin telemetría, sin peticiones externas. Tus números nunca salen de esta máquina.

## Límites honestos

Ayuda de planificación, no reloj en vivo: este agente no tiene sincronización de calendario, base de zonas horarias ni datos en vivo: cada período, ciclo, zona y hora es un número que escribes, y la demo usa fechas fijas (día del año inicial 15, hora 9) para resultados deterministas sin conexión. El cálculo de fechas es conteo gregoriano proléptico en el modelo declarado; feriados reales, horario de verano, calendarios históricos y astronomía piden fuentes oficiales.

## Pruebas

`make check` corre `crystal tool format --check`, `crystal spec` (matemática del núcleo, variante, validación, página trilingüe, READMEs enlazados, gráfico determinista), la demo, diff del gráfico y build limpio.

## Licencia

MIT © 2026 allyxzs. Part of the ARA family (37xx · Time, Calendars & Cycles).
