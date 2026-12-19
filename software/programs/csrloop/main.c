// SPDX-License-Identifier: MIT
// A loop that reads mhpmcounter3 in every turn: question 3 of task 4.

#include <stdint.h>
#include <stdio.h>

// Every program is built for every ARCH (also without Zicsr, where this one is
// never run): its CSR instructions are assembled with Zicsr enabled locally.
#define ZICSR_ON ".option push\n.option arch, +zicsr\n"
#define ZICSR_OFF "\n.option pop\n"

#define LOOPS 100

int main(void)
{
    uint32_t left = LOOPS, sum = 0;

    __asm__ volatile(ZICSR_ON
                     "1:\n"
                     "    csrr    a1, mhpmcounter3\n"
                     "    add     %1, %1, a1\n"
                     "    addi    %0, %0, -1\n"
                     "    bnez    %0, 1b" ZICSR_OFF
                     : "+r"(left), "+r"(sum)
                     :
                     : "a1");
    printf("loops left: %u\n", (unsigned) left);
    return 0;
}