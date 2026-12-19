# T3 results

## Q1 Where the timer lands

Prediction: `9d82051`

| | Predicted | Measured |
|---|---|---|
| Ticks in the checksum | 6 of 8 | 6 of 8 |
| Ticks on a division | about 4.5 of 6 | 3 of 6 |
| Cycles of the division after the mret | 34 | 34 |
| cycles - instret | 106978 | 144610 - 37550 = 107060 |

Three interrupts, each before the `divu` at 0x80000244:

| mtime reached mtimecmp, and the record | Cycles of the division lost | Cycles after the mret |
|---|---|---|
| 2054 | 33 | 34 |
| 6132 | 25 | 34 |
| 10210 | 25 | 34 |

- All waits: divisions 103020 (3030 * 34), lost cycles 83, two WFIs 3949, and 8 cycles for the 8 traps. The sum is 107060.
- Only 3 ticks landed on a division because 6 ticks are a small sample.

## Q2 The tick divisor

Prediction: `88ba437`

| TICK_DIVISOR = 35 | Default | Predicted | Measured |
|---|---|---|---|
| irqtrap cycles | 35528 | a little more than 420000 | 424213 |
| Ticks in the checksum | 6 of 8 | 0 of 8 | 0 of 8 |
| Other lines of irqtrap | | do not change | do not change |
| Output of perf | | does not change | does not change |

- `make cosim-programs` still agrees, because the timer of the golden model uses the same divisor.

## Q3 Counters around my own code

Prediction: `9d82051`

| digitsum | Predicted | Measured | Frozen one instruction later |
|---|---|---|---|
| mcycle | | 592 | 593 |
| minstret | | 48 | 49 |
| Event 1 | 544 | 544 | 544 |
| Event 2 | 7 | 7 | 7 |
| Events 3 to 8 | | 0 | 0 |

- The identity holds: 592 - 48 = 544.
- The extra instruction is a `nop` before the `csrw`. It takes one cycle and retires, so only mcycle and minstret change.
