# What is seen of a hit on a rider: the models that stay on the rider or over
# the head, the burst that ends them, the boom of a blast, and the weight that
# comes down on a rider from above.

.set noreorder
.set noat
.set nomacro

# @routine 80041570 LyingModelInit
# WHAT IT DOES: Starts the model that lies on a rider while hurt_flags has 0x20.
# HOW: Loads it and turns it by 0x800.
# Entry: its work. Exit: nothing.
.section .text.LyingModelInit, "ax", @progbits
.globl LyingModelInit
LyingModelInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $s0, $zero
    jal TurnX
     li $a1, 0x800
    lui $v0, %hi(lying_model_lists)
    addiu $v0, $v0, %lo(lying_model_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    lui $a0, %hi(LyingModelFree)
    addiu $a0, $a0, %lo(LyingModelFree)
    sw $v0, 0x28($s0)
    li $v0, 0x2000
    sw $v0, 0x40($s0)
    li $v0, 0x1
    sw $zero, 0x2C($s0)
    jal TaskSetEnd
     sw $v0, 0x44($s0)
    lui $a0, %hi(LyingModelFollow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(LyingModelFollow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800415E8 LyingModelFollow
# WHAT IT DOES: Keeps that model on the rider.
# HOW: It follows a place of the rider's figure, and goes on with LyingModelShrink once the state is over. Its sound is heard once.
# Entry: its work. Exit: nothing.
.section .text.LyingModelFollow, "ax", @progbits
.globl LyingModelFollow
LyingModelFollow:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x3C($s1)
    lw $v1, 0x3C($s1)
    lw $v0, 0x1F0($v0)
    sw $v0, 0x14($s1)
    lw $v0, 0x1F4($v1)
    lw $v1, 0x3C($s1)
    sw $v0, 0x18($s1)
    lw $v0, 0x1F8($v1)
    lw $v1, 0x3C($s1)
    sw $v0, 0x1C($s1)
    lw $v0, 0xB88($v1)
    andi $v0, $v0, 0x20
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(LyingModelShrink)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LyingModelShrink)
1:
    lw $v0, 0x44($s1)
    beq $v0, $zero, 2f
     addiu $a0, $s1, 0x14
    sw $zero, 0x44($s1)
    jal SoundAt
     li $a1, 0xE
2:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004168C LyingModelShrink
# WHAT IT DOES: Lets that model shrink into the ground.
# HOW: Only its height shrinks, by 0x200 a frame, while it sinks a unit; at 0x200 it ends.
# Entry: its work. Exit: nothing.
.section .text.LyingModelShrink, "ax", @progbits
.globl LyingModelShrink
LyingModelShrink:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lw $v0, 0x40($s1)
    addiu $v0, $v0, -0x200
    sw $v0, 0x40($s1)
1:
    lw $v1, 0x40($s1)
    li $v0, 0x200
    bne $v1, $v0, 2f
     nop
    jal TaskEnd
     nop
2:
    lw $v0, 0x40($s1)
    lw $v1, 0x18($s1)
    addu $s0, $zero, $zero
    subu $v0, $zero, $v0
    sh $v0, 0xE($s1)
    lui $v0, 0xFFFF                      # 0xFFFF0000
    addu $v1, $v1, $v0
    sw $v1, 0x18($s1)
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80041724 LyingModelFree
# WHAT IT DOES: Gives the files of that model back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.LyingModelFree, "ax", @progbits
.globl LyingModelFree
LyingModelFree:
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

# @routine 8004175C LyingModelMake
# WHAT IT DOES: Makes the model that lies on a rider while hurt_flags has 0x20.
# HOW: A task of kind 0.
# Entry: the rider. Exit: its work, or NULL.
.section .text.LyingModelMake, "ax", @progbits
.globl LyingModelMake
LyingModelMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(LyingModelInit)
    addiu $a0, $a0, %lo(LyingModelInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    bnel $v0, $zero, 1f
     sw $s0, 0x3C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004179C EnclosingModelInit
# WHAT IT DOES: Starts the model a rider is shut into while hurt_flags has 0x40.
# HOW: Loads it; it grows from 0x400, with its sound.
# Entry: its work. Exit: nothing.
.section .text.EnclosingModelInit, "ax", @progbits
.globl EnclosingModelInit
EnclosingModelInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(enclosing_model_lists)
    addiu $v0, $v0, %lo(enclosing_model_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    lw $a0, 0x3C($s0)
    sw $v0, 0x28($s0)
    li $v0, 0x400
    li $a1, 0x13
    sw $zero, 0x2C($s0)
    sw $v0, 0x40($s0)
    jal SoundAt
     addiu $a0, $a0, 0x434
    lui $a0, %hi(EnclosingModelFree)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(EnclosingModelFree)
    lui $a0, %hi(EnclosingModelHold)
    jal TaskRunStep
     addiu $a0, $a0, %lo(EnclosingModelHold)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041810 EnclosingModelHold
# WHAT IT DOES: Keeps a rider shut into that model.
# HOW: When the state is over it bursts and ends. Else it grows to full size and pushes what comes near; shell_touched tells when it touched something. Its three passes go to each view by themselves, and each looks for the rider's place only when it is drawn.
# Entry: its work. Exit: nothing.
.section .text.EnclosingModelHold, "ax", @progbits
.globl EnclosingModelHold
EnclosingModelHold:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s0, 0x20($sp)
    lw $v1, 0x3C($s1)
    lw $v0, 0xB88($v1)
    andi $v0, $v0, 0x40
    bne $v0, $zero, 1f
     li $v0, 0x2000
    lw $v0, 0x434($v1)
    sw $v0, 0x10($sp)
    lw $v0, 0x3C($s1)
    lw $v0, 0x438($v0)
    lui $v1, 0x10                        # 0x00100000
    addu $v0, $v0, $v1
    sw $v0, 0x14($sp)
    lw $v0, 0x3C($s1)
    lw $v0, 0x43C($v0)
    addiu $a0, $sp, 0x10
    jal BurstMakeBright
     sw $v0, 0x18($sp)
    jal TaskEnd
     nop
    j 8f
     nop
1:
    lw $v1, 0x40($s1)
    beq $v1, $v0, 2f
     li $a2, 0x20
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    addiu $v0, $v1, 0x400
    jal memcpy
     sw $v0, 0x40($s1)
    lh $a1, 0x42($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
2:
    lw $v0, 0x3C($s1)
    lw $v0, 0x434($v0)
    sw $v0, 0x10($sp)
    lw $v0, 0x3C($s1)
    lw $v1, 0x438($v0)
    sw $v1, 0x14($sp)
    lw $v0, 0x3C($s1)
    lw $a0, 0x43C($v0)
    lui $v0, 0xFFFE                      # 0xFFFE0000
    addu $v1, $v1, $v0
    sw $v1, 0x14($sp)
    sw $a0, 0x18($sp)
    lw $v0, 0x3C($s1)
    lui $a1, 0x18                        # 0x00180000
    lbu $a3, 0xBB8($v0)
    lui $a2, 0x32                        # 0x00320000
    jal TouchPushByPost
     addiu $a0, $sp, 0x10
    beql $v0, $zero, 3f
     sw $zero, 0x30($s1)
    lw $v1, 0x3C($s1)
    lbu $v0, 0xBCE($v1)
    ori $v0, $v0, 0x1
    sb $v0, 0xBCE($v1)
    sw $zero, 0x30($s1)
3:
    addu $s0, $zero, $zero
4:
    lw $v0, 0x20($s1)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 5f
     andi $a0, $s0, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(EnclosingModelDrawSolid)
    addiu $a2, $a2, %lo(EnclosingModelDrawSolid)
    jal DrawAdd
     addu $a3, $s1, $zero
5:
    lw $v0, 0x20($s1)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 6f
     andi $a0, $s0, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(EnclosingModelDrawClear)
    addiu $a2, $a2, %lo(EnclosingModelDrawClear)
    jal DrawAdd
     addu $a3, $s1, $zero
6:
    lw $v0, 0x20($s1)
    lw $v0, 0xC($v0)
    beql $v0, $zero, 7f
     addiu $s0, $s0, 0x1
    andi $a0, $s0, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(EnclosingModelDrawOverlay)
    addiu $a2, $a2, %lo(EnclosingModelDrawOverlay)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
7:
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     nop
8:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800419AC EnclosingModelFree
# WHAT IT DOES: Gives the files of that model back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.EnclosingModelFree, "ax", @progbits
.globl EnclosingModelFree
EnclosingModelFree:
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

# @routine 800419E4 EnclosingModelMake
# WHAT IT DOES: Makes the model a rider is shut into while hurt_flags has 0x40.
# HOW: A task of kind 0.
# Entry: the rider. Exit: nothing.
.section .text.EnclosingModelMake, "ax", @progbits
.globl EnclosingModelMake
EnclosingModelMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(EnclosingModelInit)
    addiu $a0, $a0, %lo(EnclosingModelInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x63
    bnel $v0, $zero, 1f
     sw $s0, 0x3C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041A24 EnclosingModelDrawSolid
# WHAT IT DOES: Draws the solid pass of the model a rider is shut into.
# HOW: Puts it where the rider stands by now.
# Entry: its work. Exit: nothing.
.section .text.EnclosingModelDrawSolid, "ax", @progbits
.globl EnclosingModelDrawSolid
EnclosingModelDrawSolid:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v0, 0x3C($a0)
    lw $v1, 0x3C($a0)
    lw $v0, 0x434($v0)
    sw $v0, 0x14($a0)
    lw $v0, 0x438($v1)
    lw $v1, 0x3C($a0)
    sw $v0, 0x18($a0)
    lw $v0, 0x43C($v1)
    jal ModelDrawFirst
     sw $v0, 0x1C($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041A60 EnclosingModelDrawClear
# WHAT IT DOES: Draws the clear pass of the model a rider is shut into.
# HOW: Puts it where the rider stands by now.
# Entry: its work. Exit: nothing.
.section .text.EnclosingModelDrawClear, "ax", @progbits
.globl EnclosingModelDrawClear
EnclosingModelDrawClear:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v0, 0x3C($a0)
    lw $v1, 0x3C($a0)
    lw $v0, 0x434($v0)
    sw $v0, 0x14($a0)
    lw $v0, 0x438($v1)
    lw $v1, 0x3C($a0)
    sw $v0, 0x18($a0)
    lw $v0, 0x43C($v1)
    jal ModelDrawSecond
     sw $v0, 0x1C($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041A9C EnclosingModelDrawOverlay
# WHAT IT DOES: Draws the overlay pass of the model a rider is shut into.
# HOW: Puts it where the rider stands by now.
# Entry: its work. Exit: nothing.
.section .text.EnclosingModelDrawOverlay, "ax", @progbits
.globl EnclosingModelDrawOverlay
EnclosingModelDrawOverlay:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v0, 0x3C($a0)
    lw $v1, 0x3C($a0)
    lw $v0, 0x434($v0)
    sw $v0, 0x14($a0)
    lw $v0, 0x438($v1)
    lw $v1, 0x3C($a0)
    sw $v0, 0x18($a0)
    lw $v0, 0x43C($v1)
    jal ModelDrawThird
     sw $v0, 0x1C($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041AD8 BurstInit
# WHAT IT DOES: Starts a burst.
# HOW: Loads its sheet.
# Entry: its work. Exit: nothing.
.section .text.BurstInit, "ax", @progbits
.globl BurstInit
BurstInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(BurstFree)
    addiu $a0, $a0, %lo(BurstFree)
    jal TaskSetEnd
     sw $v0, 0xD8($s0)
    lui $a0, %hi(BurstSetFlying)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BurstSetFlying)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041B18 BurstSetFlying
# WHAT IT DOES: Sets the six pieces of a burst flying.
# HOW: Each takes its first step along its own way. The pieces that are no smoke let a little through.
# Entry: its work. Exit: nothing.
.section .text.BurstSetFlying, "ax", @progbits
.globl BurstSetFlying
BurstSetFlying:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s5, 0x24($sp)
    lui $s5, %hi(burst_piece_corners)
    addiu $s5, $s5, %lo(burst_piece_corners)
    sw $s0, 0x10($sp)
    addu $s0, $s4, $zero
    sw $s3, 0x1C($sp)
    lui $s3, %hi(burst_piece_speeds+0x4)
    addiu $s3, $s3, %lo(burst_piece_speeds+0x4)
    sw $s2, 0x18($sp)
    addu $s2, $zero, $zero
    sw $ra, 0x28($sp)
1:
    lw $a1, 0xD8($s4)
    lb $a2, 0xDC($s4)
    jal WorldPictureSetFrame
     addu $a0, $s0, $zero
    lw $v0, 0x0($s3)
    sw $v0, 0x20($s0)
    lw $v0, 0x4($s0)
    lui $v1, %hi(burst_piece_speeds)
    addu $v1, $v1, $s2
    lw $v1, %lo(burst_piece_speeds)($v1)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s0)
    lw $v0, 0x8($s0)
    lw $v1, 0x0($s3)
    addiu $s1, $s1, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x8($s0)
    lw $v0, 0xC($s0)
    lui $v1, %hi(burst_piece_speeds+0x8)
    addu $v1, $v1, $s2
    lw $v1, %lo(burst_piece_speeds+0x8)($v1)
    addiu $s3, $s3, 0xC
    addiu $s2, $s2, 0xC
    sw $s5, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0xC($s0)
    slti $v0, $s1, 0x6
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x24
    lb $v1, 0xDC($s4)
    li $v0, 0x2F
    beq $v1, $v0, 3f
     li $v1, 0xC0
    li $s1, 0x5
    addiu $v0, $s4, 0xB4
2:
    sb $v1, 0x1A($v0)
    addiu $s1, $s1, -0x1
    bgez $s1, 2b
     addiu $v0, $v0, -0x24
3:
    lui $a0, %hi(BurstRun)
    addiu $a0, $a0, %lo(BurstRun)
    jal TaskRunStep
     sb $zero, 0xDD($s4)
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80041C28 BurstRun
# WHAT IT DOES: Moves the pieces of a burst and draws them.
# HOW: They fall faster and faster. Every fourth frame all take the next picture; after 16 frames the burst ends.
# Entry: its work. Exit: nothing.
.section .text.BurstRun, "ax", @progbits
.globl BurstRun
BurstRun:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 4f
     lui $t0, 0xFFFF                      # 0xFFFF0000
    addu $s2, $zero, $zero
    addu $a3, $zero, $zero
    addu $a2, $s3, $zero
1:
    lw $v0, 0x4($a2)
    lw $v1, 0x8($a2)
    lw $a1, 0x20($a2)
    lui $a0, %hi(burst_piece_speeds)
    addu $a0, $a0, $a3
    lw $a0, %lo(burst_piece_speeds)($a0)
    addu $v1, $v1, $a1
    sw $v1, 0x8($a2)
    lw $v1, 0xC($a2)
    addiu $s2, $s2, 0x1
    addu $v0, $v0, $a0
    sw $v0, 0x4($a2)
    lw $v0, 0x20($a2)
    lui $a0, %hi(burst_piece_speeds+0x8)
    addu $a0, $a0, $a3
    lw $a0, %lo(burst_piece_speeds+0x8)($a0)
    addiu $a3, $a3, 0xC
    addu $v0, $v0, $t0
    addu $v1, $v1, $a0
    sw $v0, 0x20($a2)
    sw $v1, 0xC($a2)
    slti $v0, $s2, 0x6
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x24
    lbu $a2, 0xDD($s3)
    andi $v0, $a2, 0x3
    bne $v0, $zero, 3f
     addu $a0, $s3, $zero
    lw $a1, 0xD8($s3)
    li $s2, 0x1
    lb $v0, 0xDC($s3)
    sll $a2, $a2, 24
    sra $a2, $a2, 26
    jal WorldPictureSetFrame
     addu $a2, $v0, $a2
    addiu $v1, $s3, 0x24
2:
    lw $v0, 0x10($s3)
    sw $v0, 0x10($v1)
    lw $v0, 0x14($s3)
    sw $v0, 0x14($v1)
    lbu $v0, 0x18($s3)
    sb $v0, 0x18($v1)
    lbu $v0, 0x19($s3)
    addiu $s2, $s2, 0x1
    sb $v0, 0x19($v1)
    slti $v0, $s2, 0x6
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x24
3:
    lbu $v0, 0xDD($s3)
    li $v1, 0x10
    addiu $v0, $v0, 0x1
    sb $v0, 0xDD($s3)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    bne $v0, $v1, 4f
     nop
    jal TaskEnd
     nop
4:
    lb $v1, 0xDC($s3)
    li $v0, 0x2F
    beq $v1, $v0, 7f
     addu $s2, $zero, $zero
    addu $s0, $zero, $zero
5:
    addu $s1, $s3, $zero
6:
    addu $a0, $s2, $zero
    jal FadedPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x6
    bne $v0, $zero, 6b
     addiu $s1, $s1, 0x24
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 5b
     addu $s0, $zero, $zero
    j 10f
     nop
7:
    addu $s0, $zero, $zero
8:
    addu $s1, $s3, $zero
9:
    addu $a0, $s2, $zero
    jal WorldPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x6
    bne $v0, $zero, 9b
     addiu $s1, $s1, 0x24
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 8b
     addu $s0, $zero, $zero
10:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80041DE4 BurstFree
# WHAT IT DOES: Gives a burst's sheet back when it ends.
# HOW: One block.
# Entry: its work. Exit: nothing.
.section .text.BurstFree, "ax", @progbits
.globl BurstFree
BurstFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0xD8($s0)
    sw $v0, 0xD8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041E10 BurstMakeBright
# WHAT IT DOES: Makes a burst of the pictures from 0x2B on.
# HOW: All six pieces start at one place, with a sound there.
# Entry: the place. Exit: nothing.
.section .text.BurstMakeBright, "ax", @progbits
.globl BurstMakeBright
BurstMakeBright:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    lui $a0, %hi(BurstInit)
    addiu $a0, $a0, %lo(BurstInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    li $a3, 0xE7
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s2, $v0, $zero
    beq $s2, $zero, 2f
     addu $s1, $zero, $zero
    addu $s0, $s2, $zero
1:
    addiu $a0, $s0, 0x4
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x6
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x24
    li $v0, 0x2B
    sb $v0, 0xDC($s2)
    addu $a0, $s3, $zero
    jal SoundAt
     li $a1, 0x16
2:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80041EA4 BurstMakeSmoke
# WHAT IT DOES: Makes a burst of smoke.
# HOW: All six pieces start at one place, with a sound there.
# Entry: the place. Exit: nothing.
.section .text.BurstMakeSmoke, "ax", @progbits
.globl BurstMakeSmoke
BurstMakeSmoke:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    lui $a0, %hi(BurstInit)
    addiu $a0, $a0, %lo(BurstInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    li $a3, 0xE7
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s2, $v0, $zero
    beq $s2, $zero, 2f
     addu $s1, $zero, $zero
    addu $s0, $s2, $zero
1:
    addiu $a0, $s0, 0x4
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x6
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x24
    li $v0, 0x2F
    sb $v0, 0xDC($s2)
    addu $a0, $s3, $zero
    jal SoundAt
     li $a1, 0xE
2:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80041F38 HeldModelInit
# WHAT IT DOES: Starts the model a rider wears while hurt_flags has 0x80.
# HOW: Loads it; it is held turned by 0xF800.
# Entry: its work. Exit: nothing.
.section .text.HeldModelInit, "ax", @progbits
.globl HeldModelInit
HeldModelInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(held_model_lists)
    addiu $v0, $v0, %lo(held_model_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    addiu $a0, $s0, 0x40
    ori $a1, $zero, 0xF800
    sw $v0, 0x28($s0)
    jal TurnY
     sw $zero, 0x2C($s0)
    lui $a0, %hi(HeldModelFree)
    addiu $a0, $a0, %lo(HeldModelFree)
    li $v0, 0x1
    sw $zero, 0x54($s0)
    sw $zero, 0x58($s0)
    sw $zero, 0x5C($s0)
    jal TaskSetEnd
     sw $v0, 0x60($s0)
    lui $a0, %hi(HeldModelFollow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(HeldModelFollow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80041FB4 HeldModelFollow
# WHAT IT DOES: Keeps that model on the rider's figure.
# HOW: Follows a part of the figure. When the state is over it goes up in smoke and ends. Its sound is heard once.
# Entry: its work. Exit: nothing.
.section .text.HeldModelFollow, "ax", @progbits
.globl HeldModelFollow
HeldModelFollow:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s0, 0x20($sp)
    lw $a1, 0x3C($s1)
    addiu $a0, $s1, 0x40
    addu $a2, $s1, $zero
    jal XformJoin
     addiu $a1, $a1, 0x3F8
    lw $v1, 0x3C($s1)
    lw $v0, 0xB88($v1)
    andi $v0, $v0, 0x80
    bne $v0, $zero, 1f
     addiu $a0, $sp, 0x10
    lw $v0, 0x434($v1)
    sw $v0, 0x10($sp)
    lw $v0, 0x3C($s1)
    lw $v0, 0x438($v0)
    lui $v1, 0x10                        # 0x00100000
    addu $v0, $v0, $v1
    sw $v0, 0x14($sp)
    lw $v0, 0x3C($s1)
    lw $v0, 0x43C($v0)
    jal BurstMakeSmoke
     sw $v0, 0x18($sp)
    jal TaskEnd
     nop
1:
    lw $v0, 0x60($s1)
    beq $v0, $zero, 2f
     addiu $a0, $s1, 0x14
    sw $zero, 0x60($s1)
    jal SoundAt
     li $a1, 0x12
2:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80042070 HeldModelFree
# WHAT IT DOES: Gives the files of that model back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.HeldModelFree, "ax", @progbits
.globl HeldModelFree
HeldModelFree:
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

# @routine 800420A8 HeldModelMake
# WHAT IT DOES: Makes the model a rider wears while hurt_flags has 0x80.
# HOW: A task of kind 0.
# Entry: the rider. Exit: its work, or NULL.
.section .text.HeldModelMake, "ax", @progbits
.globl HeldModelMake
HeldModelMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(HeldModelInit)
    addiu $a0, $a0, %lo(HeldModelInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    bnel $v0, $zero, 1f
     sw $s0, 0x3C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800420E8 BlastBoomInit
# WHAT IT DOES: Starts the boom of a blast.
# HOW: Loads it; it starts from nothing, with its sound.
# Entry: its work. Exit: nothing.
.section .text.BlastBoomInit, "ax", @progbits
.globl BlastBoomInit
BlastBoomInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(blast_boom_lists)
    addiu $v0, $v0, %lo(blast_boom_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    addiu $a0, $s0, 0x14
    sw $v0, 0x28($s0)
    li $v0, 0xFF
    li $a1, 0x14
    sw $zero, 0x2C($s0)
    sh $zero, 0x40($s0)
    sh $zero, 0x42($s0)
    jal SoundAt
     sh $v0, 0x44($s0)
    lui $a0, %hi(BlastBoomFree)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(BlastBoomFree)
    lui $a0, %hi(BlastBoomGrow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BlastBoomGrow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80042160 BlastBoomGrow
# WHAT IT DOES: Lets the boom grow and hits who is in it.
# HOW: It goes a quarter of the way to 0x4000 each frame and turns. All riders within its size but the owner are hit. At 0x3C00 it fades.
# Entry: its work. Exit: nothing.
.section .text.BlastBoomGrow, "ax", @progbits
.globl BlastBoomGrow
BlastBoomGrow:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     li $v0, 0x4000
    lh $v1, 0x40($s1)
    subu $v0, $v0, $v1
    bltzl $v0, 1f
     addiu $v0, $v0, 0x3
1:
    sra $v0, $v0, 2
    addu $v0, $v1, $v0
    sh $v0, 0x40($s1)
2:
    lh $v0, 0x40($s1)
    bne $v0, $zero, 3f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x1000
    sh $v0, 0x40($s1)
3:
    lhu $v0, 0x42($s1)
    addu $a0, $s1, $zero
    addiu $v0, $v0, 0x300
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x42($s1)
    lh $a1, 0x40($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lh $v0, 0x40($s1)
    addiu $a0, $s1, 0x14
    lh $a1, 0x46($s1)
    sll $a2, $v0, 4
    subu $a2, $a2, $v0
    jal TouchBurst
     sll $a2, $a2, 4
    lhu $v0, 0x44($s1)
    addu $s0, $zero, $zero
    sb $v0, 0x3B($s1)
    addu $a0, $s0, $zero
4:
    jal FadedModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lh $v0, 0x40($s1)
    slti $v0, $v0, 0x3C00
    bne $v0, $zero, 5f
     nop
    lui $a0, %hi(BlastBoomFade)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BlastBoomFade)
5:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80042254 BlastBoomFade
# WHAT IT DOES: Lets the boom fade.
# HOW: Its alpha goes down by 0x18 a frame; below that it ends.
# Entry: its work. Exit: nothing.
.section .text.BlastBoomFade, "ax", @progbits
.globl BlastBoomFade
BlastBoomFade:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x44($s1)
    addiu $v0, $v0, -0x18
    sh $v0, 0x44($s1)
1:
    lh $v0, 0x44($s1)
    slti $v0, $v0, 0x18
    beq $v0, $zero, 2f
     addu $a0, $s1, $zero
    jal TaskEnd
     nop
    j 4f
     nop
2:
    lhu $v0, 0x42($s1)
    addiu $v0, $v0, 0x300
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x42($s1)
    lh $a1, 0x40($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lhu $v0, 0x44($s1)
    addu $s0, $zero, $zero
    sb $v0, 0x3B($s1)
    addu $a0, $s0, $zero
3:
    jal FadedModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
4:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80042308 BlastBoomFree
# WHAT IT DOES: Gives the files of the boom back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.BlastBoomFree, "ax", @progbits
.globl BlastBoomFree
BlastBoomFree:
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

# @routine 80042340 BlastBoomMakeForAll
# WHAT IT DOES: Makes a boom that hits everybody.
# HOW: A task of kind 0.
# Entry: the place. Exit: its work, or NULL.
.section .text.BlastBoomMakeForAll, "ax", @progbits
.globl BlastBoomMakeForAll
BlastBoomMakeForAll:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(BlastBoomInit)
    addiu $a0, $a0, %lo(BlastBoomInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0xC8
    sw $ra, 0x18($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x14
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    li $v0, -0x1
    sh $v0, 0x46($s0)
1:
    addu $v0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800423A4 BlastBoomMakeForOwner
# WHAT IT DOES: Makes a boom that spares its owner.
# HOW: A task of kind 0.
# Entry: the place, the owner. Exit: its work, or NULL.
.section .text.BlastBoomMakeForOwner, "ax", @progbits
.globl BlastBoomMakeForOwner
BlastBoomMakeForOwner:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    lui $a0, %hi(BlastBoomInit)
    addiu $a0, $a0, %lo(BlastBoomInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0xC8
    sw $ra, 0x1C($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x14
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    sh $s2, 0x46($s0)
1:
    addu $v0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80042410 WhirlingModelInit
# WHAT IT DOES: Starts the model that whirls about a rider while hurt_flags has 0x400.
# HOW: Loads it; it grows from 0x200.
# Entry: its work. Exit: nothing.
.section .text.WhirlingModelInit, "ax", @progbits
.globl WhirlingModelInit
WhirlingModelInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(whirling_model_lists)
    addiu $v0, $v0, %lo(whirling_model_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    lui $a0, %hi(WhirlingModelFree)
    addiu $a0, $a0, %lo(WhirlingModelFree)
    sw $v0, 0x28($s0)
    li $v0, 0x200
    sw $v0, 0x40($s0)
    li $v0, 0x1
    sw $zero, 0x2C($s0)
    jal TaskSetEnd
     sh $v0, 0x46($s0)
    lui $a0, %hi(WhirlingModelFollow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(WhirlingModelFollow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004247C WhirlingModelFollow
# WHAT IT DOES: Keeps that model about the rider.
# HOW: It grows to full size and turns by 0x300 a frame, its middle 20 units under the rider's. Its sound is heard once.
# Entry: its work. Exit: nothing.
.section .text.WhirlingModelFollow, "ax", @progbits
.globl WhirlingModelFollow
WhirlingModelFollow:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     li $v0, 0x2000
    lw $v1, 0x40($s1)
    beq $v1, $v0, 1f
     addiu $v0, $v1, 0x200
    sw $v0, 0x40($s1)
1:
    lhu $v0, 0x44($s1)
    addu $a0, $s1, $zero
    addiu $v0, $v0, 0x300
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x44($s1)
    lh $a1, 0x42($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lw $a1, 0x3C($s1)
    addiu $s0, $s1, 0x14
    addu $a0, $s0, $zero
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x434
    lw $v0, 0x18($s1)
    lh $a0, 0x46($s1)
    lui $v1, 0xFFEC                      # 0xFFEC0000
    addu $v0, $v0, $v1
    beq $a0, $zero, 2f
     sw $v0, 0x18($s1)
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0x15
    sh $zero, 0x46($s1)
2:
    lw $v0, 0x3C($s1)
    lw $v0, 0xB88($v0)
    andi $v0, $v0, 0x400
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $a0, %hi(WhirlingModelShrink)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WhirlingModelShrink)
3:
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004256C WhirlingModelShrink
# WHAT IT DOES: Lets that model shrink away.
# HOW: By 0x200 a frame, turning slower; at 0x200 it ends.
# Entry: its work. Exit: nothing.
.section .text.WhirlingModelShrink, "ax", @progbits
.globl WhirlingModelShrink
WhirlingModelShrink:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lw $v0, 0x40($s1)
    addiu $v0, $v0, -0x200
    sw $v0, 0x40($s1)
1:
    lw $v1, 0x40($s1)
    li $v0, 0x200
    bne $v1, $v0, 2f
     nop
    jal TaskEnd
     nop
2:
    lhu $v0, 0x44($s1)
    addu $a0, $s1, $zero
    addiu $v0, $v0, 0x12C
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x44($s1)
    lh $a1, 0x42($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lw $a1, 0x3C($s1)
    addiu $a0, $s1, 0x14
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x434
    lw $v0, 0x18($s1)
    addu $s0, $zero, $zero
    lui $v1, 0xFFEC                      # 0xFFEC0000
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80042638 WhirlingModelFree
# WHAT IT DOES: Gives the files of that model back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.WhirlingModelFree, "ax", @progbits
.globl WhirlingModelFree
WhirlingModelFree:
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

# @routine 80042670 WhirlingModelMake
# WHAT IT DOES: Makes the model that whirls about a rider while hurt_flags has 0x400.
# HOW: A task of kind 0.
# Entry: the rider. Exit: its work, or NULL.
.section .text.WhirlingModelMake, "ax", @progbits
.globl WhirlingModelMake
WhirlingModelMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(WhirlingModelInit)
    addiu $a0, $a0, %lo(WhirlingModelInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    bnel $v0, $zero, 1f
     sw $s0, 0x3C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800426B0 FallingWeightInit
# WHAT IT DOES: Starts the weight that comes down on a rider.
# HOW: Waits for its delay, then loads the model.
# Entry: its work. Exit: nothing.
.section .text.FallingWeightInit, "ax", @progbits
.globl FallingWeightInit
FallingWeightInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x44($s0)
    bne $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    jal SceneMemory
     nop
    lui $v0, %hi(falling_weight_lists)
    addiu $v0, $v0, %lo(falling_weight_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    lui $a0, %hi(FallingWeightFree)
    addiu $a0, $a0, %lo(FallingWeightFree)
    sw $v0, 0x28($s0)
    li $v0, 0x400
    sw $v0, 0x48($s0)
    lui $v0, 0x10                        # 0x00100000
    sw $zero, 0x2C($s0)
    sw $v0, 0x4C($s0)
    jal TaskSetEnd
     sw $zero, 0x50($s0)
    lui $a0, %hi(FallingWeightRise)
    jal TaskRunStep
     addiu $a0, $a0, %lo(FallingWeightRise)
    j 2f
     nop
1:
    sw $v0, 0x44($s0)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004273C FallingWeightRise
# WHAT IT DOES: Lets the weight go up from the rider who sent it.
# HOW: It grows to full size and rises faster and faster; 0x50 units up it goes over to the target.
# Entry: its work. Exit: nothing.
.section .text.FallingWeightRise, "ax", @progbits
.globl FallingWeightRise
FallingWeightRise:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $a0, $s1, $zero
    lw $v1, 0x48($s1)
    li $v0, 0x2000
    beq $v1, $v0, 1f
     addiu $v0, $v1, 0x400
    sw $v0, 0x48($s1)
1:
    lw $v0, 0x50($s1)
    lw $a0, 0x4C($s1)
    lui $v1, 0x2                         # 0x00020000
    addu $v0, $v0, $v1
    addu $a0, $a0, $v0
    sw $v0, 0x50($s1)
    lui $v0, 0x50                        # 0x00500000
    slt $v0, $v0, $a0
    beq $v0, $zero, 2f
     sw $a0, 0x4C($s1)
    lui $a0, %hi(FallingWeightDrop)
    jal TaskSetStep
     addiu $a0, $a0, %lo(FallingWeightDrop)
2:
    addu $a0, $s1, $zero
3:
    jal TurnX
     addu $a1, $zero, $zero
    lh $a1, 0x4A($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lw $a1, 0x3C($s1)
    addiu $a0, $s1, 0x14
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x434
    lw $v0, 0x18($s1)
    lw $v1, 0x4C($s1)
    addu $s0, $zero, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80042820 FallingWeightDrop
# WHAT IT DOES: Lets the weight fall on the target.
# HOW: The target is marked by warnings all the time. At exactly 0x22 units over the ground it is hit, with the sound; one unit over it the weight jumps off.
# Entry: its work. Exit: nothing.
.section .text.FallingWeightDrop, "ax", @progbits
.globl FallingWeightDrop
FallingWeightDrop:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     nop
    lw $v1, 0x40($s1)
    lbu $v0, 0xBDE($v1)
    ori $v0, $v0, 0x4
    sb $v0, 0xBDE($v1)
    lw $v0, 0x50($s1)
    lw $a0, 0x4C($s1)
    lui $v1, 0xFFFE                      # 0xFFFE0000
    addu $v0, $v0, $v1
    addu $a0, $a0, $v0
    sw $v0, 0x50($s1)
    lui $v0, 0x22                        # 0x00220000
    bne $a0, $v0, 1f
     sw $a0, 0x4C($s1)
    lw $a0, 0x40($s1)
    jal HitAskByBoss
     nop
    addiu $a0, $s1, 0x14
    jal SoundAt
     li $a1, 0x19
1:
    lw $v1, 0x4C($s1)
    lui $v0, 0x1                         # 0x00010000
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     lui $v0, 0x5                         # 0x00050000
    lui $a0, %hi(FallingWeightBounceOff)
    addiu $a0, $a0, %lo(FallingWeightBounceOff)
    jal TaskSetStep
     sw $v0, 0x50($s1)
2:
    lw $a1, 0x40($s1)
    addiu $a0, $s1, 0x14
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x434
    lw $v0, 0x18($s1)
    lw $v1, 0x4C($s1)
    addu $s0, $zero, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004290C FallingWeightBounceOff
# WHAT IT DOES: Lets the weight bounce off and fall through the ground.
# HOW: It goes aside by two units a frame and ends 16 units under the place it hit.
# Entry: its work. Exit: nothing.
.section .text.FallingWeightBounceOff, "ax", @progbits
.globl FallingWeightBounceOff
FallingWeightBounceOff:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
    lw $v0, 0x50($s1)
    lw $a0, 0x4C($s1)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    addu $a0, $a0, $v0
    sw $v0, 0x50($s1)
    lui $v0, 0xFFF0                      # 0xFFF00000
    sw $a0, 0x4C($s1)
    slt $a0, $a0, $v0
    beq $a0, $zero, 1f
     nop
    lw $v0, 0x50($s1)
    bgez $v0, 1f
     nop
    jal TaskEnd
     nop
1:
    lw $v1, 0x14($s1)
    lw $a0, 0x18($s1)
    lw $a1, 0x50($s1)
    lui $v0, 0x2                         # 0x00020000
    addu $v1, $v1, $v0
    addu $a0, $a0, $a1
    sw $v1, 0x14($s1)
    sw $a0, 0x18($s1)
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
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800429C4 FallingWeightFree
# WHAT IT DOES: Gives the files of the weight back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.FallingWeightFree, "ax", @progbits
.globl FallingWeightFree
FallingWeightFree:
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

# @routine 800429FC FallingWeightMake
# WHAT IT DOES: Makes the weight that comes down on a rider.
# HOW: A task of kind 0.
# Entry: who sends it, the target, how many frames it waits. Exit: its work, or NULL.
.section .text.FallingWeightMake, "ax", @progbits
.globl FallingWeightMake
FallingWeightMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    lui $a0, %hi(FallingWeightInit)
    addiu $a0, $a0, %lo(FallingWeightInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x1C($sp)
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     sll $v0, $s2, 16
    sra $v0, $v0, 16
    sw $s0, 0x3C($v1)
    sw $s1, 0x40($v1)
    sw $v0, 0x44($v1)
1:
    addu $v0, $v1, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
