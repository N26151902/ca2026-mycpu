# T1 Q1 prediction for a second divider

UART_DIVIDER = 54

## Prediction

* cycles: about 126574
* instret: about 126574

## Derivation

1. The first run (UART_DIVIDER = 27) took 77974 cycles.
2. One byte now takes 540 cycles, 270 more than before.
3. About 180 bytes wait for the UART, so 180 * 270 = 48600 more
4. The core waits by keep reading STATUS, so cycles and instret is 126574