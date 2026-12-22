# The ghost that leaves one rider and goes to haunt another.

.set noreorder
.set noat
.set nomacro

# @routine 80042A6C HauntingGhostAnimate
# WHAT IT DOES: Moves the ghost's picture on, and makes it fainter and clearer.
# HOW: Goes round the list of its steps. The alpha goes between 0x40 and 0xE0 by 0x10 a frame.
# Entry: its work. Exit: nothing.
.section .text.HauntingGhostAnimate, "ax", @progbits
.globl HauntingGhostAnimate
HauntingGhostAnimate:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x3A($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x3A($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     nop
    lh $v0, 0x38($s0)
    lw $a1, 0x0($s0)
    sll $v0, $v0, 1
    lui $a2, %hi(haunting_ghost_steps+0x1)
    addu $a2, $a2, $v0
    lb $a2, %lo(haunting_ghost_steps+0x1)($a2)
    jal WorldPictureSetFrame
     addiu $a0, $s0, 0x4
    lh $v1, 0x38($s0)
    lhu $v0, 0x38($s0)
    sll $v1, $v1, 1
    lui $at, %hi(haunting_ghost_steps)
    addu $at, $at, $v1
    lbu $v1, %lo(haunting_ghost_steps)($at)
    addiu $v0, $v0, 0x1
    sh $v0, 0x38($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 15
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    sh $v1, 0x3A($s0)
    lui $at, %hi(haunting_ghost_steps)
    addu $at, $at, $v0
    lb $v0, %lo(haunting_ghost_steps)($at)
    beql $v0, $zero, 1f
     sh $zero, 0x38($s0)
1:
    lh $v0, 0x3E($s0)
    beq $v0, $zero, 2f
     li $v1, 0x40
    lbu $v0, 0x1E($s0)
    addiu $v0, $v0, -0x10
    sb $v0, 0x1E($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 4f
     nop
    lhu $v0, 0x3E($s0)
    j 3f
     addiu $v0, $v0, 0x1
2:
    lbu $v0, 0x1E($s0)
    li $v1, 0xE0
    addiu $v0, $v0, 0x10
    sb $v0, 0x1E($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 4f
     nop
    lhu $v0, 0x3E($s0)
    addiu $v0, $v0, -0x1
3:
    sh $v0, 0x3E($s0)
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80042B64 HauntingGhostInit
# WHAT IT DOES: Starts the ghost.
# HOW: Loads its sheet.
# Entry: its work. Exit: nothing.
.section .text.HauntingGhostInit, "ax", @progbits
.globl HauntingGhostInit
HauntingGhostInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(HauntingGhostFree)
    addiu $a0, $a0, %lo(HauntingGhostFree)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(HauntingGhostAppear)
    jal TaskRunStep
     addiu $a0, $a0, %lo(HauntingGhostAppear)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80042BA4 HauntingGhostAppear
# WHAT IT DOES: Waits, then lets the ghost come up.
# HOW: Counts its delay down. It starts 0x20 units over its sender, or with at_once beside the target, which counts it in ghost_count. One board makes it stay 30 frames in place of 300.
# Entry: its work. Exit: nothing.
.section .text.HauntingGhostAppear, "ax", @progbits
.globl HauntingGhostAppear
HauntingGhostAppear:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $v1, 0x3A($s0)
    addu $a1, $v0, $zero
    bne $v1, $zero, 3f
     addu $a0, $v1, $zero
    li $v0, 0x1
    sh $v0, 0x3A($s0)
    sh $zero, 0x3E($s0)
    sb $zero, 0x1E($s0)
    lw $v1, 0x44($a1)
    addu $a0, $s0, $zero
    lui $v0, 0x20                        # 0x00200000
    sw $v0, 0x30($s0)
    li $v0, 0x1
    sw $zero, 0x2C($s0)
    sw $zero, 0x34($s0)
    sh $zero, 0x38($s0)
    sb $v0, 0x42($s0)
    addiu $v1, $v1, 0xF00
    jal HauntingGhostAnimate
     sw $v1, 0x4($s0)
    lbu $v0, 0x43($s0)
    beq $v0, $zero, 2f
     nop
    lw $v1, 0x28($s0)
    lbu $v0, 0xBCF($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBCF($v1)
    lw $v0, 0x28($s0)
    lbu $v1, 0xBBB($v0)
    li $v0, 0xC
    bne $v1, $v0, 1f
     li $v0, 0x12C
    li $v0, 0x1E
1:
    sh $v0, 0x3C($s0)
    lui $a0, %hi(HauntingGhostCircle)
    addiu $a0, $a0, %lo(HauntingGhostCircle)
    lui $v0, 0x14                        # 0x00140000
    sw $v0, 0x2C($s0)
    lui $v0, 0x19                        # 0x00190000
    jal TaskRunStep
     sw $v0, 0x30($s0)
    j 4f
     nop
2:
    lui $a0, %hi(HauntingGhostRise)
    jal TaskRunStep
     addiu $a0, $a0, %lo(HauntingGhostRise)
    j 4f
     nop
3:
    lbu $v0, 0x76($a1)
    bne $v0, $zero, 4f
     addiu $v0, $a0, -0x1
    sh $v0, 0x3A($s0)
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80042C98 HauntingGhostRise
# WHAT IT DOES: Lets the ghost rise over its sender.
# HOW: A unit a frame up to 0x30 units. Its sound is heard once.
# Entry: its work. Exit: nothing.
.section .text.HauntingGhostRise, "ax", @progbits
.globl HauntingGhostRise
HauntingGhostRise:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $v0, 0x2F                        # 0x002FFFFF
    lw $v1, 0x30($s1)
    ori $v0, $v0, 0xFFFF
    lui $a0, 0x1                         # 0x00010000
    addu $v1, $v1, $a0
    slt $v0, $v0, $v1
    beq $v0, $zero, 1f
     sw $v1, 0x30($s1)
    lui $a0, %hi(HauntingGhostCrossOver)
    jal TaskSetStep
     addiu $a0, $a0, %lo(HauntingGhostCrossOver)
1:
    lw $a1, 0x24($s1)
    addiu $a0, $s1, 0x2C
    addiu $s0, $s1, 0x8
    addu $a2, $s0, $zero
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    lbu $v0, 0x42($s1)
    beq $v0, $zero, 2f
     addu $a0, $s0, $zero
    sb $zero, 0x42($s1)
    jal SoundAt
     li $a1, 0x1A
2:
    jal HauntingGhostAnimate
     addu $a0, $s1, $zero
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal FadedPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80042D54 HauntingGhostCrossOver
# WHAT IT DOES: Waits until the ghost is faint and moves it to the target.
# HOW: A boss has it farther out than a rider. From then on ghost_count counts it.
# Entry: its work. Exit: nothing.
.section .text.HauntingGhostCrossOver, "ax", @progbits
.globl HauntingGhostCrossOver
HauntingGhostCrossOver:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 4f
     addu $s0, $zero, $zero
    jal HauntingGhostAnimate
     addu $a0, $s1, $zero
    lw $a1, 0x24($s1)
    addiu $a0, $s1, 0x2C
    addiu $a2, $s1, 0x8
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    lbu $v1, 0x1E($s1)
    li $v0, 0x40
    bne $v1, $v0, 4f
     addu $s0, $zero, $zero
    lw $v0, 0x28($s1)
    lbu $v0, 0xBD9($v0)
    beq $v0, $zero, 1f
     lui $v0, 0x30                        # 0x00300000
    j 2f
     sw $v0, 0x2C($s1)
1:
    lui $v0, 0x14                        # 0x00140000
    sw $v0, 0x2C($s1)
    lui $v0, 0x19                        # 0x00190000
2:
    sw $v0, 0x30($s1)
    lw $v0, 0x28($s1)
    lbu $v1, 0xBBB($v0)
    li $v0, 0xC
    bne $v1, $v0, 3f
     li $v0, 0x12C
    li $v0, 0x1E
3:
    sh $v0, 0x3C($s1)
    lw $v0, 0x28($s1)
    lbu $v1, 0xBCF($v0)
    lui $a0, %hi(HauntingGhostCircle)
    addiu $a0, $a0, %lo(HauntingGhostCircle)
    addiu $v1, $v1, 0x1
    sb $v1, 0xBCF($v0)
    li $v0, 0x1
    jal TaskSetStep
     sb $v0, 0x42($s1)
    addu $s0, $zero, $zero
4:
    addu $a0, $s0, $zero
5:
    jal FadedPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 5b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80042E40 HauntingGhostCircle
# WHAT IT DOES: Lets the ghost circle round the target.
# HOW: Turns by 0x100 a frame. When its time is over it ends as soon as it is faint.
# Entry: its work. Exit: nothing.
.section .text.HauntingGhostCircle, "ax", @progbits
.globl HauntingGhostCircle
HauntingGhostCircle:
    addiu $sp, $sp, -0x38
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 4f
     addu $s0, $zero, $zero
    jal HauntingGhostAnimate
     addu $a0, $s1, $zero
    lhu $v0, 0x40($s1)
    addiu $a0, $s1, 0x2C
    addiu $a2, $sp, 0x10
    addiu $v0, $v0, 0x100
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal PointTurnY
     sh $v0, 0x40($s1)
    addiu $a0, $sp, 0x10
    lw $a1, 0x28($s1)
    addiu $s0, $s1, 0x8
    addu $a2, $s0, $zero
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    lbu $v0, 0x42($s1)
    beq $v0, $zero, 1f
     addu $a0, $s0, $zero
    sb $zero, 0x42($s1)
    jal SoundAt
     li $a1, 0x1A
1:
    lh $v0, 0x3C($s1)
    beq $v0, $zero, 2f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    j 3f
     sh $v0, 0x3C($s1)
2:
    lbu $v1, 0x1E($s1)
    li $v0, 0x40
    bne $v1, $v0, 4f
     addu $s0, $zero, $zero
    lw $v1, 0x28($s1)
    lbu $v0, 0xBCF($v1)
    addiu $v0, $v0, -0x1
    jal TaskEnd
     sb $v0, 0xBCF($v1)
3:
    addu $s0, $zero, $zero
4:
    addu $a0, $s0, $zero
5:
    jal FadedPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 5b
     addu $a0, $s0, $zero
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80042F2C HauntingGhostFree
# WHAT IT DOES: Gives the ghost's sheet back when it ends.
# HOW: One block.
# Entry: its work. Exit: nothing.
.section .text.HauntingGhostFree, "ax", @progbits
.globl HauntingGhostFree
HauntingGhostFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80042F58 HauntingGhostSend
# WHAT IT DOES: Sends a ghost from one rider to another.
# HOW: A task of kind 0.
# Entry: who sends it, the target, how many frames it waits. Exit: nothing.
.section .text.HauntingGhostSend, "ax", @progbits
.globl HauntingGhostSend
HauntingGhostSend:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    lui $a0, %hi(HauntingGhostInit)
    addiu $a0, $a0, %lo(HauntingGhostInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x1C($sp)
    jal TaskStart
     li $a3, 0xDC
    beq $v0, $zero, 1f
     nop
    sw $s0, 0x24($v0)
    sw $s1, 0x28($v0)
    sh $s2, 0x3A($v0)
    sb $zero, 0x43($v0)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80042FC0 HauntingGhostSetOn
# WHAT IT DOES: Sets a ghost on a rider that nobody sent.
# HOW: A task of kind 0 that is at the target at once.
# Entry: the target. Exit: its work, or NULL.
.section .text.HauntingGhostSetOn, "ax", @progbits
.globl HauntingGhostSetOn
HauntingGhostSetOn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(HauntingGhostInit)
    addiu $a0, $a0, %lo(HauntingGhostInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xDC
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     li $v0, 0x1
    sw $s0, 0x24($v1)
    sw $s0, 0x28($v1)
    sh $zero, 0x3A($v1)
    sb $v0, 0x43($v1)
1:
    addu $v0, $v1, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
