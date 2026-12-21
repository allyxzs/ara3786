# Calendários antigos · Calculadora de deslocamento de datas · ARA 3786

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="logo">

**Soma dias em ciclos de calendários antigos a partir de um dia do ano inicial fixo: dia do ano final, anos cruzados, horas totais e semanas.** Crystal, local-first, trilingual (EN/PT/ES).

## O que faz

Soma dias em ciclos de calendários antigos a partir de um dia do ano inicial fixo: dia do ano final, anos cruzados, horas totais e semanas. A demo é offline e determinística: mesma entrada, mesma saída, sempre.

- Dia do ano 15 é 15 de janeiro em qualquer ano; a data da demo é fixa de propósito.
- Anos bissextos têm 366 dias: 29 de fevereiro desloca todo dia do ano seguinte em um.
- Semanas somadas ignoram a duração dos meses; mês não é quatro semanas.
- Calendários históricos diferem: isto é contagem gregoriana proléptica, dita claramente.

![Print da interface](assets/print.png)

## Como rodar

Você precisa do [Crystal](https://crystal-lang.org/install/) 1.10+ (sem shards, só stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Depois abra <http://127.0.0.1:37860> — EN by default, PT/ES in the selector (preference saved).

## Exemplo real (demo determinística)

Entradas (see `exemplo/entrada.json`):

- **Dia do ano inicial (demo fixa: 15 = 15 jan)** = `15.0`
- **Dias a somar** = `365.0`
- **Duração do ano (365 ou 366)** = `360.0`
- **Horas por dia** = `24.0`

Saídas:

- **Dia do ano final**: `20.0`
- **Viradas de ano cruzadas**: `1.0`
- **Horas totais somadas**: `8760.0`
- **Semanas somadas**: `52.14`

```console
$ ./bin/ara3786 demo
Ancient Calendars Date Offset Calculator
{"agent": "ara3786", "name": "Ancient Calendars Date Offset Calculator", "inputs": [15.0, 365.0, 360.0, 24.0], "result": [20.0, 1.0, 8760.0, 52.14]}
$ ./bin/ara3786 calculate 15.0 365.0 360.0 24.0 3
```

![Figura principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3786","port":37860}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitetura

Programa Crystal único: núcleo de cálculo puro, CLI e `HTTP::Server` da stdlib só em `127.0.0.1`. A página trilíngue (EN padrão, PT, ES, preferência salva em `localStorage`) vai embutida no binário; a mesma fórmula roda no navegador, na CLI e no `POST /api/calculate`, e os specs prendem os três aos mesmos números.

## Privacidade

Local e privado: sem conta, sem nuvem, sem telemetria, sem requisições externas. Seus números nunca saem desta máquina.

## Limites honestos

Auxílio de planejamento, não relógio ao vivo: este agente não tem sincronização de calendário, banco de fusos nem dados ao vivo - cada período, ciclo, fuso e hora é um número que você digita, e a demo usa datas fixas (dia do ano inicial 15, hora 9) para resultados determinísticos offline. A conta de datas é contagem gregoriana proléptica no modelo declarado; feriados reais, horário de verão, calendários históricos e astronomia pedem fontes oficiais.

## Testes

`make check` roda `crystal tool format --check`, `crystal spec` (matemática do núcleo, variante, validação, página trilíngue, READMEs linkados, gráfico determinístico), a demo, diff do gráfico e build limpo.

## Licença

MIT © 2026 allyxzs. Part of the ARA family (37xx · Time, Calendars & Cycles).
