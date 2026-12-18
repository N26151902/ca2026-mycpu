// SPDX-License-Identifier: MIT
// quiz-arith: the routines of Problem C of the quiz in RV32I. The contracts are in
// quiz-arith.h.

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

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    mv      a2, a0
    andi    t0, a1, 1
    andi    t1, a1, 2
    li      a0, 0
    OCTET   a0, a2, a1, a3, 9f
    OCTET   a0, a2, a3, a1, 9f
    OCTET   a0, a2, a1, a3, 9f
    OCTET   a0, a2, a3, a1, 9f
9:  ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    xor     a4, a0, a1          # its sign is the sign of the product
    mv      a2, a0
    bgez    a0, 1f
    neg     a2, a0              # a2 = |a|
1:  bgez    a1, 2f
    neg     a1, a1              # a1 = |b|
2:  lui     a0, 4               # 0x4000: one half, for the rounding
    andi    t0, a1, 1
    andi    t1, a1, 2
    OCTET   a0, a2, a1, a3, 9f
    OCTET   a0, a2, a3, a1, 9f
9:  srli    a0, a0, 15
    bgez    a4, 3f
    neg     a0, a0
3:  ret
    .size quiz_qmul15, .-quiz_qmul15

# Quotient bit \j: if (n >> j) >= d, take d << j away from n. The quotient is collected
# in three parts of 11 bits, because addi adds no more than 2047.
    .macro DIVBIT j, qbit
    srli    t0, a0, \j
    bltu    t0, a1, .Ldiv\@
    slli    t1, a1, \j
    addi    a2, a2, 1 << \qbit
    sub     a0, a0, t1
.Ldiv\@:
    .endm

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    srli    t0, a0, 16          # find the size of the quotient, to within 4 bits
    srli    t1, a0, 8
    li      a2, 0
    bltu    t0, a1, 2f
    srli    t0, a0, 24
    srli    t1, a0, 20
    bltu    t0, a1, 1f
    srli    t0, a0, 28
    bltu    t0, a1, .Lq27
    j       .Lq31
1:  bltu    t1, a1, .Lq19
    j       .Lq23
2:  srli    t0, a0, 12
    bltu    t1, a1, 3f
    bltu    t0, a1, .Lq11
    j       .Lq15
3:  srli    t0, a0, 4
    bltu    t0, a1, .Lq3
    j       .Lq7
.Lq31:
    DIVBIT  31, 9
    DIVBIT  30, 8
    DIVBIT  29, 7
    DIVBIT  28, 6
.Lq27:
    DIVBIT  27, 5
    DIVBIT  26, 4
    DIVBIT  25, 3
    DIVBIT  24, 2
.Lq23:
    DIVBIT  23, 1
    DIVBIT  22, 0
    slli    a2, a2, 11
    DIVBIT  21, 10
    DIVBIT  20, 9
.Lq19:
    DIVBIT  19, 8
    DIVBIT  18, 7
    DIVBIT  17, 6
    DIVBIT  16, 5
.Lq15:
    DIVBIT  15, 4
    DIVBIT  14, 3
    DIVBIT  13, 2
    DIVBIT  12, 1
.Lq11:
    DIVBIT  11, 0
    slli    a2, a2, 11
    DIVBIT  10, 10
    DIVBIT  9, 9
    DIVBIT  8, 8
.Lq7:
    DIVBIT  7, 7
    DIVBIT  6, 6
    DIVBIT  5, 5
    DIVBIT  4, 4
.Lq3:
    DIVBIT  3, 3
    DIVBIT  2, 2
    DIVBIT  1, 1
    DIVBIT  0, 0
    mv      a1, a0
    mv      a0, a2
    ret
    .size quiz_udivmod, .-quiz_udivmod

# One bit of the root, of weight w = 4^j: t = root + w; root /= 2; if the rest is at
# least t, take t away and add w to the root. SQHIGH is for w of 4096 and more.
    .macro SQHIGH w
    lui     t1, \w >> 12
    add     t0, a0, t1
    srli    a0, a0, 1
    bltu    a1, t0, .Lsq\@
    sub     a1, a1, t0
    add     a0, a0, t1
.Lsq\@:
    .endm
    .macro SQLOW w
    addi    t0, a0, \w
    srli    a0, a0, 1
    bltu    a1, t0, .Lsq\@
    sub     a1, a1, t0
    addi    a0, a0, \w
.Lsq\@:
    .endm

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    mv      a1, a0
    lui     t0, 0x10            # find the size of x, to within 4 bits
    lui     t1, 0x1
    li      a0, 0
    bltu    a1, t0, 2f
    lui     t0, 0x1000
    lui     t1, 0x100
    bltu    a1, t0, 1f
    lui     t0, 0x10000
    bltu    a1, t0, .Ls13
    j       .Ls15
1:  bltu    a1, t1, .Ls9
    j       .Ls11
2:  li      t0, 256
    bgeu    a1, t1, .Ls7
    li      t1, 16
    bgeu    a1, t0, .Ls5
    bgeu    a1, t1, .Ls3
    j       .Ls1
.Ls15:
    SQHIGH  1 << 30
    SQHIGH  1 << 28
.Ls13:
    SQHIGH  1 << 26
    SQHIGH  1 << 24
.Ls11:
    SQHIGH  1 << 22
    SQHIGH  1 << 20
.Ls9:
    SQHIGH  1 << 18
    SQHIGH  1 << 16
.Ls7:
    SQHIGH  1 << 14
    SQHIGH  1 << 12
.Ls5:
    SQLOW   1 << 10
    SQLOW   1 << 8
.Ls3:
    SQLOW   1 << 6
    SQLOW   1 << 4
.Ls1:
    SQLOW   1 << 2
    SQLOW   1 << 0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    blt     a0, a1, 1f
    mv      a0, a1
1:  ret
    .size quiz_smin, .-quiz_smin

# The leading zeros of every byte.
    .section .rodata
.Lclz8:
    .byte   8, 7
    .fill   2, 1, 6
    .fill   4, 1, 5
    .fill   8, 1, 4
    .fill   16, 1, 3
    .fill   32, 1, 2
    .fill   64, 1, 1
    .fill   128, 1, 0
    .text

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    srli    t0, a0, 16
    lui     t2, %hi(.Lclz8)
    srli    t1, a0, 8
    bnez    t0, 2f
    bnez    t1, 1f
    add     t2, t2, a0          # 1 to 8 bits: the byte is a0
    lbu     a0, %lo(.Lclz8)(t2)
    addi    a0, a0, 24
    ret
1:  add     t2, t2, t1          # 9 to 16 bits
    lbu     a0, %lo(.Lclz8)(t2)
    addi    a0, a0, 16
    ret
2:  srli    t1, a0, 24
    bnez    t1, 3f
    add     t2, t2, t0          # 17 to 24 bits
    lbu     a0, %lo(.Lclz8)(t2)
    addi    a0, a0, 8
    ret
3:  add     t2, t2, t1          # 25 to 32 bits
    lbu     a0, %lo(.Lclz8)(t2)
    ret
    .size quiz_clz5, .-quiz_clz5