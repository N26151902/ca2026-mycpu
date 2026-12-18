// SPDX-License-Identifier: MIT
// quiz-sine: the routines of Problem D of the quiz in RV32I. The contracts are in
// quiz-sine.h. A = 51421 is given; A - B + C = 2^15 and A - 3B + 5C = 0 give
// C = A - 3 * 2^14 = 2269 and B = A + C - 2^15 = 20922.

    .equ    A, 51421
    .equ    B, 20922

    .text

# One bit of a shift-and-add multiply: \t holds the bit to test now; afterwards it
# holds the bit that is tested two steps later, so that no pipeline has to wait for it.
    .macro BIT r, a, b, t, next
    beqz    \t, .Lskip\@
    add     \r, \r, \a
.Lskip\@:
    slli    \a, \a, 1
    andi    \t, \b, \next
    .endm

# The same for a bit after which \rest, the bits of the multiplier that remain, is tested.
    .macro BITX r, a, b, t, next, rest, done
    beqz    \t, .Lskip\@
    add     \r, \r, \a
.Lskip\@:
    beqz    \rest, \done
    slli    \a, \a, 1
    andi    \t, \b, \next
    .endm

# Eight bits of the multiplier \b; leaves for \done when the bits that remain are 0.
# \nb = \b >> 8 is the multiplier of the next eight bits.
    .macro OCTET r, a, b, nb, done
    BIT     \r, \a, \b, t0, 4
    BIT     \r, \a, \b, t1, 8
    srli    t2, \b, 4
    BIT     \r, \a, \b, t0, 16
    BITX    \r, \a, \b, t1, 32, t2, \done
    BIT     \r, \a, \b, t0, 64
    BIT     \r, \a, \b, t1, 128
    srli    \nb, \b, 8
    BIT     \r, \a, \b, t0, 256
    BITX    \r, \a, \b, t1, 512, \nb, \done
    .endm

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = the BF16 pattern of the binary32 pattern a0 (no NaN)
    lui     t1, 8               # 0x7FFF + bit 16 = 0x8000 - 1 + bit 16
    srli    t0, a0, 16
    addi    a0, a0, -1
    andi    t0, t0, 1
    add     a0, a0, t1
    add     a0, a0, t0
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0 to Q), a1 = 1 when the sine of the angle a0 is negative
    srli    a1, a0, 11
    andi    a0, a0, 2047        # p = angle mod 2Q
    li      t0, 1024
    andi    a1, a1, 1
    bgeu    t0, a0, 1f
    slli    t0, t0, 1
    sub     a0, t0, a0          # past the quarter turn: 2Q - p
1:  ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15, unsigned, the product below 2^32
    bgeu    a0, a1, 1f          # the smaller number is the multiplier: fewer steps
    mv      a2, a0
    mv      a0, a1
    mv      a1, a2
1:  andi    t0, a1, 1
    andi    t1, a1, 2
    srli    t2, a1, 4
    neg     t0, t0              # bit 0 without a branch: all ones or 0
    and     a4, a0, t0
    slli    a0, a0, 1
    andi    t0, a1, 4
    BIT     a4, a0, a1, t1, 8   # the other bits: as OCTET
    BIT     a4, a0, a1, t0, 16
    BITX    a4, a0, a1, t1, 32, t2, 9f
    BIT     a4, a0, a1, t0, 64
    BIT     a4, a0, a1, t1, 128
    srli    a3, a1, 8
    BIT     a4, a0, a1, t0, 256
    BITX    a4, a0, a1, t1, 512, a3, 9f
    OCTET   a4, a0, a3, a1, 9f
9:  srli    a0, a4, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

# \r += \a * \x for x from 0 to 1023; \x stays.
    .macro MUL10 r, a, x
    andi    t0, \x, 1
    andi    t1, \x, 2
    BIT     \r, \a, \x, t0, 4
    BIT     \r, \a, \x, t1, 8
    BIT     \r, \a, \x, t0, 16
    BIT     \r, \a, \x, t1, 32
    BIT     \r, \a, \x, t0, 64
    BIT     \r, \a, \x, t1, 128
    BIT     \r, \a, \x, t0, 256
    BIT     \r, \a, \x, t1, 512
    beqz    t0, .La\@
    add     \r, \r, \a
.La\@:
    slli    \a, \a, 1
    beqz    t1, .Lb\@
    add     \r, \r, \a
.Lb\@:
    .endm

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # a0 = P(x / Q) in Q15, x = a0 from 0 to Q
    li      t0, 1024
    mv      a2, a0
    li      a1, 0
    beq     a0, t0, 8f          # P(1) = A - B + C = 2^15; below, x has 10 bits
    MUL10   a1, a2, a0          # a1 = x * x
    srli    a1, a1, 5           # u2 = (u * u) >> 15, u = 32 x
    slli    t0, a1, 3           # C * u2, C = 2269 = 4 * 63 * 9 + 1
    li      a4, B
    add     t0, t0, a1          # 9 u2
    slli    t1, t0, 6
    sub     t1, t1, t0          # 63 * 9 u2
    slli    t1, t1, 2
    add     t1, t1, a1
    srli    t1, t1, 15
    sub     a4, a4, t1          # t = B - ((C * u2) >> 15)
    li      a2, 0
    andi    t0, a1, 1
    andi    t1, a1, 2
    OCTET   a2, a4, a1, a3, 7f  # a2 = u2 * t
    OCTET   a2, a4, a3, a1, 7f
7:  srli    a2, a2, 15
    li      a4, A
    sub     a4, a4, a2          # t = A - ((u2 * t) >> 15)
    li      a1, 0
    MUL10   a1, a4, a0          # a1 = x * t
    srli    a0, a1, 10          # (u * t) >> 15 = (x * t) >> 10
    ret
8:  lui     a0, 8
    ret
    .size quiz_sinq, .-quiz_sinq