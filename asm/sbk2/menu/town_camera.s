# The town's camera: it stands in the middle and turns after the walker.

.set noreorder
.set noat
.set nomacro

# @routine 80018A90 TownCameraStart
# WHAT IT DOES: Sets the town's camera up.
# HOW: Turned to where the walker is, with a turn between minus and plus half a round.
# Entry: the task's work. Exit: nothing.
.section .text.TownCameraStart, "ax", @progbits
.globl TownCameraStart
TownCameraStart:
    addiu $sp, $sp, -0x70
    sw $s0, 0x60($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x68($sp)
    jal SceneMemory
     sw $s1, 0x64($sp)
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    lui $v1, 0x20                        # 0x00200000
    addu $s1, $v0, $zero
    sw $zero, 0x20($s0)
    sw $v1, 0x24($s0)
    jal memcpy
     sw $zero, 0x28($s0)
    lui $v0, 0x28                        # 0x00280000
    sw $zero, 0x14($s0)
    sw $zero, 0x18($s0)
    sw $v0, 0x1C($s0)
    sw $zero, 0x2C($s0)
    sh $zero, 0x30($s0)
    lhu $v1, 0x3F4($s1)
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 1f
     sh $v1, 0x32($s0)
    addiu $v0, $v1, -0x2000
    sh $v0, 0x32($s0)
1:
    lw $v1, 0x2C($s0)
    li $v0, -0x88
    sh $v0, 0x38($s0)
    li $v0, -0x60
    sh $v0, 0x3A($s0)
    addiu $v0, $s0, 0x44
    sh $zero, 0x3C($s0)
    sw $v0, 0x40($s0)
    sw $v1, 0x10($sp)
    lh $v0, 0x30($s0)
    sw $v0, 0x14($sp)
    lh $v0, 0x32($s0)
    sw $v0, 0x18($sp)
    lw $a1, 0x20($s0)
    lw $a2, 0x24($s0)
    lw $a3, 0x28($s0)
    jal XformOrbit
     addiu $a0, $sp, 0x20
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x20
    addiu $s0, $sp, 0x40
    jal XformJoin
     addu $a2, $s0, $zero
    lhu $a0, 0xDA($s1)
    jal ViewGroupSetCamera
     addu $a1, $s0, $zero
    lui $a0, %hi(TownCameraUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownCameraUpdate)
    lw $ra, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80018B90 TownCameraUpdate
# WHAT IT DOES: Turns the town's camera after the walker.
# HOW: A 32nd of a round each frame while he is that far off, and never past the two ends of the town. The sounds hear from there too.
# Entry: the task's work. Exit: nothing.
.section .text.TownCameraUpdate, "ax", @progbits
.globl TownCameraUpdate
TownCameraUpdate:
    addiu $sp, $sp, -0x80
    sw $s0, 0x68($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x78($sp)
    sw $s3, 0x74($sp)
    sw $s2, 0x70($sp)
    jal SceneMemory
     sw $s1, 0x6C($sp)
    addu $s3, $v0, $zero
    lh $v0, 0x3F4($s3)
    addu $s1, $v0, $zero
    slti $v0, $v0, 0x1001
    beql $v0, $zero, 1f
     addiu $s1, $s1, -0x2000
1:
    lh $a0, 0x32($s0)
    sll $v0, $s1, 16
    sra $s2, $v0, 16
    jal NumberSize
     subu $a0, $s2, $a0
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x100
    bne $v0, $zero, 3f
     nop
    lh $v0, 0x32($s0)
    slt $v0, $s2, $v0
    bne $v0, $zero, 2f
     addiu $v0, $s1, 0x100
    addiu $v0, $s1, -0x100
2:
    sh $v0, 0x32($s0)
3:
    lh $v1, 0x32($s0)
    slti $v0, $v1, 0x660
    bne $v0, $zero, 4f
     slti $v0, $v1, -0x65F
    j 5f
     li $v0, 0x65F
4:
    beq $v0, $zero, 6f
     li $v0, -0x65F
5:
    sh $v0, 0x32($s0)
6:
    lw $v0, 0x2C($s0)
    sw $v0, 0x10($sp)
    lh $v0, 0x30($s0)
    sw $v0, 0x14($sp)
    lh $v0, 0x32($s0)
    sw $v0, 0x18($sp)
    lw $a1, 0x20($s0)
    lw $a2, 0x24($s0)
    lw $a3, 0x28($s0)
    jal XformOrbit
     addiu $a0, $sp, 0x20
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x20
    addiu $s0, $sp, 0x40
    jal XformJoin
     addu $a2, $s0, $zero
    jal SoundAddEar
     addu $a0, $s0, $zero
    lhu $a0, 0xDA($s3)
    jal ViewGroupSetCamera
     addu $a1, $s0, $zero
    lw $ra, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80018C9C TownCameraNothing
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty.
# Entry: nothing. Exit: nothing.
.section .text.TownCameraNothing, "ax", @progbits
.globl TownCameraNothing
TownCameraNothing:
    jr $ra
     nop
