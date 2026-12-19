# T2 results

## Q1 Counting divisions

QR_TEXT = "MYCPU N26151902 970"

| | DIV_LATENCY = 34 | DIV_LATENCY = 66 |
|---|---|---|
| cycles | 2321318 | 2570054 |
| instret | 2057036 | 2057036 |
| cycles - instret | 264282 | 513018 |

- A special case costs 1 cycle on both models (measured with `muldiv`).
- Divisions that are not special: (513018 - 264282) / (66 - 34) = 7773.
- Special cases: 264282 - 7773 * 34 = 0.
- The retire log shows the same: 7773 divisions, each with 34 idle cycles, and no special case.
- instret does not change, because the latency of the divider only changes the waiting time. The printed cycle counts have the same number of digits, so the printing takes the same instructions too.

## Q2 libgcc and the divider

LOOPS = 1600, 34-cycle model

| | rv32i | rv32im |
|---|---|---|
| perf: cycles | 782483 | 777683 |
| cycles of the whole run | 815119 | 806719 |

- The measured region has no division. All 42 divisions of the rv32im run are in the printing after it, so hardware M changes `perf: cycles` very little.
- In cycle 805046 the rv32im run computes 48 / 10 with a `divu` in 35 cycles. In the rv32i run `__udivsi3` takes 38 instructions for 48 / 10.
- libgcc is faster for 11 / 10: 22 instructions against 35 cycles.
- The number of quotient bits decides it. libgcc loops once or twice per quotient bit, and the divider always does 32 iterations.

## Q3 One division

`rem` at 0x80000738, 17 % 3, 34-cycle model

| Cycle | quotient | remainder | What happens |
|---|---|---|---|
| 1313892 | old value | old value | the request is accepted |
| 1313894 | 0x11 | 0 | after the setup cycle |
| 1313895 | 0x22 | 0 | after the first iteration |
| 1313896 | 0x44 | 0 | after the second iteration |
| 1313926 | 5 | 2 | the response, and the register write |

- The PC stays at 0x80000738 and the write enable is 0 until cycle 1313926.
- By hand: the first two bits shifted out of 17 are 0, so the remainder stays 0, which is less than 3, and the quotient gets a 0 each time.
