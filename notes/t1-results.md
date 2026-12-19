# T1 results

## Q1 UART as console

Prediction: `32ea105` (first divider), `d31f8d8` (second divider)

| | Predicted | Measured |
|---|---|---|
| UART_DIVIDER = 27, cycles | 60210 | 77974 |
| UART_DIVIDER = 27, instret | equal to cycles | 77974 |
| UART_DIVIDER = 54, cycles | 126574 | 133246 |
| UART_DIVIDER = 54, instret | equal to cycles | 133246 |

- The SimCtrl build takes 33624 cycles, so the first run has 44350 more. That is 232 bytes * 12 more instructions (2784) and 5938 failed polls of STATUS * 7 instructions (41566).
- The second run has 99622 more: 2784 and 13834 failed polls * 7 (96838).
- The first prediction is too low because the core does not make the bytes at a steady speed. It computes the 64-bit numbers of the last line for up to 16729 cycles between two bytes, and the UART is idle for part of that time.
- The second prediction is 5% too low because more than 180 bytes wait when the UART is slower.

## Q2 A smaller RAM

Prediction: `32ea105`

| | Predicted | Measured |
|---|---|---|
| Result | faults | halted: bad-address |
| PC | 0x80000194 | 0x80000194 |
| Exit code | 69 | 69 |

- The run stops after 820 cycles and 819 instructions. The last record is `sw s1,20(sp)` with the address 0x803FFFF4.
- The smallest change: `LENGTH = 4M` becomes `LENGTH = 512K` in `link.ld`. The program then ends with exit code 0 after 31237 cycles.

## Q3 Counting loops

Prediction: `32ea105`

| | Predicted | Measured |
|---|---|---|
| LOOPS = 900, perf: cycles | 441000 | 440183 |
| LOOPS = 300, perf: cycles | 147000 | 146783 |

- Cycles per loop: (440183 - 146783) / 600 = 489.
- Cycles outside the loop: 440183 - 900 * 489 = 83.
- `perf: cycles` is one more than `perf: instret`. The reads of CYCLE and INSTRET are 40 instructions apart at the start and 39 at the end.
