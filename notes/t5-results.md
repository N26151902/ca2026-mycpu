# T5 results

Prediction: `8e4aaf8`

## Q1 The price of the bus

qrcode-table-Q, 825502 instructions

| | T4 Stall | Predicted | T5 Stall | T4 Forward | T5 Forward |
|---|---|---|---|---|---|
| hpm_cycles | 1690968 | at most 1971646 | 1966206 | 1232990 | 1513668 |
| CPI | 2.048 | at most 2.39 | 2.382 | 1.494 | 1.834 |
| hpm4 | 514196 | | 508756 | 56218 | 56218 |
| hpm5 | 217412 | | 217412 | 217412 | 217412 |
| hpm6 | 0 | at most 108706 | 108706 | 0 | 108706 |
| hpm7 | 0 | 171972 | 171972 | 0 | 171972 |

- Each load or store waits 1 cycle more, and each redirect waits 1 cycle more for its first instruction.
- Stall takes 5440 cycles less than predicted, which is the change of hpm4. Some waits for an older result overlap with a wait in MEM.
- On Forward the difference is 280678 = 171972 + 108706, so nothing overlaps.

## Q2 Wait states

duremark, Forward

| | RAM_WAIT = 0 | Predicted | RAM_WAIT = 2 |
|---|---|---|---|
| cycles | 1736373 | 3189498 | 3358857 |
| CPI | 1.885 | 3.46 | 3.646 |
| hpm4 | 59183 | | 59183 |
| hpm5 | 284066 | | 284066 |
| hpm6 | 142033 | | 1104479 |
| hpm7 | 330135 | 990405 | 990405 |

- hpm7 is exact: 330135 data accesses * 3.
- The CPI is 5% higher than predicted, because some data waits do not overlap with the fetch.

## Q3 A device access

| storeloop, cycles per loop | PUTC | RAM |
|---|---|---|
| Predicted | 8 | 7 |
| Measured | 8 | 7 |

- The store to PUTC waits 2 cycles and the store to the RAM waits 1 cycle.
