// SPDX-License-Identifier: MIT
// quiz-enc: the instruction builders of Problem A of the quiz in RV32I. The contracts
// and the layouts are in quiz-enc.h.

    .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:                      # a0 = opcode, a1 = funct3, a2 = rd, a3 = rs1, a4 = imm (12 bits)
    slli    a1, a1, 12
    slli    a2, a2, 7
    slli    a3, a3, 15
    slli    a4, a4, 20
    or      a0, a0, a1
    or      a2, a2, a3
    or      a0, a0, a4
    or      a0, a0, a2
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = imm (-2048 to 2047)
    srli    t0, a3, 5
    andi    a3, a3, 31
    slli    a0, a0, 12
    slli    a1, a1, 15
    slli    a2, a2, 20
    slli    t0, t0, 25          # imm[11:5]
    slli    a3, a3, 7           # imm[4:0]
    or      a0, a0, a1
    or      a2, a2, t0
    addi    a3, a3, 0x23
    or      a0, a0, a2
    or      a0, a0, a3
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = off (even, -4096 to 4094)
    srli    t0, a3, 11
    slli    t1, a3, 21
    srli    t2, a3, 31          # off[12] is the sign
    andi    t0, t0, 1           # off[11]
    srli    t1, t1, 26
    andi    a3, a3, 30          # off[4:1]
    slli    t1, t1, 25          # off[10:5]
    slli    t2, t2, 31
    or      a3, a3, t0
    slli    a0, a0, 12
    slli    a1, a1, 15
    slli    a3, a3, 7
    slli    a2, a2, 20
    or      t1, t1, t2
    or      a0, a0, a1
    addi    a3, a3, 0x63
    or      a2, a2, t1
    or      a0, a0, a3
    or      a0, a0, a2
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:                      # a0 = rd, a1 = off (even, -1048576 to 1048574)
    srli    t0, a1, 11
    slli    t1, a1, 21
    lui     t2, 0x800FF         # off[20], which is the sign, and off[19:12] stay in place
    slli    a0, a0, 7
    andi    t0, t0, 1
    srli    t1, t1, 1           # off[10:1]
    and     t2, t2, a1
    slli    t0, t0, 20          # off[11]
    addi    a0, a0, 0x6F
    or      t1, t1, t2
    or      a0, a0, t0
    or      a0, a0, t1
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:                      # a0 = opcode (lui 0x37, auipc 0x17), a1 = rd, a2 = imm20
    slli    a1, a1, 7
    slli    a2, a2, 12
    or      a0, a0, a1
    or      a0, a0, a2
    ret
    .size quiz_mk_u, .-quiz_mk_u