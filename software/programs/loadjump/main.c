// SPDX-License-Identifier: MIT
// A load, a nop and a jump through the loaded register, in a loop: the hazard
// of question 2 of task 4.

#include <stdint.h>
#include <stdio.h>

#define LOOPS 100

int main(void)
{
    uint32_t table[4] = {0};
    uint32_t left = LOOPS;

    __asm__ volatile(
        "    mv      t2, %1\n"
        "    la      a1, 2f\n"
        "    sw      a1, 12(t2)\n"
        "1:\n"
        "    lw      a1, 12(t2)\n"
        "    nop\n"
        "    jalr    zero, 0(a1)\n"
        "2:\n"
        "    addi    %0, %0, -1\n"
        "    bnez    %0, 1b\n"
        : "+r"(left)
        : "r"(table)
        : "a1", "t2", "memory");
    printf("loops left: %u\n", (unsigned) left);
    return 0;
}