# What is to happen to a rider next. Whatever hits him asks for a state here;
# his own routines take it up when they are run. hit_kind holds the state asked
# for. A stronger one takes the place of a weaker, never the other way about,
# and what he is just going through (the bits of hurt_flags) may forbid it.

.set noreorder
.set noat
.set nomacro

# @routine 800588E0 HitAskGround
# WHAT IT DOES: Asks for a state that comes from the ground or a thing on the course, with a push.
# HOW: Only when nothing is asked for and nothing but bit 0x80 is going on.
# Entry: the rider, the state, the push. Exit: nothing.
.section .text.HitAskGround, "ax", @progbits
.globl HitAskGround
HitAskGround:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v0, 0xAC2($a0)
    bne $v0, $zero, 1f
     li $v1, -0x81
    lw $v0, 0xB88($a0)
    and $v0, $v0, $v1
    bne $v0, $zero, 1f
     nop
    sh $a1, 0xAC2($a0)
    addiu $a0, $a0, 0xAC8
    addu $a1, $a2, $zero
    jal memcpy
     li $a2, 0xC
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058924 HitAskLight
# WHAT IT DOES: Asks for state 3.
# HOW: Over states 1 and 2 only.
# Entry: the rider. Exit: nothing.
.section .text.HitAskLight, "ax", @progbits
.globl HitAskLight
HitAskLight:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x3
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x77F
    bne $v0, $zero, 1f
     li $v0, 0x3
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058950 HitAskPushBack
# WHAT IT DOES: Asks for a rider to be pushed back the way something came from.
# HOW: State 4. The push is cut off at 6 and laid along the way; only its length is kept.
# Entry: the rider, the way, how hard. Exit: nothing.
.section .text.HitAskPushBack, "ax", @progbits
.globl HitAskPushBack
HitAskPushBack:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x4
    beq $v0, $zero, 2f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x77F
    bne $v0, $zero, 2f
     li $v0, 0x4
    sh $v0, 0xAC2($a0)
    lui $v0, 0x6                         # 0x00060000
    slt $v0, $v0, $a2
    sh $a1, 0xAC4($a0)
    sw $zero, 0xAC8($a0)
    beq $v0, $zero, 1f
     sw $zero, 0xACC($a0)
    lui $a2, 0x6                         # 0x00060000
1:
    subu $v0, $zero, $a2
    sw $v0, 0xAD0($a0)
2:
    jr $ra
     nop

# @routine 800589A0 HitAskFall
# WHAT IT DOES: Asks for state 0x32.
# HOW: Over weaker ones only, and not in the states of 0x71F.
# Entry: the rider. Exit: nothing.
.section .text.HitAskFall, "ax", @progbits
.globl HitAskFall
HitAskFall:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x32
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x71F
    bne $v0, $zero, 1f
     li $v0, 0x32
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 800589CC HitAskHardPush
# WHAT IT DOES: Asks for state 0x31, a hard push off something.
# HOW: Over weaker ones only, and not in the states of 0x71F.
# Entry: the rider, the push. Exit: nothing.
.section .text.HitAskHardPush, "ax", @progbits
.globl HitAskHardPush
HitAskHardPush:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x31
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x71F
    bne $v0, $zero, 1f
     li $v0, 0x31
    sh $v0, 0xAC2($a0)
    addiu $a0, $a0, 0xAC8
    jal memcpy
     li $a2, 0xC
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058A10 HitAskByScatterShot
# WHAT IT DOES: Asks for state 0x33; a shot does it.
# HOW: Over weaker ones only, and not in the states of 0x59F.
# Entry: the rider. Exit: nothing.
.section .text.HitAskByScatterShot, "ax", @progbits
.globl HitAskByScatterShot
HitAskByScatterShot:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x33
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x59F
    bne $v0, $zero, 1f
     li $v0, 0x33
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058A3C HitAskByShotSecond
# WHAT IT DOES: Asks for state 0x34; a shot does it.
# HOW: Over weaker ones only, and not in the states of 0x4BC.
# Entry: the rider. Exit: nothing.
.section .text.HitAskByShotSecond, "ax", @progbits
.globl HitAskByShotSecond
HitAskByShotSecond:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x34
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x4BC
    bne $v0, $zero, 1f
     li $v0, 0x34
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058A68 HitAskByCommonShot
# WHAT IT DOES: Asks for state 0x35; the common shot and the course's own do it.
# HOW: Over weaker ones only, and not in the states of 0xD8.
# Entry: the rider. Exit: nothing.
.section .text.HitAskByCommonShot, "ax", @progbits
.globl HitAskByCommonShot
HitAskByCommonShot:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x35
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0xD8
    bne $v0, $zero, 1f
     li $v0, 0x35
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058A94 HitAskByShotFourth
# WHAT IT DOES: Asks for state 0x36; a shot does it.
# HOW: Over weaker ones only, and not in the states of 0x49C.
# Entry: the rider. Exit: nothing.
.section .text.HitAskByShotFourth, "ax", @progbits
.globl HitAskByShotFourth
HitAskByShotFourth:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x36
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x49C
    bne $v0, $zero, 1f
     li $v0, 0x36
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058AC0 HitAskByShotFifth
# WHAT IT DOES: Asks for state 0x3C; a shot does it.
# HOW: Over weaker ones only, and not in the states of 0x9C.
# Entry: the rider. Exit: nothing.
.section .text.HitAskByShotFifth, "ax", @progbits
.globl HitAskByShotFifth
HitAskByShotFifth:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x3C
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x9C
    bne $v0, $zero, 1f
     li $v0, 0x3C
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058AEC HitAskThrown
# WHAT IT DOES: Asks for state 0x3D, being thrown by a burst.
# HOW: Over weaker ones only, and not in the states of 0x218.
# Entry: the rider, the push. Exit: nothing.
.section .text.HitAskThrown, "ax", @progbits
.globl HitAskThrown
HitAskThrown:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x3C
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x218
    bne $v0, $zero, 1f
     li $v0, 0x3D
    sh $v0, 0xAC2($a0)
    addiu $a0, $a0, 0xAC8
    jal memcpy
     li $a2, 0xC
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058B30 HitAskByBoss
# WHAT IT DOES: Asks for state 0x3E, when a boss's weapon hits.
# HOW: Not while the rider cannot be seen (unseen_time).
# Entry: the rider. Exit: nothing.
.section .text.HitAskByBoss, "ax", @progbits
.globl HitAskByBoss
HitAskByBoss:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x3C
    beq $v0, $zero, 1f
     nop
    lhu $v0, 0xBA4($a0)
    bne $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x18
    bne $v0, $zero, 1f
     li $v0, 0x3E
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058B68 HitAskStrong
# WHAT IT DOES: Asks for state 0x50.
# HOW: Over weaker ones only, and not in the states of 0x1C.
# Entry: the rider. Exit: nothing.
.section .text.HitAskStrong, "ax", @progbits
.globl HitAskStrong
HitAskStrong:
    lh $v0, 0xAC2($a0)
    slti $v0, $v0, 0x50
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x1C
    bne $v0, $zero, 1f
     li $v0, 0x50
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop

# @routine 80058B94 HitAskStrongest
# WHAT IT DOES: Asks for state 0x64, the strongest.
# HOW: Over any other, unless he is in the state of bit 8.
# Entry: the rider. Exit: nothing.
.section .text.HitAskStrongest, "ax", @progbits
.globl HitAskStrongest
HitAskStrongest:
    lw $v0, 0xB88($a0)
    andi $v0, $v0, 0x8
    bne $v0, $zero, 1f
     li $v0, 0x64
    sh $v0, 0xAC2($a0)
1:
    jr $ra
     nop
