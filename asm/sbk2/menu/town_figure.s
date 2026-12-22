# The figure that walks about the town: the first player's rider.

.set noreorder
.set noat
.set nomacro

# @routine 80018800 TownFigureStart
# WHAT IT DOES: Makes the walker's figure.
# HOW: Models 80 and on, one for each rider.
# Entry: the task's work. Exit: nothing.
.section .text.TownFigureStart, "ax", @progbits
.globl TownFigureStart
TownFigureStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $a0, 0x9($v1)
    addu $a1, $v0, $zero
    jal ActorMakePlain
     addiu $a0, $a0, 0x50
    lui $a0, %hi(TownFigureEnd)
    addiu $a0, $a0, %lo(TownFigureEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(TownFigureWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownFigureWait)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80018858 TownFigureWait
# WHAT IT DOES: Holds the figure until the town is there.
# HOW: Waits for its count to run out.
# Entry: the task's work. Exit: nothing.
.section .text.TownFigureWait, "ax", @progbits
.globl TownFigureWait
TownFigureWait:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x429($v0)
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(TownFigureReady)
    addiu $a0, $a0, %lo(TownFigureReady)
    jal TaskSetStep
     sb $zero, 0x5($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80018898 TownFigureReady
# WHAT IT DOES: Shows the figure for the first time.
# HOW: Puts it where the walker is and starts his motion.
# Entry: the task's work. Exit: nothing.
.section .text.TownFigureReady, "ax", @progbits
.globl TownFigureReady
TownFigureReady:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a0, 0x0($s1)
    jal ActorClearLowFlag
     addu $s0, $v0, $zero
    lw $a0, 0x0($s1)
    jal ActorSetPlace
     addiu $a1, $s0, 0x3B0
    lbu $v0, 0x400($s0)
    lw $a0, 0x0($s1)
    sb $v0, 0x4($s1)
    jal ActorPlay
     lbu $a1, 0x400($s0)
    jal ActorDraw
     lw $a0, 0x0($s1)
    lui $a0, %hi(TownFigureUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownFigureUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80018904 TownFigureUpdate
# WHAT IT DOES: Moves the figure with the walker.
# HOW: Takes over his place, face and motion each frame; walking and running go on from the frame the other was at.
#      Turning about is not broken off: when it ends, the walker's motion follows.
# Entry: the task's work. Exit: nothing.
.section .text.TownFigureUpdate, "ax", @progbits
.globl TownFigureUpdate
TownFigureUpdate:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lw $a0, 0x0($s1)
    addu $s2, $v0, $zero
    jal ActorSetPlace
     addiu $a1, $s2, 0x3B0
    lbu $v1, 0x403($s2)
    lbu $v0, 0x5($s1)
    beq $v1, $v0, 1f
     sll $a1, $v1, 24
    lw $a0, 0x0($s1)
    sra $a1, $a1, 24
    jal ActorSetFace
     sb $v1, 0x5($s1)
1:
    lbu $a0, 0x400($s2)
    lbu $v1, 0x4($s1)
    andi $v0, $a0, 0xFF
    beq $v0, $v1, 3f
     li $v0, 0x1
    beq $v1, $v0, 3f
     nop
    sb $a0, 0x4($s1)
    lbu $a1, 0x400($s2)
    andi $v0, $a1, 0xFF
    xori $v1, $v0, 0x2
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x4
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 2f
     li $v0, -0x1
    sw $v0, 0x10($sp)
    sw $zero, 0x14($sp)
    lw $a0, 0x0($s1)
    li $a2, -0x1
    jal ActorStartMotion
     li $a3, -0x1
    j 3f
     nop
2:
    jal ActorPlay
     lw $a0, 0x0($s1)
3:
    jal ActorStep
     lw $a0, 0x0($s1)
    lw $a0, 0x0($s1)
    jal ActorDraw
     addu $s0, $v0, $zero
    beq $s0, $zero, 5f
     li $v0, 0x1
    sb $v0, 0x401($s2)
    lbu $v1, 0x4($s1)
    li $v0, 0x1
    bne $v1, $v0, 5f
     nop
    lbu $v0, 0x400($s2)
    sb $zero, 0x404($s2)
    sb $v0, 0x4($s1)
    lbu $a1, 0x400($s2)
    andi $v0, $a1, 0xFF
    xori $v1, $v0, 0x2
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x4
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 4f
     li $v0, -0x1
    sw $v0, 0x10($sp)
    sw $zero, 0x14($sp)
    lw $a0, 0x0($s1)
    li $a2, -0x1
    jal ActorStartMotion
     li $a3, -0x1
    j 5f
     nop
4:
    jal ActorPlay
     lw $a0, 0x0($s1)
5:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80018A5C TownFigureEnd
# WHAT IT DOES: Gives the figure's model back.
# HOW: Hides it and frees it when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TownFigureEnd, "ax", @progbits
.globl TownFigureEnd
TownFigureEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal ActorSetLowFlag
     lw $a0, 0x0($s0)
    jal ActorFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
