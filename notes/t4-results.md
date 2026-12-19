# T4 results

Prediction: `fc864c5`

## Q1 Wait states

I_WAIT = 4, D_WAIT = 4, EarlyBranch, Dhrystone

| | No wait states | Predicted | Measured |
|---|---|---|---|
| cycles | 321538 | 881586 or more | 805561 |
| CPI | 1.323 | 3.63 or more | 3.315 |
| hpm4 | 35000 | | 35000 |
| hpm5 | 43509 | | 23009 |
| hpm6 | 0 | 174036 or more | 118537 |
| hpm7 | 0 | 386012 | 386012 |

- hpm7 is exact: 96503 data accesses * 4.
- hpm6 is lower than predicted. The fetch goes on while MEM waits for data, so the two waits overlap, and those cycles count only in hpm7. Some flush bubbles are hidden in the same way.
- The depth needed is I_WAIT + 2 = 6, so 4 is not enough.

## Q2 One hazard, three variants

| loadjump, per loop | Stall | Forward | EarlyBranch |
|---|---|---|---|
| Stall cycles, predicted | 1 | 0 | 1 |
| Stall cycles, measured | 1 | 0 | 1 |
| Flush cycles, predicted | 2 | 2 | 1 |
| Flush cycles, measured | 2 | 2 | 1 |

## Q3 Serialization

| csrloop | Stall | Forward | EarlyBranch |
|---|---|---|---|
| CPI, predicted | 2.5 | 2 | 2.25 |
| CPI, measured | 2.5 | 2 | 2.25 |
| Cycles of 100 loops | 1000 | 800 | 900 |

- Every count is the same as the prediction.
