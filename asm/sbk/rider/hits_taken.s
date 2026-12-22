# What a hit does to a rider. All that touched him in a frame is in the bits of
# touches; each bit asks for a hit by number, the highest number wins, and the
# winner sets the state the rider goes to.

.set noreorder
.set noat
.set nomacro

# @routine 80084F50 HitAsk5
# WHAT IT DOES: Asks for hit 5: a rider bumped hard from behind while he slides.
# HOW: Refused in the states of flags 0x379000. Unless flag 0x400000 is set the push must
#   also be a hard one and come from behind, within an eighth turn of where he
#   faces; flag 0x400, riding backwards, turns that round.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk5, "ax", @progbits
.globl HitAsk5
HitAsk5:
    lw $v0, 0x2FC($a0)
    lui $at, 0x37                        # 0x00379000
    ori $at, $at, 0x9000
    and $t6, $v0, $at
    beq $t6, $zero, 1f
     sll $t7, $v0, 9
    jr $ra
     li $v0, 0x1
1:
    bltz $t7, 4f
     lui $t8, %hi(hit_way)
    lw $t8, %lo(hit_way)($t8)
    lh $t9, 0x2EC($a0)
    andi $t3, $v0, 0x400
    subu $v1, $t8, $t9
    addiu $v1, $v1, 0x800
    andi $t0, $v1, 0xFFF
    sll $t1, $t0, 16
    sra $t2, $t1, 16
    beq $t3, $zero, 2f
     move $v1, $t2
    addiu $v1, $t2, 0x800
    sll $t4, $v1, 16
    sra $v1, $t4, 16
2:
    lui $t9, %hi(hit_force)
    lw $t9, %lo(hit_force)($t9)
    addiu $v1, $v1, 0x200
    andi $t6, $v1, 0xFFF
    lui $at, 0x3                         # 0x00030000
    sll $t7, $t6, 16
    slt $at, $t9, $at
    bne $at, $zero, 3f
     sra $t8, $t7, 16
    slti $at, $t8, 0x401
    bne $at, $zero, 4f
     nop
3:
    jr $ra
     li $v0, 0x1
4:
    lui $v0, %hi(hit_asked)
    addiu $v0, $v0, %lo(hit_asked)
    lw $t0, 0x0($v0)
    li $t1, 0x5
    slti $at, $t0, 0x5
    beq $at, $zero, 5f
     nop
    sw $t1, 0x0($v0)
5:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085010 HitAsk6
# WHAT IT DOES: Asks for hit 6: as hit 5, for the touch of bit 0x800.
# HOW: Refused in the states of flags 0x379000. Unless flag 0x400000 is set the push must
#   also be a hard one and come from behind, within an eighth turn of where he
#   faces; flag 0x400, riding backwards, turns that round.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk6, "ax", @progbits
.globl HitAsk6
HitAsk6:
    lw $v0, 0x2FC($a0)
    lui $at, 0x37                        # 0x00379000
    ori $at, $at, 0x9000
    and $t6, $v0, $at
    beq $t6, $zero, 1f
     sll $t7, $v0, 9
    jr $ra
     li $v0, 0x1
1:
    bltz $t7, 4f
     lui $t8, %hi(hit_way)
    lw $t8, %lo(hit_way)($t8)
    lh $t9, 0x2EC($a0)
    andi $t3, $v0, 0x400
    subu $v1, $t8, $t9
    addiu $v1, $v1, 0x800
    andi $t0, $v1, 0xFFF
    sll $t1, $t0, 16
    sra $t2, $t1, 16
    beq $t3, $zero, 2f
     move $v1, $t2
    addiu $v1, $t2, 0x800
    sll $t4, $v1, 16
    sra $v1, $t4, 16
2:
    lui $t9, %hi(hit_force)
    lw $t9, %lo(hit_force)($t9)
    addiu $v1, $v1, 0x200
    andi $t6, $v1, 0xFFF
    lui $at, 0x3                         # 0x00030000
    sll $t7, $t6, 16
    slt $at, $t9, $at
    bne $at, $zero, 3f
     sra $t8, $t7, 16
    slti $at, $t8, 0x401
    bne $at, $zero, 4f
     nop
3:
    jr $ra
     li $v0, 0x1
4:
    lui $v0, %hi(hit_asked)
    addiu $v0, $v0, %lo(hit_asked)
    lw $t0, 0x0($v0)
    li $t1, 0x6
    slti $at, $t0, 0x6
    beq $at, $zero, 5f
     nop
    sw $t1, 0x0($v0)
5:
    move $v0, $zero
    jr $ra
     nop

# @routine 800850D0 HitAsk7
# WHAT IT DOES: Asks for hit 7, for the touch of bit 4.
# HOW: Refused in any state of flags 0x37d000. Raises the hit to 7 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk7, "ax", @progbits
.globl HitAsk7
HitAsk7:
    lw $t6, 0x2FC($a0)
    lui $at, 0x37                        # 0x0037D000
    ori $at, $at, 0xD000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x7
    slti $at, $t8, 0x7
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085118 HitAsk11
# WHAT IT DOES: Asks for hit 11: a shot, bit 8.
# HOW: Refused in any state of flags 0x77d000. Raises the hit to 11 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk11, "ax", @progbits
.globl HitAsk11
HitAsk11:
    lw $t6, 0x2FC($a0)
    lui $at, 0x77                        # 0x0077D000
    ori $at, $at, 0xD000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0xB
    slti $at, $t8, 0xB
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085160 HitAsk10
# WHAT IT DOES: Asks for hit 10, for the touch of bit 0x400.
# HOW: Refused in any state of flags 0x77d000. Raises the hit to 10 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk10, "ax", @progbits
.globl HitAsk10
HitAsk10:
    lw $t6, 0x2FC($a0)
    lui $at, 0x77                        # 0x0077D000
    ori $at, $at, 0xD000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0xA
    slti $at, $t8, 0xA
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 800851A8 HitAsk12
# WHAT IT DOES: Asks for hit 12: a shot, bit 0x80.
# HOW: Refused in any state of flags 0x77d000. Raises the hit to 12 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk12, "ax", @progbits
.globl HitAsk12
HitAsk12:
    lw $t6, 0x2FC($a0)
    lui $at, 0x77                        # 0x0077D000
    ori $at, $at, 0xD000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0xC
    slti $at, $t8, 0xC
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 800851F0 HitAsk13
# WHAT IT DOES: Asks for hit 13: a shot, bit 0x100.
# HOW: Refused in any state of flags 0x77d000. Raises the hit to 13 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk13, "ax", @progbits
.globl HitAsk13
HitAsk13:
    lw $t6, 0x2FC($a0)
    lui $at, 0x77                        # 0x0077D000
    ori $at, $at, 0xD000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0xD
    slti $at, $t8, 0xD
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085238 HitAsk8
# WHAT IT DOES: Asks for hit 8: a rider with flag 0x800 touched by another or by a wall.
# HOW: Refused in the states of flags 0x43000, and unless flag 0x800 is set.
#   Raises the hit to 8 unless a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk8, "ax", @progbits
.globl HitAsk8
HitAsk8:
    lw $v0, 0x2FC($a0)
    lui $at, 0x4                         # 0x00043000
    ori $at, $at, 0x3000
    and $t6, $v0, $at
    beq $t6, $zero, 1f
     andi $t7, $v0, 0x800
    jr $ra
     li $v0, 0x1
1:
    bne $t7, $zero, 2f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
2:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x8
    slti $at, $t8, 0x8
    beq $at, $zero, 3f
     nop
    sw $t9, 0x0($v0)
3:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085290 HitAsk9
# WHAT IT DOES: Asks for hit 9: a rider with flag 0x800 touched by what bit 4 stands for.
# HOW: Refused in the states of flags 0x43000, and unless flag 0x800 is set.
#   Raises the hit to 9 unless a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk9, "ax", @progbits
.globl HitAsk9
HitAsk9:
    lw $v0, 0x2FC($a0)
    lui $at, 0x4                         # 0x00043000
    ori $at, $at, 0x3000
    and $t6, $v0, $at
    beq $t6, $zero, 1f
     andi $t7, $v0, 0x800
    jr $ra
     li $v0, 0x1
1:
    bne $t7, $zero, 2f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
2:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x9
    slti $at, $t8, 0x9
    beq $at, $zero, 3f
     nop
    sw $t9, 0x0($v0)
3:
    move $v0, $zero
    jr $ra
     nop

# @routine 800852E8 HitAsk2
# WHAT IT DOES: Asks for hit 2: a rider pushed from the front or the back.
# HOW: Refused in the states of flags 0x43000, for a light push, and for one
#   more than a quarter turn from where he comes from; flag 0x400, riding
#   backwards, turns that round.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk2, "ax", @progbits
.globl HitAsk2
HitAsk2:
    lw $v0, 0x2FC($a0)
    lui $at, 0x4                         # 0x00043000
    ori $at, $at, 0x3000
    and $t6, $v0, $at
    beq $t6, $zero, 1f
     lui $t7, %hi(hit_way)
    jr $ra
     li $v0, 0x1
1:
    lw $t7, %lo(hit_way)($t7)
    lh $t8, 0x2EC($a0)
    andi $t2, $v0, 0x400
    subu $v1, $t7, $t8
    addiu $v1, $v1, 0x800
    andi $t9, $v1, 0xFFF
    sll $t0, $t9, 16
    sra $t1, $t0, 16
    beq $t2, $zero, 2f
     move $v1, $t1
    addiu $v1, $t1, 0x800
    sll $t3, $v1, 16
    sra $v1, $t3, 16
2:
    lui $t8, %hi(hit_force)
    lw $t8, %lo(hit_force)($t8)
    addiu $v1, $v1, 0x400
    lui $at, 0x1                         # 0x00014000
    andi $t5, $v1, 0xFFF
    ori $at, $at, 0x4000
    sll $t6, $t5, 16
    slt $at, $t8, $at
    bne $at, $zero, 3f
     sra $t7, $t6, 16
    slti $at, $t7, 0x801
    bne $at, $zero, 4f
     lui $v0, %hi(hit_asked)
3:
    jr $ra
     li $v0, 0x1
4:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t9, 0x0($v0)
    li $t0, 0x2
    slti $at, $t9, 0x2
    beq $at, $zero, 5f
     nop
    sw $t0, 0x0($v0)
5:
    move $v0, $zero
    jr $ra
     nop

# @routine 800853A0 HitAsk1
# WHAT IT DOES: Asks for hit 1, the lightest.
# HOW: Refused in any state of flags 0x43000. Raises the hit to 1 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk1, "ax", @progbits
.globl HitAsk1
HitAsk1:
    lw $t6, 0x2FC($a0)
    lui $at, 0x4                         # 0x00043000
    ori $at, $at, 0x3000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x1
    bgtz $t8, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 800853E4 HitAsk14
# WHAT IT DOES: Asks for hit 14: the ground kinds 3 and 8 do it.
# HOW: Refused in any state of flags 0x345001. Raises the hit to 14 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk14, "ax", @progbits
.globl HitAsk14
HitAsk14:
    lw $t6, 0x2FC($a0)
    lui $at, 0x34                        # 0x00345001
    ori $at, $at, 0x5001
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0xE
    slti $at, $t8, 0xE
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 8008542C HitAsk15
# WHAT IT DOES: Asks for hit 15: a shot, bit 0x10.
# HOW: Refused in any state of flags 0x775000. Raises the hit to 15 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk15, "ax", @progbits
.globl HitAsk15
HitAsk15:
    lw $t6, 0x2FC($a0)
    lui $at, 0x77                        # 0x00775000
    ori $at, $at, 0x5000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0xF
    slti $at, $t8, 0xF
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085474 HitAsk16
# WHAT IT DOES: Asks for hit 16, for the touch of bit 0x20.
# HOW: Refused in the states of flags 0x375000, and while flatten_guard or flicker_timer counts.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk16, "ax", @progbits
.globl HitAsk16
HitAsk16:
    lw $t6, 0x2FC($a0)
    lui $at, 0x37                        # 0x00375000
    ori $at, $at, 0x5000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     nop
    jr $ra
     li $v0, 0x1
1:
    lh $t8, 0x2D4($a0)
    nop
    beq $t8, $zero, 2f
     nop
    jr $ra
     li $v0, 0x1
2:
    lh $t9, 0x320($a0)
    lui $v0, %hi(hit_asked)
    beq $t9, $zero, 3f
     addiu $v0, $v0, %lo(hit_asked)
    jr $ra
     li $v0, 0x1
3:
    lw $t0, 0x0($v0)
    li $t1, 0x10
    slti $at, $t0, 0x10
    beq $at, $zero, 4f
     nop
    sw $t1, 0x0($v0)
4:
    move $v0, $zero
    jr $ra
     nop

# @routine 800854E8 HitAsk17
# WHAT IT DOES: Asks for hit 17, for the touch of bit 0x1000.
# HOW: Refused in the states of flags 0x375000, and while flicker_timer counts.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk17, "ax", @progbits
.globl HitAsk17
HitAsk17:
    lw $t6, 0x2FC($a0)
    lui $at, 0x37                        # 0x00375000
    ori $at, $at, 0x5000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     nop
    jr $ra
     li $v0, 0x1
1:
    lh $t8, 0x320($a0)
    lui $v0, %hi(hit_asked)
    beq $t8, $zero, 2f
     addiu $v0, $v0, %lo(hit_asked)
    jr $ra
     li $v0, 0x1
2:
    lw $t9, 0x0($v0)
    li $t0, 0x11
    slti $at, $t9, 0x11
    beq $at, $zero, 3f
     nop
    sw $t0, 0x0($v0)
3:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085544 HitAsk3
# WHAT IT DOES: Asks for hit 3: a shot, bit 0x40.
# HOW: Refused in any state of flags 0x775000. Raises the hit to 3 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk3, "ax", @progbits
.globl HitAsk3
HitAsk3:
    lw $t6, 0x2FC($a0)
    lui $at, 0x77                        # 0x00775000
    ori $at, $at, 0x5000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x3
    slti $at, $t8, 0x3
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 8008558C HitAsk4
# WHAT IT DOES: Asks for hit 4, for the touch of bit 0x2000.
# HOW: Refused in any state of flags 0x775000. Raises the hit to 4 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk4, "ax", @progbits
.globl HitAsk4
HitAsk4:
    lw $t6, 0x2FC($a0)
    lui $at, 0x77                        # 0x00775000
    ori $at, $at, 0x5000
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x4
    slti $at, $t8, 0x4
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 800855D4 HitAsk18
# WHAT IT DOES: Asks for hit 18: the ground kinds 6, 12 and 16 do it.
# HOW: Refused in any state of flags 0x41001. Raises the hit to 18 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk18, "ax", @progbits
.globl HitAsk18
HitAsk18:
    lw $t6, 0x2FC($a0)
    lui $at, 0x4                         # 0x00041001
    ori $at, $at, 0x1001
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x12
    slti $at, $t8, 0x12
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 8008561C HitAsk19
# WHAT IT DOES: Asks for hit 19: the ground kinds 7, 14 and 15 do it.
# HOW: Refused in any state of flags 0x41001. Raises the hit to 19 unless
#   a higher one is already there.
# Entry: the rider. Exit: 1 when he is spared, else 0.
.section .text.HitAsk19, "ax", @progbits
.globl HitAsk19
HitAsk19:
    lw $t6, 0x2FC($a0)
    lui $at, 0x4                         # 0x00041001
    ori $at, $at, 0x1001
    and $t7, $t6, $at
    beq $t7, $zero, 1f
     lui $v0, %hi(hit_asked)
    jr $ra
     li $v0, 0x1
1:
    addiu $v0, $v0, %lo(hit_asked)
    lw $t8, 0x0($v0)
    li $t9, 0x13
    slti $at, $t8, 0x13
    beq $at, $zero, 2f
     nop
    sw $t9, 0x0($v0)
2:
    move $v0, $zero
    jr $ra
     nop

# @routine 80085664 HitsSettle
# WHAT IT DOES: Settles what a rider's touches this frame do to him.
# HOW: Works out how hard and which way he was pushed, asks for a hit for each
#   bit of touches and for the ground he is on, and puts him in the state of the
#   hit that wins: he calls out, and for a shot the one who fired it (hit_by)
#   gets his mark. HitAsk10 is asked twice, to no effect.
# Entry: the rider. Exit: nothing; state to state_part are the new state, touches is
#   cleared.
# @table 800E1870 HitsSettle_table
.section .text.HitsSettle, "ax", @progbits
.globl HitsSettle
HitsSettle:
    addiu $sp, $sp, -0x50
    lui $at, %hi(hit_asked)
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $zero, %lo(hit_asked)($at)
    lhu $v0, 0x2C6($a0)
    move $s0, $a0
    beq $v0, $zero, 14f
     andi $t6, $v0, 0x200
    beq $t6, $zero, 1f
     nop
    lh $a0, 0x502($a0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundHeight
     nop
    lw $t7, 0x5C($s0)
    lui $at, 0xB                         # 0x000B0000
    addu $t8, $v0, $at
    slt $at, $t7, $t8
    beq $at, $zero, 1f
     nop
    lhu $t9, 0x2C6($s0)
    nop
    ori $t0, $t9, 0x1
    sh $t0, 0x2C6($s0)
1:
    lw $t1, 0x2C8($s0)
    lw $t2, 0x40($s0)
    lui $v0, %hi(hit_push_x)
    addiu $v0, $v0, %lo(hit_push_x)
    subu $t3, $t1, $t2
    sw $t3, 0x0($v0)
    lw $t5, 0x48($s0)
    lw $t4, 0x2CC($s0)
    lui $at, %hi(hit_push_z)
    subu $t6, $t4, $t5
    sw $t6, %lo(hit_push_z)($at)
    lw $a3, 0x0($v0)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lui $t2, %hi(hit_push_z)
    lw $a3, %lo(hit_push_z)($t2)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lui $a0, %hi(hit_push_x)
    lui $a1, %hi(hit_push_z)
    srl $t3, $v0, 1
    lui $at, %hi(hit_force)
    lw $a1, %lo(hit_push_z)($a1)
    lw $a0, %lo(hit_push_x)($a0)
    jal DirectionOfLine
     sw $t3, %lo(hit_force)($at)
    lui $at, %hi(hit_way)
    sw $v0, %lo(hit_way)($at)
    lhu $t8, 0x2C6($s0)
    nop
    andi $t9, $t8, 0x1
    beq $t9, $zero, 2f
     nop
    jal HitAsk8
     move $a0, $s0
    beq $v0, $zero, 2f
     nop
    jal HitAsk5
     move $a0, $s0
    beq $v0, $zero, 2f
     nop
    jal HitAsk2
     move $a0, $s0
    beq $v0, $zero, 2f
     nop
    jal HitAsk1
     move $a0, $s0
2:
    lhu $t0, 0x2C6($s0)
    nop
    andi $t1, $t0, 0x2
    beq $t1, $zero, 3f
     nop
    jal HitAsk8
     move $a0, $s0
    beq $v0, $zero, 3f
     nop
    jal HitAsk5
     move $a0, $s0
3:
    lhu $a0, 0x2C6($s0)
    nop
    andi $t2, $a0, 0x800
    beq $t2, $zero, 4f
     andi $t4, $a0, 0x400
    jal HitAsk6
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t4, $a0, 0x400
4:
    beq $t4, $zero, 5f
     nop
    jal HitAsk10
     move $a0, $s0
    beq $v0, $zero, 5f
     nop
    jal HitAsk10
     move $a0, $s0
5:
    lhu $t5, 0x2C6($s0)
    nop
    andi $t6, $t5, 0x4
    beq $t6, $zero, 6f
     nop
    jal HitAsk9
     move $a0, $s0
    beq $v0, $zero, 6f
     nop
    jal HitAsk7
     move $a0, $s0
6:
    lhu $a0, 0x2C6($s0)
    nop
    andi $t7, $a0, 0x8
    beq $t7, $zero, 7f
     andi $t3, $a0, 0x100
    jal HitAsk11
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t3, $a0, 0x100
7:
    beq $t3, $zero, 8f
     andi $t8, $a0, 0x10
    jal HitAsk13
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t8, $a0, 0x10
8:
    beq $t8, $zero, 9f
     andi $t9, $a0, 0x20
    jal HitAsk15
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t9, $a0, 0x20
9:
    beq $t9, $zero, 10f
     andi $t0, $a0, 0x1000
    jal HitAsk16
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t0, $a0, 0x1000
10:
    beq $t0, $zero, 11f
     andi $t1, $a0, 0x40
    jal HitAsk17
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t1, $a0, 0x40
11:
    beq $t1, $zero, 12f
     andi $t2, $a0, 0x2000
    jal HitAsk3
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t2, $a0, 0x2000
12:
    beq $t2, $zero, 13f
     andi $t4, $a0, 0x80
    jal HitAsk4
     move $a0, $s0
    lhu $a0, 0x2C6($s0)
    nop
    andi $t4, $a0, 0x80
13:
    beq $t4, $zero, 14f
     nop
    jal HitAsk12
     move $a0, $s0
14:
    lb $a0, 0x330($s0)
    li $at, 0x3
    bne $a0, $at, 15f
     sh $zero, 0x2C6($s0)
    lb $t5, 0x331($s0)
    li $at, 0x3
    bne $t5, $at, 16f
     li $at, 0x8
    jal HitAsk14
     move $a0, $s0
    lb $a0, 0x330($s0)
    nop
15:
    li $at, 0x8
16:
    bne $a0, $at, 17f
     li $at, 0x6
    jal HitAsk14
     move $a0, $s0
    lb $a0, 0x330($s0)
    nop
    li $at, 0x6
17:
    beq $a0, $at, 18f
     li $at, 0xC
    beq $a0, $at, 18f
     li $at, 0x10
    bne $a0, $at, 19f
     li $at, 0x7
18:
    jal HitAsk18
     move $a0, $s0
    lb $a0, 0x330($s0)
    nop
    li $at, 0x7
19:
    beq $a0, $at, 20f
     li $at, 0xE
    beq $a0, $at, 20f
     li $at, 0xF
    bne $a0, $at, 21f
     nop
20:
    jal HitAsk19
     move $a0, $s0
21:
    lui $t6, %hi(hit_asked)
    lw $t6, %lo(hit_asked)($t6)
    lui $v0, %hi(hit_asked)
    beq $t6, $zero, 62f
     lw $ra, 0x24($sp)
    lw $t7, 0x2FC($s0)
    nop
    andi $t3, $t7, 0x800
    beq $t3, $zero, 22f
     nop
    sb $zero, 0x2C3($s0)
22:
    sb $zero, 0x57A($s0)
    lw $v0, %lo(hit_asked)($v0)
    nop
    addiu $t8, $v0, -0x1
    sltiu $at, $t8, 0x13
    beq $at, $zero, 61f
     sll $t8, $t8, 2
    lui $at, %hi(HitsSettle_table)
    addu $at, $at, $t8
    lw $t8, %lo(HitsSettle_table)($at)
    nop
    jr $t8
     nop
23:
    li $at, 0x6
    bne $v0, $at, 24f
     move $a0, $s0
    lhu $t9, 0x0($s0)
    lui $t1, %hi(camera_shown)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 4
    addu $t1, $t1, $t0
    lb $t1, %lo(camera_shown)($t1)
    li $a0, 0x47
    beq $t1, $zero, 25f
     li $t2, 0x4
    jal SoundPlay
     li $a1, 0x32
    b 25f
     li $t2, 0x4
24:
    jal RiderShout
     li $a1, 0x2
    li $t2, 0x4
25:
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    lui $t4, %hi(hit_way)
    lw $t4, %lo(hit_way)($t4)
    lw $t5, 0x2C8($s0)
    lw $t6, 0x2CC($s0)
    lb $t7, 0x14($s0)
    sh $t4, 0x2DE($s0)
    sw $t5, 0x2E0($s0)
    bne $t7, $zero, 61f
     sw $t6, 0x2E4($s0)
    li $a0, 0x14
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a3, 0x284($s0)
    lw $t8, 0x280($s0)
    lh $a0, 0x0($s0)
    lh $a1, 0x2DE($s0)
    move $a2, $zero
    bgez $a3, 26f
     sra $t3, $a3, 1
    addiu $at, $a3, 0x1
    sra $t3, $at, 1
26:
    move $a3, $t3
    jal HitBurstMakeAtRider
     sw $t8, 0x10($sp)
    b 62f
     lw $ra, 0x24($sp)
27:
    move $a0, $s0
    jal RiderShout
     li $a1, 0x2
    lb $t0, 0x14($s0)
    li $t9, 0xE
    sh $t9, 0x300($s0)
    sh $zero, 0x302($s0)
    bne $t0, $zero, 61f
     sh $zero, 0x304($s0)
    li $a0, 0x14
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a3, 0x284($s0)
    lw $t2, 0x280($s0)
    lui $a1, %hi(hit_way+0x2)
    lh $a1, %lo(hit_way+0x2)($a1)
    lh $a0, 0x0($s0)
    move $a2, $zero
    bgez $a3, 28f
     sra $t1, $a3, 1
    addiu $at, $a3, 0x1
    sra $t1, $at, 1
28:
    move $a3, $t1
    jal HitBurstMakeAtRider
     sw $t2, 0x10($sp)
    b 62f
     lw $ra, 0x24($sp)
29:
    move $a0, $s0
    jal RiderShout
     li $a1, 0x2
    li $t4, 0xE
    sh $t4, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    lui $t5, %hi(hit_way)
    lw $t5, %lo(hit_way)($t5)
    lw $t6, 0x2C8($s0)
    lw $t7, 0x2CC($s0)
    sh $t5, 0x2DE($s0)
    sw $t6, 0x2E0($s0)
    b 61f
     sw $t7, 0x2E4($s0)
30:
    move $a0, $s0
    jal RiderShout
     li $a1, 0x2
    li $t3, 0x3
    sh $t3, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    lui $t8, %hi(hit_way)
    lw $t8, %lo(hit_way)($t8)
    lw $t9, 0x2C8($s0)
    lw $t0, 0x2CC($s0)
    lb $t1, 0x14($s0)
    sh $t8, 0x2DE($s0)
    sw $t9, 0x2E0($s0)
    bne $t1, $zero, 61f
     sw $t0, 0x2E4($s0)
    li $a0, 0x14
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a3, 0x284($s0)
    lw $t4, 0x280($s0)
    lh $a0, 0x0($s0)
    lh $a1, 0x2DE($s0)
    li $a2, 0x1
    bgez $a3, 31f
     sra $t2, $a3, 1
    addiu $at, $a3, 0x1
    sra $t2, $at, 1
31:
    move $a3, $t2
    jal HitBurstMakeAtRider
     sw $t4, 0x10($sp)
    b 62f
     lw $ra, 0x24($sp)
32:
    ori $t5, $zero, 0xC000
    b 61f
     sw $t5, 0x310($s0)
33:
    lb $t6, 0x14($s0)
    li $a0, 0x14
    bne $t6, $zero, 35f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a3, 0x284($s0)
    lh $a0, 0x0($s0)
    sw $zero, 0x10($sp)
    move $a1, $zero
    li $a2, 0x1
    bgez $a3, 34f
     sra $t7, $a3, 1
    addiu $at, $a3, 0x1
    sra $t7, $at, 1
34:
    jal HitBurstMakeAtRider
     move $a3, $t7
35:
    move $a0, $s0
    jal RiderShout
     li $a1, 0x2
    li $t3, 0xB
    sh $t3, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
36:
    lh $t9, 0x2D2($s0)
    li $v1, 0x60C
    andi $t0, $t9, 0x3
    multu $t0, $v1
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $t8, 0x1
    li $a1, 0x2
    move $a0, $s0
    mflo $t1
    addu $t2, $v0, $t1
    sb $t8, 0x517($t2)
    lh $t4, 0x2D2($s0)
    nop
    andi $t5, $t4, 0x3
    multu $t5, $v1
    mflo $t6
    addu $t7, $v0, $t6
    lbu $t3, 0x4($t7)
    nop
    beq $t3, $zero, 37f
     nop
    jal RiderShout
     move $a0, $s0
    b 38f
     li $t9, 0x28
37:
    jal RiderShout
     li $a1, 0x3
    li $t9, 0x28
38:
    sh $t9, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
39:
    lh $t1, 0x2D2($s0)
    li $v1, 0x60C
    andi $t8, $t1, 0x3
    multu $t8, $v1
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $t0, 0x1
    li $a1, 0x2
    move $a0, $s0
    mflo $t2
    addu $t4, $v0, $t2
    sb $t0, 0x517($t4)
    lh $t5, 0x2D2($s0)
    nop
    andi $t6, $t5, 0x3
    multu $t6, $v1
    mflo $t7
    addu $t3, $v0, $t7
    lbu $t9, 0x4($t3)
    nop
    beq $t9, $zero, 40f
     nop
    jal RiderShout
     move $a0, $s0
    b 41f
     li $t1, 0x1A
40:
    jal RiderShout
     li $a1, 0x3
    li $t1, 0x1A
41:
    sh $t1, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
42:
    lh $t2, 0x2D2($s0)
    li $v1, 0x60C
    andi $t0, $t2, 0x3
    multu $t0, $v1
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $t8, 0x1
    li $a1, 0x2
    move $a0, $s0
    mflo $t4
    addu $t5, $v0, $t4
    sb $t8, 0x517($t5)
    lh $t6, 0x2D2($s0)
    nop
    andi $t7, $t6, 0x3
    multu $t7, $v1
    mflo $t3
    addu $t9, $v0, $t3
    lbu $t1, 0x4($t9)
    nop
    beq $t1, $zero, 43f
     nop
    jal RiderShout
     move $a0, $s0
    b 44f
     li $t2, 0x1B
43:
    jal RiderShout
     li $a1, 0x3
    li $t2, 0x1B
44:
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
45:
    move $a0, $s0
    jal RiderShout
     li $a1, 0x4
    li $t0, 0xA
    sh $t0, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
46:
    lh $t8, 0x2D2($s0)
    li $v1, 0x60C
    andi $t5, $t8, 0x3
    multu $t5, $v1
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $t4, 0x1
    li $a1, 0x2
    move $a0, $s0
    mflo $t6
    addu $t7, $v0, $t6
    sb $t4, 0x517($t7)
    lh $t3, 0x2D2($s0)
    nop
    andi $t9, $t3, 0x3
    multu $t9, $v1
    mflo $t1
    addu $t2, $v0, $t1
    lbu $t0, 0x4($t2)
    nop
    beq $t0, $zero, 47f
     nop
    jal RiderShout
     move $a0, $s0
    b 48f
     li $t8, 0x17
47:
    jal RiderShout
     li $a1, 0x3
    li $t8, 0x17
48:
    sh $t8, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
49:
    li $at, 0x11
    bne $v0, $at, 51f
     move $a0, $s0
    lh $t5, 0x2D2($s0)
    li $v1, 0x60C
    andi $t6, $t5, 0x3
    multu $t6, $v1
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $a1, 0x2
    move $a0, $s0
    mflo $t4
    addu $t7, $v0, $t4
    lbu $t3, 0x4($t7)
    nop
    beq $t3, $zero, 50f
     nop
    jal RiderShout
     move $a0, $s0
    b 52f
     lb $t9, 0x14($s0)
50:
    jal RiderShout
     li $a1, 0x3
    b 52f
     lb $t9, 0x14($s0)
51:
    jal RiderShout
     li $a1, 0x2
    lb $t9, 0x14($s0)
52:
    move $a1, $zero
    bne $t9, $zero, 54f
     li $a2, 0x3
    lw $a3, 0x284($s0)
    lh $a0, 0x0($s0)
    bgez $a3, 53f
     sra $t1, $a3, 1
    addiu $at, $a3, 0x1
    sra $t1, $at, 1
53:
    move $a3, $t1
    jal HitBurstMakeAtRider
     sw $zero, 0x10($sp)
54:
    li $t2, 0x18
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
55:
    lh $t8, 0x2D2($s0)
    li $v1, 0x60C
    andi $t5, $t8, 0x3
    multu $t5, $v1
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $t0, 0x1
    li $a1, 0x2
    move $a0, $s0
    mflo $t6
    addu $t4, $v0, $t6
    sb $t0, 0x517($t4)
    lh $t7, 0x2D2($s0)
    nop
    andi $t3, $t7, 0x3
    multu $t3, $v1
    mflo $t9
    addu $t1, $v0, $t9
    lbu $t2, 0x4($t1)
    nop
    beq $t2, $zero, 56f
     nop
    jal RiderShout
     move $a0, $s0
    b 57f
     li $t8, 0x19
56:
    jal RiderShout
     li $a1, 0x3
    li $t8, 0x19
57:
    sh $t8, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
58:
    move $a0, $s0
    jal RiderShout
     li $a1, 0x2
    li $t5, 0x19
    sh $t5, 0x300($s0)
    sh $zero, 0x302($s0)
    b 61f
     sh $zero, 0x304($s0)
59:
    li $t6, 0x6
    lb $a0, 0x330($s0)
    sh $t6, 0x300($s0)
    sh $zero, 0x302($s0)
    jal GroundSprayKind
     sh $zero, 0x304($s0)
    beq $v0, $zero, 61f
     li $t0, 0x1C
    b 61f
     sh $t0, 0x300($s0)
60:
    li $t4, 0x9
    sh $t4, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
61:
    lw $ra, 0x24($sp)
62:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x50
.section .rodata.HitsSettle_table, "a", @progbits
HitsSettle_table:
    .word 32b
    .word 30b
    .word 55b
    .word 58b
    .word 23b
    .word 23b
    .word 33b
    .word 27b
    .word 29b
    .word 35b
    .word 36b
    .word 39b
    .word 42b
    .word 45b
    .word 46b
    .word 49b
    .word 49b
    .word 59b
    .word 60b

# @routine 800860A0 RiderGroundIsSafe
# WHAT IT DOES: Says whether a rider can be set down where he is.
# HOW: Not on the ground kinds 3, 6, 7, 8, 12, 14, 15 and 16.
# Entry: the rider. Exit: 1 if he can, else 0.
.section .text.RiderGroundIsSafe, "ax", @progbits
.globl RiderGroundIsSafe
RiderGroundIsSafe:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a3, $a0
    lw $a1, 0x1C($a3)
    lw $a2, 0x24($a3)
    lh $a0, 0x502($a0)
    jal GroundKind
     nop
    li $at, 0x3
    lw $ra, 0x14($sp)
    bne $v0, $at, 1f
     li $at, 0x6
    b 8f
     move $v0, $zero
    li $at, 0x6
1:
    bne $v0, $at, 2f
     li $at, 0x7
    b 8f
     move $v0, $zero
    li $at, 0x7
2:
    bne $v0, $at, 3f
     li $at, 0x8
    b 8f
     move $v0, $zero
    li $at, 0x8
3:
    bne $v0, $at, 4f
     li $at, 0xC
    b 8f
     move $v0, $zero
    li $at, 0xC
4:
    bne $v0, $at, 5f
     li $at, 0xE
    b 8f
     move $v0, $zero
    li $at, 0xE
5:
    bne $v0, $at, 6f
     li $at, 0xF
    b 8f
     move $v0, $zero
    li $at, 0xF
6:
    bne $v0, $at, 7f
     li $at, 0x10
    b 8f
     move $v0, $zero
    li $at, 0x10
7:
    bne $v0, $at, 8f
     li $v0, 0x1
    b 8f
     move $v0, $zero
    li $v0, 0x1
8:
    jr $ra
     addiu $sp, $sp, 0x18
