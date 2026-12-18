// SPDX-License-Identifier: MIT
// quiz-nn: the routines of Problem E of the quiz in RV32I. The contracts are in
// quiz-nn.h.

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

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli    t0, a0, 3
    add     t0, t0, a0          # 9 p
    slli    t1, t0, 7
    slli    a0, t0, 2
    add     a1, a1, t1          # o + 128 * 9 p
    add     a0, a0, t0          # 5 * 9 p
    add     a0, a0, a1          # 1197 = 9 * (128 + 5)
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    lui     t1, %hi(quiz_states)
    slli    t0, a0, 7
    slli    a0, a0, 1
    addi    t1, t1, %lo(quiz_states)
    add     a0, a0, t0          # 130 i = 128 i + 2 i
    add     a0, a0, t1
    ret
    .size quiz_slot, .-quiz_slot

# Eight words from \o(a1) to \o(a0): all the loads first, so that no store waits.
    .macro COPY8 o
    lw      t0, \o+0(a1)
    lw      t1, \o+4(a1)
    lw      t2, \o+8(a1)
    lw      t3, \o+12(a1)
    lw      t4, \o+16(a1)
    lw      t5, \o+20(a1)
    lw      t6, \o+24(a1)
    lw      a2, \o+28(a1)
    sw      t0, \o+0(a0)
    sw      t1, \o+4(a0)
    sw      t2, \o+8(a0)
    sw      t3, \o+12(a0)
    sw      t4, \o+16(a0)
    sw      t5, \o+20(a0)
    sw      t6, \o+24(a0)
    sw      a2, \o+28(a0)
    .endm

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    lui     t2, %hi(quiz_states)
    slli    t0, a0, 7
    slli    t1, a1, 7
    addi    t2, t2, %lo(quiz_states)
    slli    a0, a0, 1
    slli    a1, a1, 1
    add     t0, t0, t2
    add     t1, t1, t2
    add     a0, a0, t0          # a0 = the address of dst
    add     a1, a1, t1          # a1 = the address of src
    lhu     a3, 128(a1)
    COPY8   0
    COPY8   32
    COPY8   64
    COPY8   96
    sh      a3, 128(a0)
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    mv      a2, a0
    li      a0, 0
    bgez    a1, 1f
    neg     a1, a1              # a * b = (-a) * (-b)
    neg     a2, a2
1:  andi    t0, a1, 1
    andi    t1, a1, 2
    OCTET   a0, a2, a1, a3, 9f
    OCTET   a0, a2, a3, a1, 9f
9:  ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    lh      a2, 48(a1)          # B2
    srli    a7, a0, 8           # the high bits of u
    addi    a6, a1, 50          # TAB
    addi    a3, a1, 16          # the end of W
    slli    a2, a2, 12          # acc = B2 * 4096
.Lneuron:
    lh      a4, 0(a1)           # W[j]
    andi    t0, a0, 1
    andi    t1, a0, 2
    li      a5, 0
    BIT     a5, a4, a0, t0, 4   # a5 = W[j] * u, u from 0 to 4096: 13 bits
    BIT     a5, a4, a0, t1, 8
    BIT     a5, a4, a0, t0, 16
    BIT     a5, a4, a0, t1, 32
    BIT     a5, a4, a0, t0, 64
    BIT     a5, a4, a0, t1, 128
    BIT     a5, a4, a0, t0, 256
    BIT     a5, a4, a0, t1, 512
    BIT     a5, a4, a7, t0, 4
    BIT     a5, a4, a7, t1, 8
    BIT     a5, a4, a7, t0, 16
    beqz    t1, 1f
    add     a5, a5, a4
1:  slli    a4, a4, 1
    beqz    t0, 2f
    add     a5, a5, a4
2:  lh      t0, 16(a1)          # B[j]
    srai    a5, a5, 12
    lui     t1, 4
    add     a5, a5, t0          # z = ((W[j] * u) >> 12) + B[j]
    lui     t2, 8
    add     a5, a5, t1          # t = z + 16384, kept in 0 to 32767
    addi    t2, t2, -1
    bltz    a5, 3f
    bge     t2, a5, 4f
    mv      a5, t2
    j       4f
3:  li      a5, 0
4:  srli    t3, a5, 10          # i = t >> 10
    andi    a5, a5, 1023        # f = t & 1023
    slli    t3, t3, 1
    andi    t0, a5, 1
    add     t3, t3, a6
    lh      t4, 0(t3)           # TAB[i]
    lh      a4, 2(t3)
    andi    t1, a5, 2
    li      t5, 0
    sub     a4, a4, t4          # TAB[i + 1] - TAB[i]
    BIT     t5, a4, a5, t0, 4   # t5 = difference * f, f has 10 bits
    BIT     t5, a4, a5, t1, 8
    BIT     t5, a4, a5, t0, 16
    BIT     t5, a4, a5, t1, 32
    BIT     t5, a4, a5, t0, 64
    BIT     t5, a4, a5, t1, 128
    BIT     t5, a4, a5, t0, 256
    BIT     t5, a4, a5, t1, 512
    beqz    t0, 5f
    add     t5, t5, a4
5:  slli    a4, a4, 1
    beqz    t1, 6f
    add     t5, t5, a4
6:  srai    t5, t5, 10
    lh      a4, 32(a1)          # V[j]
    add     t5, t5, t4          # act
    addi    a1, a1, 2
    bgez    t5, 7f
    neg     t5, t5
    neg     a4, a4
7:  andi    t0, t5, 1
    andi    t1, t5, 2
    OCTET   a2, a4, t5, t3, 9f  # acc += V[j] * act
    OCTET   a2, a4, t3, t5, 9f
9:  bne     a1, a3, .Lneuron
    srai    a0, a2, 12
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    beqz    a0, 1f
    addi    sp, sp, -16
    xor     t0, a1, a0          # what this level adds
    addi    a0, a0, -1
    sw      ra, 12(sp)
    sw      t0, 8(sp)
    jal     quiz_dfs
    lw      t0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    add     a0, a0, t0
    ret
1:  mv      a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs