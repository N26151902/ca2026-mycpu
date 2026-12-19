// SPDX-License-Identifier: MIT
// One loop that stores to PUTC and one that stores to the RAM: question 3 of
// task 5.

#include <mmio.h>
#include <stdint.h>
#include <stdio.h>

#define LOOPS 50

// Stores `value` LOOPS times to one address.
static void store_loop(volatile uint32_t *to, uint32_t value)
{
    uint32_t left = LOOPS;

    __asm__ volatile(
        "1:\n"
        "    sw      %2, 0(%1)\n"
        "    addi    %0, %0, -1\n"
        "    bnez    %0, 1b\n"
        : "+r"(left)
        : "r"(to), "r"(value)
        : "memory");
}

int main(void)
{
    uint32_t word = 0;

    store_loop((volatile uint32_t *) (SIMCTRL_BASE + SIMCTRL_PUTC), '.');
    store_loop(&word, '.');
    printf("\nword: %u\n", (unsigned) word);
    return 0;
}
