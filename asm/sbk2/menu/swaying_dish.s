# The dish: it sways round while it hangs in the air.

.set noreorder
.set noat
.set nomacro

# @routine 800081C0 DishSwayStart
# WHAT IT DOES: Starts the dish's swaying.
# HOW: Sets the task's routines.
# Entry: nothing. Exit: nothing.
.section .text.DishSwayStart, "ax", @progbits
.globl DishSwayStart
DishSwayStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(DishSwayEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(DishSwayEnd)
    lui $a0, %hi(DishSwayUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DishSwayUpdate)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800081EC DishSwayUpdate
# WHAT IT DOES: Sways the dish while its action is 1.
# HOW: An angle goes round; its cosine and sine tilt the dish about two axes, so that its edge dips in turn. Its turn is
#   cleared first in each frame, so the lift is always one step.
# Entry: the task's work. Exit: nothing.
.section .text.DishSwayUpdate, "ax", @progbits
.globl DishSwayUpdate
DishSwayUpdate:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    addiu $a0, $sp, 0x10
    sw $s0, 0x30($sp)
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    li $a2, 0x20
    sw $ra, 0x3C($sp)
    jal memcpy
     sw $s2, 0x38($sp)
    lw $a0, 0x0($s1)
    lb $v0, 0x3C($a0)
    li $s2, 0x1
    bne $v0, $s2, 1f
     addiu $a0, $a0, 0xF0
    jal TaskEnd
     nop
    j 2f
     nop
1:
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x0($s1)
    lb $v0, 0x3D($v0)
    beq $v0, $zero, 2f
     nop
    bne $v0, $s2, 2f
     nop
    lhu $v0, 0x4($s1)
    addiu $v0, $v0, 0x333
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sh $v0, 0x4($s1)
    lh $a0, 0x4($s1)
    jal Cosine
     addu $s0, $v0, $zero
    sll $a1, $v0, 3
    subu $a1, $a1, $v0
    sll $a1, $a1, 3
    addu $a1, $a1, $v0
    sll $a1, $a1, 2
    subu $a1, $a1, $v0
    sra $a1, $a1, 12
    subu $a1, $zero, $a1
    andi $a1, $a1, 0xFFFF
    sll $a2, $s0, 3
    subu $a2, $a2, $s0
    sll $a2, $a2, 3
    addu $a2, $a2, $s0
    sll $a2, $a2, 2
    subu $a2, $a2, $s0
    lw $a0, 0x0($s1)
    sra $a2, $a2, 12
    andi $a2, $a2, 0xFFFF
    jal TurnZX
     addiu $a0, $a0, 0xF0
    lw $a0, 0x0($s1)
    lw $v0, 0x108($a0)
    lui $v1, 0x3                         # 0x00033333
    ori $v1, $v1, 0x3333
    addu $v0, $v0, $v1
    sw $v0, 0x108($a0)
2:
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80008308 DishSwayEnd
# WHAT IT DOES: Nothing; called when the dish's task has ended.
# HOW: Returns.
# Entry: the task's work. Exit: nothing.
.section .text.DishSwayEnd, "ax", @progbits
.globl DishSwayEnd
DishSwayEnd:
    jr $ra
     nop
