# The third thing a rider wears for a time, besides the fan and the rocket: one
# model on the back that changes its looks.

.set noreorder
.set noat
.set nomacro

# @routine 80043DC0 WornModelInit
# WHAT IT DOES: Starts the third thing that is worn.
# HOW: Loads its model; it grows from 0x200.
# Entry: its work. Exit: nothing.
.section .text.WornModelInit, "ax", @progbits
.globl WornModelInit
WornModelInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(worn_model_look_one)
    addiu $v0, $v0, %lo(worn_model_look_one)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    lui $a0, %hi(WornModelFree)
    addiu $a0, $a0, %lo(WornModelFree)
    sw $v0, 0x28($s0)
    li $v0, 0x200
    sw $zero, 0x2C($s0)
    jal TaskSetEnd
     sh $v0, 0x46($s0)
    lui $a0, %hi(WornModelCarry)
    jal TaskRunStep
     addiu $a0, $a0, %lo(WornModelCarry)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80043E24 WornModelCarry
# WHAT IT DOES: Keeps the third thing on the rider's back.
# HOW: As the fan, with long_helper_time as its time and long_helper as its mark. Its looks change every four frames; its sound is heard once.
# Entry: its work. Exit: nothing.
.section .text.WornModelCarry, "ax", @progbits
.globl WornModelCarry
WornModelCarry:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lhu $a1, 0x44($s1)
    lui $s0, %hi(turn_scratch)
    addiu $s0, $s0, %lo(turn_scratch)
    addu $a0, $s0, $zero
    jal TurnY
     addu $s2, $v0, $zero
    lw $a1, 0x3C($s1)
    addu $a0, $s0, $zero
    addu $a2, $s1, $zero
    jal XformJoin
     addiu $a1, $a1, 0x3F8
    lh $v1, 0x46($s1)
    li $v0, 0x200
    bne $v1, $v0, 1f
     li $v0, 0x2000
    addiu $a0, $s1, 0x14
    jal SoundAt
     li $a1, 0x1D
    lh $v1, 0x46($s1)
    li $v0, 0x2000
1:
    beq $v1, $v0, 2f
     addu $a0, $v1, $zero
    addiu $v0, $a0, 0x200
    sh $v0, 0x46($s1)
2:
    lh $a1, 0x46($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 3f
     nop
    lui $v0, %hi(worn_model_look_one)
    addiu $v0, $v0, %lo(worn_model_look_one)
    j 4f
     sw $v0, 0x20($s1)
3:
    lui $v0, %hi(worn_model_look_two)
    addiu $v0, $v0, %lo(worn_model_look_two)
    sw $v0, 0x20($s1)
4:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
5:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 5b
     addu $a0, $s0, $zero
    lw $a0, 0x3C($s1)
    lw $v0, 0xB84($a0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    bnel $v0, $zero, 6f
     sh $zero, 0xBA6($a0)
6:
    lw $v1, 0x3C($s1)
    lhu $a0, 0xBA6($v1)
    beq $a0, $zero, 7f
     lui $v0, 0x4                         # 0x00040000
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 8f
     addiu $v0, $a0, -0x1
    sh $v0, 0xBA6($v1)
    lw $a0, 0x3C($s1)
    lhu $a1, 0xBA6($a0)
    bne $a1, $zero, 8f
     li $v0, 0x11
    lbu $v1, 0xBBB($a0)
    bne $v1, $v0, 8f
     addiu $v0, $a1, 0x1
    j 8f
     sh $v0, 0xBA6($a0)
7:
    lui $a0, %hi(WornModelFallOff)
    addiu $a0, $a0, %lo(WornModelFallOff)
    sb $zero, 0xBD1($v1)
    jal TaskSetStep
     sw $v0, 0x40($s1)
8:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80043F8C WornModelFallOff
# WHAT IT DOES: Lets the third thing fall off.
# HOW: Up a little first, then down, faster and faster, until its speed is 8 units a frame.
# Entry: its work. Exit: nothing.
.section .text.WornModelFallOff, "ax", @progbits
.globl WornModelFallOff
WornModelFallOff:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
    lw $v0, 0x40($s1)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    lui $v1, 0xFFF8                      # 0xFFF80000
    slt $v1, $v1, $v0
    bne $v1, $zero, 1f
     sw $v0, 0x40($s1)
    jal TaskEnd
     nop
1:
    lw $v0, 0x18($s1)
    lw $v1, 0x40($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    addu $s0, $zero, $zero
2:
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80044018 WornModelFree
# WHAT IT DOES: Gives the third thing's files back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.WornModelFree, "ax", @progbits
.globl WornModelFree
WornModelFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80044050 WornModelMake
# WHAT IT DOES: Puts the third thing on a rider's back.
# HOW: A task of kind 0. It leans by 0x1000 for a rider who stands the other way round (2 in rider_flags).
# Entry: the rider. Exit: its work, or NULL.
.section .text.WornModelMake, "ax", @progbits
.globl WornModelMake
WornModelMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(WornModelInit)
    addiu $a0, $a0, %lo(WornModelInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    beq $v1, $zero, 2f
     addu $v0, $v1, $zero
    sw $s0, 0x3C($v1)
    sh $zero, 0x44($v1)
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 1f
     li $v0, 0x1000
    sh $v0, 0x44($v1)
1:
    addu $v0, $v1, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
