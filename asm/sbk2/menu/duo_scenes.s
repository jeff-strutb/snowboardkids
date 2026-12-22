# The scenes the two riders in the menu's scenery play: eight pairs of
# routines, one that sets a scene up and one that runs it. How the riders are
# made and what they do when the player talks to them is in duo_riders.c.

.set noreorder
.set noat
.set nomacro

# @routine 8002C8C0 DuoSameStart
# WHAT IT DOES: Starts scene 0: both do the same movement, the first with a mark over the head.
# HOW: Places the models, makes a mark over each and tells the menu where they stand.
# Entry: the task. Exit: nothing.
.section .text.DuoSameStart, "ax", @progbits
.globl DuoSameStart
DuoSameStart:
    addiu $sp, $sp, -0x68
    sw $s1, 0x44($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x64($sp)
    sw $fp, 0x60($sp)
    sw $s7, 0x5C($sp)
    sw $s6, 0x58($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    lui $v1, 0x2C                        # 0x002C0000
    sw $zero, 0x30($sp)
    sw $zero, 0x28($sp)
    sw $v1, 0x2C($sp)
    lbu $v1, 0xD5($s1)
    blez $v1, 6f
     addu $s2, $zero, $zero
    lui $fp, 0xFFFA                      # 0xFFFA0000
    lui $s7, 0xFFB6                      # 0xFFB60000
    li $s6, 0x19
    addu $s3, $v0, $zero
    addu $s5, $s3, $zero
    addu $s0, $s1, $zero
    li $s4, 0x800
1:
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    bne $s2, $zero, 2f
     sb $zero, 0x62($s0)
    lw $a0, 0x0($s1)
    li $a1, 0x1
    sw $fp, 0x18($s1)
    j 3f
     sw $s7, 0x20($s1)
2:
    lw $a0, 0x64($s1)
    li $a1, 0x1
    lui $v0, 0x1A                        # 0x001A0000
    sw $v0, 0x7C($s1)
    sw $s7, 0x84($s1)
3:
    jal ActorSetFace
     nop
    sh $s4, 0x2C($s0)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sh $s6, 0x50($s0)
    sh $s6, 0x52($s0)
    jal TurnY
     sh $s4, 0x2E($s0)
    addiu $a0, $s0, 0x40
    addiu $a1, $sp, 0x28
    jal memcpy
     li $a2, 0xC
    beq $s2, $zero, 4f
     lui $v1, 0x3                         # 0x00030000
    lw $v0, 0x40($s0)
    addu $v0, $v0, $v1
    j 5f
     sw $v0, 0x40($s0)
4:
    lw $v0, 0x40($s1)
    addu $v0, $v0, $fp
    sw $v0, 0x40($s1)
5:
    addiu $v0, $s0, 0x40
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
    li $a2, 0x29
    jal PuffMake
     li $a3, -0x1
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s3)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s3)
    lbu $v0, 0x5C($s0)
    addiu $s4, $s4, 0x1000
    sll $v0, $v0, 1
    lui $at, %hi(duo_rider_values)
    addu $at, $at, $v0
    lhu $v0, %lo(duo_rider_values)($at)
    addiu $s2, $s2, 0x1
    addiu $s3, $s3, 0x4
    sh $v0, 0x418($s5)
    lbu $v0, 0xD5($s1)
    addiu $s0, $s0, 0x64
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s5, $s5, 0x2
6:
    lui $a0, %hi(DuoSameRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DuoSameRun)
    lw $ra, 0x64($sp)
    lw $fp, 0x60($sp)
    lw $s7, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8002CA8C DuoSameRun
# WHAT IT DOES: Runs scene 0 until the player talks to them.
# HOW: Each goes on to the second movement when the first has come round once.
# Entry: the task. Exit: the places, for the menu.
.section .text.DuoSameRun, "ax", @progbits
.globl DuoSameRun
DuoSameRun:
    addiu $sp, $sp, -0x38
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lbu $v1, 0xD5($s3)
    addu $s2, $zero, $zero
    blez $v1, 4f
     addu $s5, $v0, $zero
    li $s6, 0x19
    li $s4, 0x1A
    addu $s1, $s5, $zero
    addu $s0, $s3, $zero
1:
    lh $v0, 0x50($s0)
    beq $v0, $s6, 2f
     nop
    beql $v0, $s4, 3f
     sb $zero, 0x62($s0)
    j 3f
     nop
2:
    lb $v0, 0x62($s0)
    bnel $v0, $zero, 3f
     sh $s4, 0x50($s0)
3:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    addiu $s2, $s2, 0x1
    sw $v0, 0x410($s1)
    lbu $v0, 0xD5($s3)
    addiu $s0, $s0, 0x64
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x4
4:
    lbu $v1, 0x42A($s5)
    li $v0, 0x11
    bne $v1, $v0, 5f
     nop
    jal DuoStopForTalk
     addu $a0, $s3, $zero
    lui $v0, %hi(DuoSameRun)
    addiu $v0, $v0, %lo(DuoSameRun)
    lui $a0, %hi(DuoTalkRun)
    addiu $a0, $a0, %lo(DuoTalkRun)
    jal TaskSetStep
     sw $v0, 0xC8($s3)
5:
    lw $ra, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002CB88 DuoChatStart
# WHAT IT DOES: Starts scene 1: the two talk to each other.
# HOW: Places the models and sets a first wait of 40 frames and up.
# Entry: the task. Exit: nothing.
.section .text.DuoChatStart, "ax", @progbits
.globl DuoChatStart
DuoChatStart:
    addiu $sp, $sp, -0x50
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    lui $v1, 0x28                        # 0x00280000
    sw $zero, 0x18($sp)
    sw $zero, 0x10($sp)
    sw $v1, 0x14($sp)
    lbu $v1, 0xD5($s1)
    blez $v1, 6f
     addu $s2, $zero, $zero
    lui $fp, 0xFFB8                      # 0xFFB80000
    li $s7, 0x13
    addu $s3, $v0, $zero
    addu $s6, $s3, $zero
    addu $s0, $s1, $zero
    li $s4, 0x800
    addu $s5, $s1, $zero
1:
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    sb $zero, 0x62($s0)
    bne $s2, $zero, 2f
     sh $zero, 0xCC($s5)
    lui $v0, 0xFFF4                      # 0xFFF40000
    sw $v0, 0x18($s1)
    j 3f
     sw $fp, 0x20($s1)
2:
    lui $v0, 0x18                        # 0x00180000
    sw $v0, 0x7C($s1)
    sw $fp, 0x84($s1)
3:
    sh $s4, 0x2C($s0)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sh $s7, 0x50($s0)
    sh $s7, 0x52($s0)
    jal TurnY
     sh $s4, 0x2E($s0)
    addiu $a0, $s0, 0x40
    addiu $a1, $sp, 0x10
    jal memcpy
     li $a2, 0xC
    bne $s2, $zero, 4f
     lui $v1, 0x24                        # 0x00240000
    lw $v0, 0x40($s1)
    lui $v1, 0x29                        # 0x00290000
    sw $v1, 0x44($s1)
    lui $v1, 0xFFF7                      # 0xFFF70000
    addu $v0, $v0, $v1
    j 5f
     sw $v0, 0x40($s1)
4:
    lw $v0, 0x40($s0)
    sw $v1, 0x44($s0)
    lui $v1, 0x6                         # 0x00060000
    addu $v0, $v0, $v1
    sw $v0, 0x40($s0)
5:
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s3)
    lw $v0, 0x20($s0)
    addiu $s4, $s4, 0x1000
    sw $v0, 0x410($s3)
    lbu $v0, 0x5C($s0)
    addiu $s5, $s5, 0x2
    lui $a3, %hi(duo_rider_values)
    addiu $a3, $a3, %lo(duo_rider_values)
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lhu $v0, 0x0($v0)
    addiu $s2, $s2, 0x1
    addiu $s3, $s3, 0x4
    sh $v0, 0x418($s6)
    lbu $v0, 0xD5($s1)
    addiu $s0, $s0, 0x64
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s6, $s6, 0x2
6:
    jal RandomNextSecond
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x28
    lui $a0, %hi(DuoChatRun)
    addiu $a0, $a0, %lo(DuoChatRun)
    jal TaskSetStep
     sh $v0, 0xCC($s1)
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8002CD3C DuoChatRun
# WHAT IT DOES: Runs scene 1: now and then the first says something, or both do, until the player talks to them.
# HOW: Two timers of random length take turns: a pause, then the time a mark stands over the head.
# Entry: the task. Exit: the places, for the menu.
.section .text.DuoChatRun, "ax", @progbits
.globl DuoChatRun
DuoChatRun:
    addiu $sp, $sp, -0x50
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v1, 0xD5($s2)
    addu $s3, $zero, $zero
    blez $v1, 4f
     addu $s5, $v0, $zero
    li $s6, 0x13
    li $s4, 0x14
    addu $s1, $s5, $zero
    addu $s0, $s2, $zero
1:
    lh $v0, 0x50($s0)
    beq $v0, $s6, 2f
     nop
    beql $v0, $s4, 3f
     sb $zero, 0x62($s0)
    j 3f
     nop
2:
    lb $v0, 0x62($s0)
    bnel $v0, $zero, 3f
     sh $s4, 0x50($s0)
3:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    addiu $s3, $s3, 0x1
    sw $v0, 0x410($s1)
    lbu $v0, 0xD5($s2)
    addiu $s0, $s0, 0x64
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x4
4:
    lhu $v0, 0xCC($s2)
    beq $v0, $zero, 6f
     addiu $v0, $v0, -0x1
    sh $v0, 0xCC($s2)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 7f
     nop
    jal RandomNextSecond
     nop
    andi $v0, $v0, 0x1F
    lui $v1, %hi(frame_counter)
    lhu $v1, %lo(frame_counter)($v1)
    andi $a0, $v0, 0xFF
    addiu $v0, $a0, 0x18
    andi $v1, $v1, 0x1
    beq $v1, $zero, 5f
     sh $v0, 0xCE($s2)
    lhu $a3, 0xCE($s2)
    lui $v0, 0x29                        # 0x00290000
    sw $v0, 0x44($s2)
    addiu $v0, $s2, 0x40
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    li $a2, 0x8
    addiu $a3, $a3, -0x4
    sll $a3, $a3, 16
    jal PuffMake
     sra $a3, $a3, 16
    j 7f
     nop
5:
    addiu $v0, $a0, 0x2C
    sh $v0, 0xCE($s2)
    lhu $a3, 0xCE($s2)
    lui $v0, 0x29                        # 0x00290000
    sw $v0, 0x44($s2)
    addiu $v0, $s2, 0x40
    lui $s1, 0x1                         # 0x00010000
    li $s0, 0x2
    sw $v0, 0x10($sp)
    li $v0, 0x400
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v0, 0x24($sp)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    li $a2, 0x3E
    addiu $a3, $a3, -0x4
    sll $a3, $a3, 16
    jal PuffMake
     sra $a3, $a3, 16
    lh $a3, 0xCE($s2)
    addiu $v0, $s2, 0xA4
    sw $v0, 0x10($sp)
    li $v0, 0x1F00
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v0, 0x24($sp)
    lw $a0, 0x64($s2)
    addu $a1, $zero, $zero
    jal PuffMake
     li $a2, 0x3E
    j 7f
     nop
6:
    lhu $v0, 0xCE($s2)
    addiu $v0, $v0, -0x1
    sh $v0, 0xCE($s2)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 7f
     nop
    jal RandomNextSecond
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x28
    sh $v0, 0xCC($s2)
7:
    lbu $v1, 0x42A($s5)
    li $v0, 0x11
    bne $v1, $v0, 8f
     nop
    jal DuoStopForTalk
     addu $a0, $s2, $zero
    lui $v0, %hi(DuoChatRun)
    addiu $v0, $v0, %lo(DuoChatRun)
    sw $v0, 0xC8($s2)
    li $v0, 0x1
    jal RandomNextSecond
     sb $v0, 0x42E($s5)
    lui $a0, %hi(DuoTalkRun)
    addiu $a0, $a0, %lo(DuoTalkRun)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x28
    sh $v0, 0xCC($s2)
    jal TaskSetStep
     sh $zero, 0xCE($s2)
8:
    lw $ra, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8002CFAC DuoShowStart
# WHAT IT DOES: Starts scene 2: the second one shows the first something.
# HOW: Places the models; the second has a face and a body part of its own.
# Entry: the task. Exit: nothing.
.section .text.DuoShowStart, "ax", @progbits
.globl DuoShowStart
DuoShowStart:
    addiu $sp, $sp, -0x50
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    lui $v1, 0x2C                        # 0x002C0000
    sb $zero, 0xD2($s1)
    sh $zero, 0x5A($s1)
    sw $zero, 0x18($sp)
    sw $zero, 0x10($sp)
    sw $v1, 0x14($sp)
    lbu $v1, 0xD5($s1)
    blez $v1, 4f
     addu $s4, $zero, $zero
    lui $s6, 0xFFB3                      # 0xFFB30000
    lui $s7, %hi(duo_rider_values)
    addiu $s7, $s7, %lo(duo_rider_values)
    addu $s2, $v0, $zero
    addu $s5, $s2, $zero
    li $s3, 0x800
    addu $s0, $s1, $zero
1:
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    bne $s4, $zero, 2f
     sb $zero, 0x62($s0)
    addiu $a0, $s1, 0x40
    addiu $a1, $sp, 0x10
    li $a2, 0xC
    lui $v0, 0xFFF5                      # 0xFFF50000
    sw $v0, 0x18($s1)
    sw $s6, 0x20($s1)
    jal memcpy
     sh $zero, 0x50($s1)
    lw $a0, 0x0($s1)
    j 3f
     li $a1, -0x1
2:
    addiu $a0, $s1, 0xA4
    addiu $a1, $sp, 0x10
    li $a2, 0xC
    lui $v0, 0x1B                        # 0x001B0000
    sw $v0, 0x7C($s1)
    li $v0, 0x1B
    sw $s6, 0x84($s1)
    jal memcpy
     sh $v0, 0xB4($s1)
    lw $a0, 0x64($s1)
    jal ActorShowHeld
     li $a1, 0x1
    lw $a0, 0x64($s1)
    li $a1, 0x4
3:
    jal ActorSetFace
     addiu $s4, $s4, 0x1
    sh $s3, 0x2C($s0)
    lhu $a1, 0x2C($s0)
    lhu $v0, 0x50($s0)
    addiu $a0, $s0, 0x4
    sh $s3, 0x2E($s0)
    jal TurnY
     sh $v0, 0x52($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s2)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s2)
    lbu $v0, 0x5C($s0)
    addiu $s3, $s3, 0x1000
    sll $v0, $v0, 1
    addu $v0, $v0, $s7
    lhu $v0, 0x0($v0)
    addiu $s2, $s2, 0x4
    sh $v0, 0x418($s5)
    lbu $v0, 0xD5($s1)
    addiu $s0, $s0, 0x64
    slt $v0, $s4, $v0
    bne $v0, $zero, 1b
     addiu $s5, $s5, 0x2
4:
    lui $a0, %hi(DuoShowRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DuoShowRun)
    lw $ra, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8002D140 DuoShowRun
# WHAT IT DOES: Runs scene 2, five steps from the showing to both in the same mood, until the player talks to them.
# HOW: Steps go by time or by the end of the second one's movement; the last makes a mark again whenever the menu has room for one of them.
# Entry: the task. Exit: the places, for the menu.
# @table 8009E410 DuoShowRun_table
.section .text.DuoShowRun, "ax", @progbits
.globl DuoShowRun
DuoShowRun:
    addiu $sp, $sp, -0x50
    sw $s2, 0x40($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s1, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    lbu $v1, 0xD2($s2)
    addu $s4, $v0, $zero
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 9f
     sll $v0, $v1, 2
    lui $at, %hi(DuoShowRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(DuoShowRun_table)($at)
    jr $v0
     nop
1:
    lhu $v0, 0x5A($s2)
    li $v1, 0x3C
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s2)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 10f
     addu $s3, $zero, $zero
    lw $a0, 0x64($s2)
    li $a1, 0x3
    li $v0, 0x1
    sb $v0, 0xD2($s2)
    li $v0, 0x1C
    sh $zero, 0x5A($s2)
    jal ActorSetFace
     sh $v0, 0xB4($s2)
    addiu $v0, $s2, 0x40
    lui $s1, 0x1                         # 0x00010000
    li $s0, 0x2
    sw $v0, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    li $a2, 0x6
    jal PuffMake
     li $a3, 0xF
    addiu $v0, $s2, 0xA4
    sw $v0, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x64($s2)
    addu $a1, $zero, $zero
    li $a2, 0x6
    j 8f
     li $a3, 0xF
2:
    lb $v0, 0xC6($s2)
    beq $v0, $zero, 9f
     li $v0, -0x1
    sb $v0, 0xC6($s2)
    li $v0, 0x2
    j 9f
     sb $v0, 0xD2($s2)
3:
    lhu $v0, 0x5A($s2)
    li $v1, 0x14
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s2)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 10f
     addu $s3, $zero, $zero
    lw $a0, 0x64($s2)
    li $a1, 0x2
    li $v0, 0x1E
    sb $zero, 0xC6($s2)
    jal ActorSetFace
     sh $v0, 0xB4($s2)
    lw $a0, 0x0($s2)
    li $a1, 0x2
    li $v0, 0x17
    jal ActorSetFace
     sh $v0, 0x50($s2)
    li $v0, 0x3
    sb $v0, 0xD2($s2)
    j 9f
     sh $zero, 0x5A($s2)
4:
    lb $v0, 0xC6($s2)
    beq $v0, $zero, 9f
     li $v0, 0x1F
    sh $v0, 0xB4($s2)
    li $v0, 0x18
    sh $v0, 0x50($s2)
    li $v0, 0x4
    j 9f
     sb $v0, 0xD2($s2)
5:
    li $a0, 0x2
    sb $zero, 0x62($s2)
    jal TaskRoom
     sb $zero, 0xC6($s2)
    li $v1, 0x14
    bne $v0, $v1, 6f
     lui $v0, 0xFFF9                      # 0xFFF90000
    sw $v0, 0x40($s2)
    lui $v0, 0x22                        # 0x00220000
    sw $v0, 0x44($s2)
    addiu $v0, $s2, 0x40
    lui $s1, 0x1                         # 0x00010000
    sw $v0, 0x10($sp)
    li $v0, 0x1
    li $s0, 0x2
    sw $s1, 0x14($sp)
    sw $v0, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $v0, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    li $a2, 0x24
    jal PuffMake
     li $a3, -0x1
    lui $v0, 0x9                         # 0x00090000
    sw $v0, 0xA4($s2)
    lui $v0, 0x26                        # 0x00260000
    sw $v0, 0xA8($s2)
    addiu $v0, $s2, 0xA4
    sw $v0, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x64($s2)
    j 7f
     addu $a1, $zero, $zero
6:
    jal TaskRoom
     li $a0, 0x2
    li $v1, 0x13
    bne $v0, $v1, 10f
     addu $s3, $zero, $zero
    lui $v0, 0xFFF9                      # 0xFFF90000
    sw $v0, 0x40($s2)
    lui $v0, 0x22                        # 0x00220000
    sw $v0, 0x44($s2)
    addiu $v0, $s2, 0x40
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    li $v1, 0x1
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $v1, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $v1, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
7:
    li $a2, 0x24
    li $a3, -0x1
8:
    jal PuffMake
     nop
9:
    addu $s3, $zero, $zero
10:
    addu $s1, $s4, $zero
    addu $s0, $s2, $zero
11:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    addiu $s3, $s3, 0x1
    addiu $s0, $s0, 0x64
    sw $v0, 0x410($s1)
    slti $v0, $s3, 0x2
    bne $v0, $zero, 11b
     addiu $s1, $s1, 0x4
    lbu $v1, 0x42A($s4)
    li $v0, 0x11
    bne $v1, $v0, 13f
     li $v0, 0x4
    lbu $v1, 0xD2($s2)
    bne $v1, $v0, 12f
     li $v0, 0x1
    li $v0, 0x2
12:
    sb $v0, 0x42E($s4)
    jal DuoStopForTalk
     addu $a0, $s2, $zero
    lui $v0, %hi(DuoShowRun)
    addiu $v0, $v0, %lo(DuoShowRun)
    lui $a0, %hi(DuoTalkRun)
    addiu $a0, $a0, %lo(DuoTalkRun)
    jal TaskSetStep
     sw $v0, 0xC8($s2)
13:
    lw $ra, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50
.section .rodata.DuoShowRun_table, "a", @progbits
DuoShowRun_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b

# @routine 8002D46C DuoMarksStart
# WHAT IT DOES: Starts scene 3: the two stand with a mark over each head.
# HOW: Places the models, each with its own movement, face and mark.
# Entry: the task. Exit: nothing.
.section .text.DuoMarksStart, "ax", @progbits
.globl DuoMarksStart
DuoMarksStart:
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lbu $v1, 0xD5($s0)
    blez $v1, 4f
     addu $s3, $zero, $zero
    lui $fp, 0x1                         # 0x00010000
    li $s7, 0x2
    addu $s2, $v0, $zero
    addu $s6, $s2, $zero
    li $s4, 0x800
    addu $s1, $s0, $zero
    addu $s5, $s0, $zero
1:
    addiu $a0, $s1, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    sb $zero, 0x62($s1)
    bne $s3, $zero, 2f
     sh $zero, 0xCC($s5)
    lw $a0, 0x0($s0)
    li $a1, 0x1
    lui $v0, 0xFFF8                      # 0xFFF80000
    lui $t0, 0xFFB2                      # 0xFFB20000
    sw $v0, 0x18($s0)
    jal ActorSetFace
     sw $t0, 0x20($s0)
    li $v0, 0x11
    sh $v0, 0x50($s0)
    lui $v0, 0x26                        # 0x00260000
    sw $v0, 0x44($s0)
    addiu $v0, $s0, 0x40
    sb $zero, 0x5E($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x48($s0)
    sw $v0, 0x10($sp)
    sw $fp, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s7, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
    j 3f
     li $a2, 0x29
2:
    lw $a0, 0x64($s0)
    li $a1, 0x2
    lui $v0, 0x1C                        # 0x001C0000
    lui $t0, 0xFFB2                      # 0xFFB20000
    sw $v0, 0x7C($s0)
    jal ActorSetFace
     sw $t0, 0x84($s0)
    li $v0, 0x1E
    sh $v0, 0xB4($s0)
    li $v0, 0x1
    sb $v0, 0xC2($s0)
    lui $v0, 0x4                         # 0x00040000
    sw $v0, 0xA4($s0)
    lui $v0, 0x28                        # 0x00280000
    sw $v0, 0xA8($s0)
    addiu $v0, $s0, 0xA4
    sw $zero, 0xAC($s0)
    sw $v0, 0x10($sp)
    sw $fp, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s7, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x64($s0)
    addu $a1, $zero, $zero
    li $a2, 0x24
3:
    jal PuffMake
     li $a3, -0x1
    sh $s4, 0x2C($s1)
    lhu $a1, 0x2C($s1)
    lhu $v0, 0x50($s1)
    addiu $a0, $s1, 0x4
    sh $s4, 0x2E($s1)
    jal TurnY
     sh $v0, 0x52($s1)
    jal TownPersonFirstFrame
     addu $a0, $s1, $zero
    lw $v0, 0x18($s1)
    sw $v0, 0x408($s2)
    lw $v0, 0x20($s1)
    sw $v0, 0x410($s2)
    lbu $v0, 0x5C($s1)
    addiu $s4, $s4, 0x1000
    addiu $s5, $s5, 0x2
    sll $v0, $v0, 1
    lui $at, %hi(duo_rider_values)
    addu $at, $at, $v0
    lhu $v0, %lo(duo_rider_values)($at)
    addiu $s3, $s3, 0x1
    addiu $s2, $s2, 0x4
    sh $v0, 0x418($s6)
    lbu $v0, 0xD5($s0)
    addiu $s1, $s1, 0x64
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s6, $s6, 0x2
4:
    lui $a0, %hi(DuoMarksRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DuoMarksRun)
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8002D668 DuoMarksRun
# WHAT IT DOES: Runs scene 3 until the player talks to them.
# HOW: Each goes on to a second movement; then the marks are made again when the menu has room for all of them.
# Entry: the task. Exit: the places, for the menu.
.section .text.DuoMarksRun, "ax", @progbits
.globl DuoMarksRun
DuoMarksRun:
    addiu $sp, $sp, -0x50
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lbu $v1, 0xD5($s0)
    addu $s2, $zero, $zero
    blez $v1, 6f
     addu $s4, $v0, $zero
    lui $s6, 0x1                         # 0x00010000
    li $s5, 0x2
    addu $s3, $s4, $zero
    addu $s1, $s0, $zero
1:
    lbu $v1, 0x5E($s1)
    bltz $v1, 5f
     slti $v0, $v1, 0x2
    bne $v0, $zero, 2f
     slti $v0, $v1, 0x4
    beq $v0, $zero, 5f
     nop
    j 4f
     sb $zero, 0x62($s1)
2:
    lb $v0, 0x62($s1)
    beq $v0, $zero, 5f
     nop
    bne $s2, $zero, 3f
     li $v0, 0x1F
    li $v0, 0x12
    sh $v0, 0x50($s0)
    j 5f
     sb $s5, 0x5E($s0)
3:
    sh $v0, 0xB4($s0)
    li $v0, 0x3
    j 5f
     sb $v0, 0xC2($s0)
4:
    jal TaskRoom
     li $a0, 0x2
    li $v1, 0x14
    bne $v0, $v1, 5f
     addiu $v0, $s0, 0x40
    sw $v0, 0x10($sp)
    sw $s6, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s5, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
    li $a2, 0x29
    jal PuffMake
     li $a3, -0x1
    addiu $v0, $s0, 0xA4
    sw $v0, 0x10($sp)
    sw $s6, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s5, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x64($s0)
    addu $a1, $zero, $zero
    li $a2, 0x24
    jal PuffMake
     li $a3, -0x1
5:
    jal TownPersonShow
     addu $a0, $s1, $zero
    lw $v0, 0x18($s1)
    sw $v0, 0x408($s3)
    lw $v0, 0x20($s1)
    addiu $s2, $s2, 0x1
    sw $v0, 0x410($s3)
    lbu $v0, 0xD5($s0)
    addiu $s1, $s1, 0x64
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s3, $s3, 0x4
6:
    lbu $v1, 0x42A($s4)
    li $v0, 0x11
    bne $v1, $v0, 7f
     addu $a0, $s0, $zero
    li $v0, 0x1
    sb $v0, 0x42E($s4)
    li $v0, 0x1
    sh $v0, 0xCC($s0)
    jal DuoStopForTalk
     sh $v0, 0xCE($s0)
    lui $a0, %hi(DuoTalkRun)
    addiu $a0, $a0, %lo(DuoTalkRun)
    lui $v0, %hi(DuoMarksRun)
    addiu $v0, $v0, %lo(DuoMarksRun)
    jal TaskSetStep
     sw $v0, 0xC8($s0)
7:
    lw $ra, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8002D814 DuoRaceStart
# WHAT IT DOES: Starts scene 4: the two run round the square in circles, one after the other.
# HOW: Both start at one angle on circles of their own size, 0x5200 and 0x4400, and look along them.
# Entry: the task. Exit: nothing.
.section .text.DuoRaceStart, "ax", @progbits
.globl DuoRaceStart
DuoRaceStart:
    addiu $sp, $sp, -0xA0
    sw $s6, 0x90($sp)
    addu $s6, $a0, $zero
    sw $ra, 0x9C($sp)
    sw $fp, 0x98($sp)
    sw $s7, 0x94($sp)
    sw $s5, 0x8C($sp)
    sw $s4, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s2, 0x80($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    lui $v1, 0xFFFD                      # 0xFFFD0000
    sw $v1, 0x50($sp)
    lui $v1, 0x24                        # 0x00240000
    sw $zero, 0x58($sp)
    sw $v1, 0x54($sp)
    lbu $v1, 0xD5($s6)
    addu $s3, $zero, $zero
    blez $v1, 6f
     sw $v0, 0x64($sp)
    addiu $s5, $sp, 0x30
    addiu $a3, $sp, 0x10
    lw $s4, 0x64($sp)
    addu $s0, $s6, $zero
    addu $fp, $s6, $zero
    addu $s7, $zero, $zero
    sw $a3, 0x6C($sp)
1:
    addu $a0, $s5, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x6C($sp)
    addu $a1, $s5, $zero
    jal memcpy
     li $a2, 0x20
    lw $a1, 0x6C($sp)
    addiu $a0, $s0, 0x4
    jal memcpy
     li $a2, 0x20
    li $v0, 0x1
    bne $s3, $v0, 2f
     li $v1, 0xB98
    li $s1, 0x4400
    li $v0, 0x22
    j 3f
     sh $v0, 0xBE($s6)
2:
    li $s1, 0x5200
    li $v0, 0x1A
    sh $v0, 0x5A($s0)
3:
    sh $zero, 0xCC($fp)
    sll $v0, $v1, 16
    sra $s2, $v0, 16
    jal Sine
     addu $a0, $s2, $zero
    subu $s1, $zero, $s1
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x18($s0)
    jal Cosine
     addu $a0, $s2, $zero
    nop
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FFF
5:
    addiu $a0, $s0, 0x40
    addiu $a1, $sp, 0x50
    li $a2, 0xC
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x20($s0)
    jal memcpy
     sb $zero, 0x5E($s0)
    addiu $a0, $sp, 0x44
    addiu $a1, $s0, 0x18
    li $a2, 0xC
    li $v0, 0x9
    sh $v0, 0x50($s0)
    sh $v0, 0x52($s0)
    li $v0, 0x800
    sh $v0, 0x2C($s0)
    jal memcpy
     sh $v0, 0x2E($s0)
    lhu $a1, 0x2C($s0)
    jal TurnY
     addiu $a0, $sp, 0x10
    lw $a0, 0x44($sp)
    lw $a1, 0x4C($sp)
    jal DirectionOfLine
     addiu $fp, $fp, 0x2
    addu $a0, $s5, $zero
    jal TurnY
     andi $a1, $v0, 0xFFFF
    addiu $a0, $sp, 0x10
    addu $a1, $s5, $zero
    jal XformJoin
     addiu $a2, $s0, 0x4
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s4)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s4)
    lbu $v0, 0x5C($s0)
    addiu $s3, $s3, 0x1
    lw $a3, 0x64($sp)
    sll $v0, $v0, 1
    lui $v1, %hi(duo_rider_values)
    addu $v1, $v1, $v0
    lhu $v1, %lo(duo_rider_values)($v1)
    addiu $s4, $s4, 0x4
    addu $v0, $s7, $a3
    sh $v1, 0x418($v0)
    lbu $v0, 0xD5($s6)
    addiu $s0, $s0, 0x64
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s7, $s7, 0x2
6:
    lui $a0, %hi(DuoRaceRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DuoRaceRun)
    lw $ra, 0x9C($sp)
    lw $fp, 0x98($sp)
    lw $s7, 0x94($sp)
    lw $s6, 0x90($sp)
    lw $s5, 0x8C($sp)
    lw $s4, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 8002DA54 DuoRaceRun
# WHAT IT DOES: Runs scene 4: the two race round until they have left the picture, then the task ends.
# HOW: A step along the circle is the place turned a quarter round, by the speed over the radius. Whoever is too far behind gets a mark and becomes 16 faster than the other.
# Entry: the task. Exit: the places, for the menu.
.section .text.DuoRaceRun, "ax", @progbits
.globl DuoRaceRun
DuoRaceRun:
    addiu $sp, $sp, -0xC8
    sw $s2, 0xA8($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xC4($sp)
    sw $fp, 0xC0($sp)
    sw $s7, 0xBC($sp)
    sw $s6, 0xB8($sp)
    sw $s5, 0xB4($sp)
    sw $s4, 0xB0($sp)
    sw $s3, 0xAC($sp)
    sw $s1, 0xA4($sp)
    jal SceneMemory
     sw $s0, 0xA0($sp)
    lhu $v1, 0xCE($s2)
    addu $s6, $zero, $zero
    beq $v1, $zero, 1f
     addu $s0, $v0, $zero
    addiu $v0, $v1, 0x1
    sh $v0, 0xCE($s2)
    andi $v0, $v0, 0xFFFF
    li $v1, 0x1E
    bne $v0, $v1, 1f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0xC9
    sh $zero, 0xCE($s2)
1:
    lbu $v0, 0xD5($s2)
    blez $v0, 13f
     addu $s4, $zero, $zero
    addiu $t1, $sp, 0x38
    sw $t1, 0x8C($sp)
    addiu $t1, $sp, 0x28
    addiu $fp, $sp, 0x48
    addiu $s7, $sp, 0x68
    addu $s5, $s0, $zero
    addu $s0, $s2, $zero
    sw $t1, 0x94($sp)
2:
    addiu $a0, $sp, 0x48
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0x68
    addiu $a1, $s0, 0x4
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0x5E($s0)
    beq $v0, $zero, 3f
     li $t1, 0x1
    beql $v0, $t1, 9f
     addiu $s6, $s6, 0x1
    j 9f
     nop
3:
    lw $a0, 0x8C($sp)
    addiu $s3, $s0, 0x18
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    lw $a0, 0x94($sp)
    lw $a1, 0x8C($sp)
    jal memcpy
     li $a2, 0xC
    lhu $v0, 0x5A($s0)
    li $s1, 0x4400
    bne $s4, $zero, 4f
     subu $v0, $zero, $v0
    li $s1, 0x5200
4:
    lw $t0, 0x40($sp)
    sll $a3, $v0, 16
    sra $a3, $a3, 16
    sra $t0, $t0, 8
    mult $a3, $t0
    mflo $t0
    sll $v1, $s1, 16
    sra $v1, $v1, 16
    div $zero, $t0, $v1
    bne $v1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $t0, $at, 6f
     nop
    break 6
6:
    mflo $t0
    lw $v0, 0x38($sp)
    subu $a3, $zero, $a3
    sra $v0, $v0, 8
    mult $a3, $v0
    mflo $a3
    nop
    nop
    div $zero, $a3, $v1
    bne $v1, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $v1, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 8f
     nop
    break 6
8:
    mflo $a3
    addu $a0, $s3, $zero
    lw $a1, 0x94($sp)
    li $a2, 0xC
    lw $v0, 0x28($sp)
    lw $v1, 0x30($sp)
    sll $t0, $t0, 12
    addu $v0, $v0, $t0
    sw $v0, 0x28($sp)
    sll $a3, $a3, 12
    addu $v1, $v1, $a3
    jal memcpy
     sw $v1, 0x30($sp)
    lbu $v0, 0x5E($s0)
    li $t1, 0x1
9:
    beq $v0, $t1, 10f
     andi $v1, $s6, 0xFF
    lhu $a1, 0x2C($s0)
    jal TurnY
     addu $a0, $fp, $zero
    lw $a0, 0x18($s0)
    jal DirectionOfLine
     lw $a1, 0x20($s0)
    addu $s1, $v0, $zero
    addu $a0, $s7, $zero
    jal TurnY
     andi $a1, $s1, 0xFFFF
    addiu $a0, $sp, 0x7C
    addiu $a1, $s0, 0x18
    jal memcpy
     li $a2, 0xC
    addu $a0, $fp, $zero
    addu $a1, $s7, $zero
    jal XformJoin
     addiu $a2, $s0, 0x4
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s5)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s5)
    addiu $v0, $s1, -0x1001
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x468
    beq $v0, $zero, 11f
     li $t1, 0x1
    j 11f
     sb $t1, 0x5E($s0)
10:
    li $v0, 0x2
    bnel $v1, $v0, 12f
     addiu $s5, $s5, 0x4
    jal TaskEnd
     nop
11:
    addiu $s5, $s5, 0x4
12:
    lbu $v0, 0xD5($s2)
    addiu $s4, $s4, 0x1
    slt $v0, $s4, $v0
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x64
13:
    andi $v0, $s6, 0xFF
    li $s3, 0x2
    beq $v0, $s3, 18f
     nop
    lw $a0, 0x18($s2)
    jal DirectionOfLine
     lw $a1, 0x20($s2)
    lw $a0, 0x7C($s2)
    lw $a1, 0x84($s2)
    jal DirectionOfLine
     addu $s1, $v0, $zero
    addu $v1, $v0, $zero
    sll $v0, $s1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x1001
    beql $v0, $zero, 14f
     addiu $s1, $s1, -0x2000
14:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x1001
    beql $v0, $zero, 15f
     addiu $v1, $v1, -0x2000
15:
    sll $v0, $s1, 16
    sra $a0, $v0, 16
    sll $v0, $v1, 16
    sra $v1, $v0, 16
    subu $v0, $a0, $v1
    bltzl $v0, 16f
     subu $v0, $zero, $v0
16:
    slti $v0, $v0, 0x109
    bne $v0, $zero, 18f
     slt $v0, $v1, $a0
    beq $v0, $zero, 17f
     addiu $v0, $s2, 0x40
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    li $s0, 0x1
    sw $v0, 0x14($sp)
    sw $s0, 0x18($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    li $a2, 0x24
    jal PuffMake
     li $a3, 0x14
    lhu $v1, 0xCC($s2)
    lhu $v0, 0xBE($s2)
    addiu $v1, $v1, 0x1
    addiu $v0, $v0, 0x10
    sh $v1, 0xCC($s2)
    andi $v1, $v1, 0xFFFF
    bne $v1, $s0, 18f
     sh $v0, 0x5A($s2)
    li $v0, 0x1
    sh $v0, 0xCE($s2)
    jal SoundOnceFullLowEcho
     li $a0, 0x9B
    j 18f
     nop
17:
    lhu $v0, 0x5A($s2)
    addu $a1, $zero, $zero
    addiu $v0, $v0, 0x10
    sh $v0, 0xBE($s2)
    addiu $v0, $s2, 0xA4
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x1
    sw $v0, 0x18($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x64($s2)
    li $a2, 0x24
    jal PuffMake
     li $a3, 0x14
18:
    lw $ra, 0xC4($sp)
    lw $fp, 0xC0($sp)
    lw $s7, 0xBC($sp)
    lw $s6, 0xB8($sp)
    lw $s5, 0xB4($sp)
    lw $s4, 0xB0($sp)
    lw $s3, 0xAC($sp)
    lw $s2, 0xA8($sp)
    lw $s1, 0xA4($sp)
    lw $s0, 0xA0($sp)
    jr $ra
     addiu $sp, $sp, 0xC8

# @routine 8002DE44 DuoNoticeStart
# WHAT IT DOES: Starts scene 5: the second one comes to notice the first.
# HOW: Places the models, both facing one way, each with a mark.
# Entry: the task. Exit: nothing.
.section .text.DuoNoticeStart, "ax", @progbits
.globl DuoNoticeStart
DuoNoticeStart:
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lbu $v1, 0xD5($s0)
    blez $v1, 4f
     addu $s3, $zero, $zero
    lui $fp, 0xFFFC                      # 0xFFFC0000
    lui $s7, 0xFFBC                      # 0xFFBC0000
    lui $s6, 0x1                         # 0x00010000
    li $s5, 0x2
    addu $s2, $v0, $zero
    addu $s4, $s2, $zero
    addu $s1, $s0, $zero
1:
    addiu $a0, $s1, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    bne $s3, $zero, 2f
     sb $zero, 0x62($s1)
    lw $a0, 0x0($s0)
    li $a1, 0x4
    sw $fp, 0x18($s0)
    jal ActorSetFace
     sw $s7, 0x20($s0)
    li $v0, 0x11
    sh $v0, 0x50($s0)
    li $v0, 0x63
    sb $v0, 0x5E($s0)
    lui $v0, 0x1D                        # 0x001D0000
    sw $v0, 0x44($s0)
    addiu $v0, $s0, 0x40
    sw $fp, 0x40($s0)
    sw $zero, 0x48($s0)
    sw $v0, 0x10($sp)
    sw $s6, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s5, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
    li $a2, 0x2F
    j 3f
     li $a3, -0x1
2:
    lui $v0, 0x20                        # 0x00200000
    sw $v0, 0x7C($s0)
    li $v0, 0x62
    sb $v0, 0xC2($s0)
    lui $v0, 0x26                        # 0x00260000
    sw $v0, 0xA8($s0)
    addiu $v0, $s0, 0xA4
    sw $s7, 0x84($s0)
    sh $zero, 0xB4($s0)
    sh $zero, 0xBE($s0)
    sw $zero, 0xA4($s0)
    sw $zero, 0xAC($s0)
    sw $v0, 0x10($sp)
    sw $s6, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s5, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x64($s0)
    addu $a1, $zero, $zero
    li $a2, 0x7
    li $a3, 0x2D
3:
    jal PuffMake
     addiu $s3, $s3, 0x1
    li $v1, 0x1800
    sh $v1, 0x2C($s1)
    lhu $a1, 0x2C($s1)
    lhu $v0, 0x50($s1)
    addiu $a0, $s1, 0x4
    sh $v1, 0x2E($s1)
    jal TurnY
     sh $v0, 0x52($s1)
    jal TownPersonFirstFrame
     addu $a0, $s1, $zero
    lw $v0, 0x18($s1)
    sw $v0, 0x408($s2)
    lw $v0, 0x20($s1)
    sw $v0, 0x410($s2)
    lbu $v0, 0x5C($s1)
    sll $v0, $v0, 1
    lui $at, %hi(duo_rider_values)
    addu $at, $at, $v0
    lhu $v0, %lo(duo_rider_values)($at)
    addiu $s2, $s2, 0x4
    sh $v0, 0x418($s4)
    lbu $v0, 0xD5($s0)
    addiu $s1, $s1, 0x64
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s4, $s4, 0x2
4:
    lui $a0, %hi(DuoNoticeRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DuoNoticeRun)
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8002E024 DuoNoticeRun
# WHAT IT DOES: Runs scene 5 until the player talks to them.
# HOW: The second one stands for 45 frames, then joins the first in its movement.
# Entry: the task. Exit: the places, for the menu.
.section .text.DuoNoticeRun, "ax", @progbits
.globl DuoNoticeRun
DuoNoticeRun:
    addiu $sp, $sp, -0x30
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lbu $v1, 0xC2($s3)
    addu $s4, $v0, $zero
    li $v0, 0x62
    beq $v1, $v0, 2f
     slti $v0, $v1, 0x63
    beq $v0, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 3f
     nop
    j 5f
     nop
1:
    li $v0, 0x63
    beql $v1, $v0, 4f
     sb $zero, 0x62($s3)
    j 5f
     nop
2:
    lhu $v0, 0xBE($s3)
    li $v1, 0x2D
    addiu $v0, $v0, 0x1
    sh $v0, 0xBE($s3)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 5f
     li $v0, 0x10
    sh $v0, 0xB4($s3)
    li $v0, 0x1
    sh $zero, 0xBE($s3)
    j 5f
     sb $v0, 0xC2($s3)
3:
    lb $v0, 0xC6($s3)
    beq $v0, $zero, 5f
     li $v0, 0x11
    sh $v0, 0xB4($s3)
    li $v0, 0x63
    j 5f
     sb $v0, 0xC2($s3)
4:
    sb $zero, 0xC6($s3)
5:
    lbu $v0, 0xD5($s3)
    blez $v0, 7f
     addu $s2, $zero, $zero
    addu $s1, $s4, $zero
    addu $s0, $s3, $zero
6:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    addiu $s2, $s2, 0x1
    sw $v0, 0x410($s1)
    lbu $v0, 0xD5($s3)
    addiu $s0, $s0, 0x64
    slt $v0, $s2, $v0
    bne $v0, $zero, 6b
     addiu $s1, $s1, 0x4
7:
    lbu $v1, 0x42A($s4)
    li $v0, 0x11
    bne $v1, $v0, 8f
     nop
    jal DuoStopForTalk
     addu $a0, $s3, $zero
    lui $v0, %hi(DuoNoticeRun)
    addiu $v0, $v0, %lo(DuoNoticeRun)
    lui $a0, %hi(DuoTalkRun)
    addiu $a0, $a0, %lo(DuoTalkRun)
    jal TaskSetStep
     sw $v0, 0xC8($s3)
8:
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8002E170 DuoGameStart
# WHAT IT DOES: Starts scene 6: the two take turns at a game.
# HOW: Places the models; the second one has the first turn.
# Entry: the task. Exit: nothing.
.section .text.DuoGameStart, "ax", @progbits
.globl DuoGameStart
DuoGameStart:
    addiu $sp, $sp, -0x40
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lbu $v1, 0xD5($s1)
    addu $s2, $zero, $zero
    blez $v1, 6f
     sb $zero, 0xD2($s1)
    lui $s7, 0xFFB2                      # 0xFFB20000
    lui $s6, 0x29                        # 0x00290000
    lui $fp, %hi(duo_rider_values)
    addiu $fp, $fp, %lo(duo_rider_values)
    addu $s3, $v0, $zero
    addu $s5, $s3, $zero
    li $s4, 0x800
    addu $s0, $s1, $zero
1:
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    sb $zero, 0x62($s0)
    bne $s2, $zero, 2f
     sh $zero, 0x5A($s0)
    lui $v0, 0xFFFA                      # 0xFFFA0000
    sw $v0, 0x18($s1)
    li $v0, 0x3
    sw $s7, 0x20($s1)
    sh $zero, 0x50($s1)
    j 3f
     sb $v0, 0x5E($s1)
2:
    lui $v0, 0x1E                        # 0x001E0000
    sw $v0, 0x7C($s1)
    li $v0, 0x13
    sw $s7, 0x84($s1)
    sh $v0, 0xB4($s1)
    sb $zero, 0xC2($s1)
3:
    sw $zero, 0x48($s0)
    bne $s2, $zero, 4f
     sw $zero, 0x40($s0)
    lw $v1, 0x40($s1)
    lui $v0, 0xFFF7                      # 0xFFF70000
    sw $s6, 0x44($s1)
    addu $v1, $v1, $v0
    j 5f
     sw $v1, 0x40($s1)
4:
    lui $v0, 0x6                         # 0x00060000
    sw $v0, 0x40($s0)
    sw $s6, 0x44($s0)
5:
    sh $s4, 0x2C($s0)
    lhu $a1, 0x2C($s0)
    lhu $v0, 0x50($s0)
    addiu $a0, $s0, 0x4
    sh $s4, 0x2E($s0)
    jal TurnY
     sh $v0, 0x52($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s3)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s3)
    lbu $v0, 0x5C($s0)
    addiu $s4, $s4, 0x1000
    sll $v0, $v0, 1
    addu $v0, $v0, $fp
    lhu $v0, 0x0($v0)
    addiu $s2, $s2, 0x1
    addiu $s3, $s3, 0x4
    sh $v0, 0x418($s5)
    lbu $v0, 0xD5($s1)
    addiu $s0, $s0, 0x64
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s5, $s5, 0x2
6:
    jal RandomNextSecond
     nop
    lui $a0, %hi(DuoGameRun)
    addiu $a0, $a0, %lo(DuoGameRun)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x28
    sh $v0, 0xCC($s1)
    jal TaskSetStep
     sh $zero, 0xCE($s1)
    lw $ra, 0x3C($sp)
    lw $fp, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002E314 DuoGameRun
# WHAT IT DOES: Runs scene 6: turn after turn, then one of them has won, until the player talks to them.
# HOW: Each has a step of its own; at the end of a turn it wakes the other, after two turns the game is over. Two timers of random length make them speak now and then.
# Entry: the task. Exit: the places, for the menu.
# @table 8009E428 DuoGameRun_table
.section .text.DuoGameRun, "ax", @progbits
.globl DuoGameRun
DuoGameRun:
    addiu $sp, $sp, -0x58
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v1, 0xD5($s2)
    addu $s3, $zero, $zero
    blez $v1, 13f
     addu $s4, $v0, $zero
    li $fp, 0x14
    li $s7, 0x2
    li $s6, 0x13
    li $s5, 0x6
    addu $s1, $s4, $zero
    addu $s0, $s2, $zero
1:
    lbu $v1, 0x5E($s0)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 12f
     sll $v0, $v1, 2
    lui $at, %hi(DuoGameRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(DuoGameRun_table)($at)
    jr $v0
     nop
2:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 12f
     li $v0, 0x1
    sb $zero, 0x62($s0)
    sh $fp, 0x50($s0)
    j 12f
     sb $v0, 0x5E($s0)
3:
    lhu $v0, 0x5A($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x3C
    bne $v0, $zero, 12f
     nop
    lb $v0, 0x62($s0)
    beq $v0, $zero, 12f
     li $v0, 0x15
    sh $zero, 0x5A($s0)
    sb $zero, 0x62($s0)
    sh $v0, 0x50($s0)
    sb $s7, 0x5E($s0)
    lbu $v0, 0xD2($s2)
    bne $v0, $s7, 12f
     li $v0, 0x7
    sb $v0, 0x5E($s2)
    li $v0, 0xA
    j 12f
     sh $v0, 0x50($s2)
4:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 12f
     nop
    sb $zero, 0x62($s0)
    lbu $v1, 0xD2($s2)
    sltiu $v0, $v1, 0x2
    beq $v0, $zero, 5f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s2, $v0
    li $v1, 0x4
    sb $v1, 0x5E($v0)
    li $v0, 0x3
    j 6f
     sh $zero, 0x50($s0)
5:
    li $v0, 0x5
    sh $s6, 0x50($s0)
6:
    sb $v0, 0x5E($s0)
    lbu $v0, 0xD2($s2)
    addiu $v0, $v0, 0x1
    j 12f
     sb $v0, 0xD2($s2)
7:
    sb $zero, 0x5E($s0)
    sh $zero, 0x5A($s0)
    j 12f
     sh $s6, 0x50($s0)
8:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 12f
     nop
    sb $zero, 0x62($s0)
    sh $fp, 0x50($s0)
    j 12f
     sb $s5, 0x5E($s0)
9:
    lb $v0, 0x62($s2)
    beq $v0, $zero, 12f
     nop
    lhu $v0, 0x50($s2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x50($s2)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xD
    bne $v0, $zero, 12f
     li $v0, 0x8
    sh $zero, 0x50($s2)
    j 12f
     sb $v0, 0x5E($s2)
10:
    lbu $v0, 0xC2($s2)
    bne $v0, $s5, 12f
     li $v0, 0x20
    sh $v0, 0x50($s2)
    li $v0, 0x9
    j 12f
     sb $v0, 0x5E($s2)
11:
    sb $zero, 0x62($s0)
12:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    addiu $s3, $s3, 0x1
    sw $v0, 0x410($s1)
    lbu $v0, 0xD5($s2)
    addiu $s0, $s0, 0x64
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x4
13:
    lhu $v0, 0xCC($s2)
    beq $v0, $zero, 14f
     addiu $v0, $v0, -0x1
    sh $v0, 0xCC($s2)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 15f
     nop
    jal RandomNextSecond
     lui $s1, 0x1                         # 0x00010000
    andi $v0, $v0, 0x1F
    andi $v0, $v0, 0xFF
    addiu $v1, $v0, 0x1E
    sh $v1, 0xCE($s2)
    addiu $v1, $s2, 0x40
    li $s0, 0x2
    sw $v1, 0x10($sp)
    li $v1, 0x400
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    li $a2, 0x3E
    jal PuffMake
     addiu $a3, $v0, 0x1A
    lhu $a3, 0xCE($s2)
    addiu $v0, $s2, 0xA4
    sw $v0, 0x10($sp)
    li $v0, 0x1F00
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v0, 0x24($sp)
    lw $a0, 0x64($s2)
    addu $a1, $zero, $zero
    li $a2, 0x3E
    addiu $a3, $a3, -0x4
    sll $a3, $a3, 16
    jal PuffMake
     sra $a3, $a3, 16
    j 15f
     nop
14:
    lhu $v0, 0xCE($s2)
    beq $v0, $zero, 15f
     addiu $v0, $v0, -0x1
    sh $v0, 0xCE($s2)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 15f
     nop
    jal RandomNextSecond
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x2D
    sh $v0, 0xCC($s2)
15:
    lbu $v1, 0x42A($s4)
    li $v0, 0x11
    bne $v1, $v0, 16f
     nop
    jal DuoStopForTalk
     addu $a0, $s2, $zero
    li $v0, 0x1
    jal RandomNextSecond
     sb $v0, 0x42E($s4)
    lui $a0, %hi(DuoTalkRun)
    addiu $a0, $a0, %lo(DuoTalkRun)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x28
    sh $v0, 0xCC($s2)
    lui $v0, %hi(DuoGameRun)
    addiu $v0, $v0, %lo(DuoGameRun)
    sh $zero, 0xCE($s2)
    jal TaskSetStep
     sw $v0, 0xC8($s2)
16:
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58
.section .rodata.DuoGameRun_table, "a", @progbits
DuoGameRun_table:
    .word 2b
    .word 3b
    .word 4b
    .word 12b
    .word 7b
    .word 8b
    .word 11b
    .word 9b
    .word 10b
    .word 11b

# @routine 8002E680 DuoCrossStart
# WHAT IT DOES: Starts scene 7: the two cross the square on circles, each after a wait of its own.
# HOW: As DuoRaceStart, but the angle is set once before the loop and then used again for the look, so the second one starts at the angle the first one looks in.
# Entry: the task. Exit: nothing.
.section .text.DuoCrossStart, "ax", @progbits
.globl DuoCrossStart
DuoCrossStart:
    addiu $sp, $sp, -0x88
    sw $s3, 0x6C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x84($sp)
    sw $fp, 0x80($sp)
    sw $s7, 0x7C($sp)
    sw $s6, 0x78($sp)
    sw $s5, 0x74($sp)
    sw $s4, 0x70($sp)
    sw $s2, 0x68($sp)
    sw $s1, 0x64($sp)
    jal SceneMemory
     sw $s0, 0x60($sp)
    lbu $v1, 0xD5($s3)
    li $s2, 0xB98
    addu $s4, $zero, $zero
    blez $v1, 6f
     sw $v0, 0x54($sp)
    addiu $s6, $sp, 0x30
    addiu $fp, $sp, 0x10
    lw $s5, 0x54($sp)
    addu $s0, $s3, $zero
    addu $s7, $zero, $zero
1:
    addu $a0, $s6, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $fp, $zero
    addu $a1, $s6, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $s0, 0x4
    addu $a1, $fp, $zero
    jal memcpy
     li $a2, 0x20
    bne $s4, $zero, 2f
     li $s1, 0x4400
    li $s1, 0x5200
    li $v0, 0x9
    sh $v0, 0x50($s3)
    li $v0, 0x3C
    j 3f
     sh $v0, 0xCC($s3)
2:
    lw $a0, 0x0($s0)
    li $a1, 0x2
    li $v0, 0x12
    jal ActorSetFace
     sh $v0, 0x50($s0)
    li $v0, 0x78
    sh $v0, 0xCE($s3)
3:
    sll $v0, $s2, 16
    sra $s2, $v0, 16
    jal Sine
     addu $a0, $s2, $zero
    subu $s1, $zero, $s1
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x18($s0)
    jal Cosine
     addu $a0, $s2, $zero
    nop
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FFF
5:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    jal RandomNextSecond
     sw $v0, 0x20($s0)
    addiu $a0, $sp, 0x44
    addiu $a1, $s0, 0x18
    li $a2, 0xC
    lhu $v1, 0x50($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    li $v0, 0x800
    sb $zero, 0x5E($s0)
    sh $v0, 0x2C($s0)
    sh $v0, 0x2E($s0)
    jal memcpy
     sh $v1, 0x52($s0)
    lhu $a1, 0x2C($s0)
    jal TurnY
     addiu $a0, $sp, 0x10
    lw $a0, 0x44($sp)
    lw $a1, 0x4C($sp)
    jal DirectionOfLine
     addiu $s4, $s4, 0x1
    addu $s2, $v0, $zero
    addu $a0, $s6, $zero
    jal TurnY
     andi $a1, $s2, 0xFFFF
    addiu $a0, $sp, 0x10
    addu $a1, $s6, $zero
    jal XformJoin
     addiu $a2, $s0, 0x4
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s5)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s5)
    lbu $v0, 0x5C($s0)
    lw $a3, 0x54($sp)
    sll $v0, $v0, 1
    lui $v1, %hi(duo_rider_values)
    addu $v1, $v1, $v0
    lhu $v1, %lo(duo_rider_values)($v1)
    addiu $s5, $s5, 0x4
    addu $v0, $s7, $a3
    sh $v1, 0x418($v0)
    lbu $v0, 0xD5($s3)
    addiu $s0, $s0, 0x64
    slt $v0, $s4, $v0
    bne $v0, $zero, 1b
     addiu $s7, $s7, 0x2
6:
    lui $a0, %hi(DuoCrossRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DuoCrossRun)
    lw $ra, 0x84($sp)
    lw $fp, 0x80($sp)
    lw $s7, 0x7C($sp)
    lw $s6, 0x78($sp)
    lw $s5, 0x74($sp)
    lw $s4, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8002E8B4 DuoCrossRun
# WHAT IT DOES: Runs scene 7 until both have left the picture, then the task ends.
# HOW: Waits, then goes round as in DuoRaceRun at a set speed. The two timers for the voices run down once for each rider, so twice a frame.
# Entry: the task. Exit: the places, for the menu.
.section .text.DuoCrossRun, "ax", @progbits
.globl DuoCrossRun
DuoCrossRun:
    addiu $sp, $sp, -0xA0
    sw $s2, 0x80($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x9C($sp)
    sw $fp, 0x98($sp)
    sw $s7, 0x94($sp)
    sw $s6, 0x90($sp)
    sw $s5, 0x8C($sp)
    sw $s4, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    lbu $v1, 0xD5($s2)
    addu $s5, $zero, $zero
    blez $v1, 17f
     addu $s3, $zero, $zero
    addiu $fp, $sp, 0x20
    addiu $s7, $sp, 0x30
    addiu $s6, $sp, 0x50
    addu $s4, $v0, $zero
    addu $s1, $s2, $zero
1:
    addiu $a0, $sp, 0x30
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0x50
    addiu $a1, $s1, 0x4
    jal memcpy
     li $a2, 0x20
    lbu $v1, 0x5E($s1)
    li $t1, 0x1
    beq $v1, $t1, 4f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 2f
     li $t1, 0x2
    beq $v1, $zero, 3f
     nop
    j 11f
     nop
2:
    beql $v1, $t1, 11f
     addiu $s5, $s5, 0x1
    j 11f
     nop
3:
    lhu $v0, 0x5A($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x5A($s1)
    sll $v0, $v0, 16
    bne $v0, $zero, 11f
     li $t1, 0x1
    j 11f
     sb $t1, 0x5E($s1)
4:
    addu $a0, $fp, $zero
    addiu $a1, $s1, 0x18
    jal memcpy
     li $a2, 0xC
    addiu $a0, $sp, 0x10
    addu $a1, $fp, $zero
    jal memcpy
     li $a2, 0xC
    bne $s3, $zero, 5f
     li $a0, 0x4400
    li $a0, 0x5200
    j 6f
     li $v1, -0x28
5:
    li $v1, -0x18
6:
    lw $a3, 0x28($sp)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sra $a3, $a3, 8
    mult $v1, $a3
    mflo $a3
    nop
    nop
    div $zero, $a3, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 8f
     nop
    break 6
8:
    mflo $a3
    lw $v0, 0x20($sp)
    subu $v1, $zero, $v1
    sra $v0, $v0, 8
    mult $v1, $v0
    mflo $v1
    nop
    nop
    div $zero, $v1, $a0
    bne $a0, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $a0, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 10f
     nop
    break 6
10:
    mflo $v1
    addiu $a1, $sp, 0x10
    li $a2, 0xC
    lw $t0, 0x18($sp)
    lw $v0, 0x10($sp)
    addiu $a0, $s1, 0x18
    sll $a3, $a3, 12
    addu $v0, $v0, $a3
    sw $v0, 0x10($sp)
    sll $v1, $v1, 12
    addu $t0, $t0, $v1
    jal memcpy
     sw $t0, 0x18($sp)
11:
    lhu $v0, 0xCC($s2)
    beq $v0, $zero, 12f
     addiu $v0, $v0, -0x1
    sh $v0, 0xCC($s2)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 12f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0xF5
12:
    lhu $v0, 0xCE($s2)
    beq $v0, $zero, 13f
     addiu $v0, $v0, -0x1
    sh $v0, 0xCE($s2)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 13f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x10E
13:
    lbu $v1, 0x5E($s1)
    li $t1, 0x2
    beq $v1, $t1, 14f
     andi $v0, $s5, 0xFF
    lhu $a1, 0x2C($s1)
    jal TurnY
     addu $a0, $s7, $zero
    lw $a0, 0x18($s1)
    jal DirectionOfLine
     lw $a1, 0x20($s1)
    addu $a0, $s6, $zero
    addu $s0, $v0, $zero
    jal TurnY
     andi $a1, $s0, 0xFFFF
    addiu $a0, $sp, 0x64
    addiu $a1, $s1, 0x18
    jal memcpy
     li $a2, 0xC
    addu $a0, $s7, $zero
    addu $a1, $s6, $zero
    jal XformJoin
     addiu $a2, $s1, 0x4
    jal TownPersonShow
     addu $a0, $s1, $zero
    lw $v0, 0x18($s1)
    addiu $s0, $s0, -0x1001
    sw $v0, 0x408($s4)
    lw $v0, 0x20($s1)
    andi $s0, $s0, 0xFFFF
    sltiu $s0, $s0, 0x468
    beq $s0, $zero, 15f
     sw $v0, 0x410($s4)
    li $t1, 0x2
    j 15f
     sb $t1, 0x5E($s1)
14:
    bnel $v0, $v1, 16f
     addiu $s4, $s4, 0x4
    jal TaskEnd
     nop
15:
    addiu $s4, $s4, 0x4
16:
    lbu $v0, 0xD5($s2)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x64
17:
    lw $ra, 0x9C($sp)
    lw $fp, 0x98($sp)
    lw $s7, 0x94($sp)
    lw $s6, 0x90($sp)
    lw $s5, 0x8C($sp)
    lw $s4, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 8002EBB0 DuoStopForTalk
# WHAT IT DOES: Stops a scene for a talk with the player.
# HOW: Keeps each one's movement and face, sets the face for the talk, and lets it turn to the player if its place in the table says so.
# Entry: the task. Exit: nothing.
.section .text.DuoStopForTalk, "ax", @progbits
.globl DuoStopForTalk
DuoStopForTalk:
    addiu $sp, $sp, -0x30
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s4, 0x20($sp)
    li $s4, 0x3
    sw $s6, 0x28($sp)
    lui $s6, %hi(duo_talk_faces)
    addiu $s6, $s6, %lo(duo_talk_faces)
    sw $s5, 0x24($sp)
    lui $s5, %hi(duo_turns_to_player)
    addiu $s5, $s5, %lo(duo_turns_to_player)
    sw $s3, 0x1C($sp)
    addu $s3, $s2, $zero
    sw $s0, 0x10($sp)
    addu $s0, $s2, $zero
    sw $ra, 0x2C($sp)
1:
    lhu $v0, 0x50($s0)
    lw $a0, 0x0($s0)
    jal ActorGetFace
     sh $v0, 0x56($s0)
    sb $v0, 0x5F($s0)
    lbu $v0, 0xD4($s2)
    sltiu $v1, $s1, 0x1
    xori $v0, $v0, 0x1
    sltiu $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x9($v0)
    bne $v0, $s4, 2f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetFace
     li $a1, -0x1
    lui $v0, 0x24                        # 0x00240000
    sw $zero, 0x48($s0)
    sw $zero, 0x40($s0)
    j 5f
     sw $v0, 0x44($s0)
2:
    lbu $v1, 0xD4($s2)
    xori $v0, $s1, 0x1
    sltiu $v0, $v0, 0x1
    xori $v1, $v1, 0x6
    sltiu $v1, $v1, 0x1
    and $v1, $v1, $v0
    beq $v1, $zero, 3f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x9($v0)
    bne $v0, $s4, 3f
     li $a1, -0x1
    lw $a0, 0x0($s0)
    j 4f
     nop
3:
    lbu $v0, 0xD4($s2)
    lw $a0, 0x0($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    addu $v0, $v0, $s6
    lb $a1, 0x0($v0)
4:
    jal ActorSetFace
     nop
5:
    lbu $v0, 0xD4($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    addu $v0, $v0, $s5
    lbu $v0, 0x0($v0)
    beq $v0, $zero, 6f
     li $v0, 0x1
    sh $zero, 0x50($s0)
    j 7f
     sb $v0, 0xD0($s3)
6:
    lhu $v0, 0x2C($s0)
    sh $v0, 0x30($s0)
    sb $s4, 0xD0($s3)
7:
    addiu $s3, $s3, 0x1
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x2
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x64
    sb $zero, 0xD3($s2)
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
