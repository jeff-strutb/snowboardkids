# The ghosts of course 9: they rise from the ground in two rooms when
# a rider comes in, drift about and hang on to whom they touch.

.set noreorder
.set noat
.set nomacro

# @routine 8B0BB2B0 ClingingGhostDraw
# WHAT IT DOES: Draws a ghost.
# HOW: Runs through a list of pictures with their times; a time of 0 ends the list and it starts over.
# Entry: the ghost. Exit: nothing.
.section .text.ClingingGhostDraw, "ax", @progbits
.globl ClingingGhostDraw
ClingingGhostDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lhu $v0, 0x40($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x40($s1)
    sll $v0, $v0, 16
    bne $v0, $zero, 2f
     addiu $a0, $s1, 0x8
    lh $v0, 0x44($s1)
    lw $a1, 0x0($s1)
    sll $v0, $v0, 1
    lui $a2, %hi(ghost_pictures+0x1)
    addu $a2, $a2, $v0
    lb $a2, %lo(ghost_pictures+0x1)($a2)
    jal WorldPictureSetFrame
     addiu $a0, $s1, 0x4
    lh $v1, 0x44($s1)
    lhu $v0, 0x44($s1)
    sll $v1, $v1, 1
    lui $at, %hi(ghost_pictures)
    addu $at, $at, $v1
    lbu $v1, %lo(ghost_pictures)($at)
    addiu $v0, $v0, 0x1
    sh $v0, 0x44($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 15
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    sh $v1, 0x40($s1)
    lui $at, %hi(ghost_pictures)
    addu $at, $at, $v0
    lb $v0, %lo(ghost_pictures)($at)
    beql $v0, $zero, 1f
     sh $zero, 0x44($s1)
1:
    addiu $a0, $s1, 0x8
2:
    addiu $a1, $s1, 0x24
    jal memcpy
     li $a2, 0xC
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
3:
    jal FadedPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8B0BB388 ClingingGhostStart
# WHAT IT DOES: Starts a ghost, unseen at first.
# HOW: Its speed and direction come from chance. It lives for 60 frames.
# Entry: the ghost, its room and place filled in. Exit: nothing.
.section .text.ClingingGhostStart, "ax", @progbits
.globl ClingingGhostStart
ClingingGhostStart:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x20($sp)
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    lui $a1, %hi(ghost_no_speed)
    addiu $a1, $a1, %lo(ghost_no_speed)
    sw $ra, 0x28($sp)
    jal memcpy
     li $a2, 0xC
    jal SceneMemory
     nop
    jal EffectPicturesLoad
     nop
    sw $v0, 0x0($s1)
    lui $v0, %hi(ghost_corners)
    addiu $v0, $v0, %lo(ghost_corners)
    sw $v0, 0x4($s1)
    jal RandomNext
     sb $zero, 0x1E($s1)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 10
    lui $v1, 0x2                         # 0x00020000
    addu $v0, $v0, $v1
    jal RandomNext
     sw $v0, 0x18($sp)
    andi $v0, $v0, 0xFF
    addu $a0, $s0, $zero
    sll $a1, $v0, 5
    jal PointTurnY
     addiu $a2, $s1, 0x30
    lh $v0, 0x3C($s1)
    bne $v0, $zero, 1f
     li $v0, 0x58
    li $v0, 0x1A
1:
    sh $v0, 0x3E($s1)
    lui $a0, %hi(ClingingGhostEnd)
    addiu $a0, $a0, %lo(ClingingGhostEnd)
    li $v0, 0x1
    sh $v0, 0x40($s1)
    li $v0, 0x3C
    sh $zero, 0x44($s1)
    jal TaskSetEnd
     sh $v0, 0x42($s1)
    lui $a0, %hi(ClingingGhostAppear)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ClingingGhostAppear)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8B0BB45C ClingingGhostEnd
# WHAT IT DOES: Gives back the pictures of a ghost.
# HOW: Frees them.
# Entry: the ghost. Exit: nothing.
.section .text.ClingingGhostEnd, "ax", @progbits
.globl ClingingGhostEnd
ClingingGhostEnd:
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

# @routine 8B0BB488 ClingingGhostMove
# WHAT IT DOES: Moves a ghost over the floor and tells when it must go.
# HOW: It must go when it leaves the floor of its room, touches a wall or its time is up.
# Entry: the ghost. Exit: 1 if it must go, else 0 (always 0 while the race is paused).
.section .text.ClingingGhostMove, "ax", @progbits
.globl ClingingGhostMove
ClingingGhostMove:
    addiu $sp, $sp, -0x48
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 5f
     addu $s3, $zero, $zero
    addiu $s1, $s1, 0x30
    addu $a0, $s1, $zero
    lhu $a1, 0x3E($s2)
    lw $v0, 0x24($s2)
    lw $a3, 0x30($s2)
    lw $v1, 0x2C($s2)
    lw $t0, 0x38($s2)
    addiu $s0, $s2, 0x24
    addu $a2, $s0, $zero
    addu $v0, $v0, $a3
    addu $v1, $v1, $t0
    sw $v0, 0x24($s2)
    jal GroundCellFind
     sw $v1, 0x2C($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x8                         # 0x00080000
    sh $v0, 0x3E($s2)
    addiu $v0, $sp, 0x18
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    addu $a0, $s1, $zero
    lhu $a1, 0x3E($s2)
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lh $a0, 0x3C($s2)
    lui $v1, 0x18                        # 0x00180000
    addu $v0, $v0, $v1
    bne $a0, $zero, 1f
     sw $v0, 0x28($s2)
    lh $v0, 0x3E($s2)
    xori $v0, $v0, 0x1A
    j 2f
     sltu $s3, $zero, $v0
1:
    lhu $v0, 0x3E($s2)
    addiu $v0, $v0, -0x58
    sltiu $v0, $v0, 0x2
    beql $v0, $zero, 2f
     li $s3, 0x1
2:
    lw $v0, 0x18($sp)
    bnel $v0, $zero, 3f
     li $s3, 0x1
    lw $v0, 0x20($sp)
    bnel $v0, $zero, 3f
     li $s3, 0x1
3:
    lh $v0, 0x42($s2)
    bne $v0, $zero, 4f
     addu $v1, $v0, $zero
    j 5f
     li $s3, 0x1
4:
    addiu $v0, $v1, -0x1
    sh $v0, 0x42($s2)
5:
    addu $v0, $s3, $zero
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8B0BB5B0 ClingingGhostAppear
# WHAT IT DOES: A ghost comes into sight.
# HOW: Its alpha rises by 16 a frame to 0xE0.
# Entry: the ghost. Exit: nothing.
.section .text.ClingingGhostAppear, "ax", @progbits
.globl ClingingGhostAppear
ClingingGhostAppear:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($s0)
    li $v1, 0xE0
    addiu $v0, $v0, 0x10
    sb $v0, 0x1E($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 1f
     li $v0, 0x1
    lui $a0, %hi(ClingingGhostDrift)
    addiu $a0, $a0, %lo(ClingingGhostDrift)
    jal TaskSetStep
     sb $v0, 0x46($s0)
1:
    jal ClingingGhostMove
     addu $a0, $s0, $zero
    beq $v0, $zero, 2f
     nop
    lui $a0, %hi(ClingingGhostFade)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ClingingGhostFade)
2:
    jal ClingingGhostDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BB620 ClingingGhostDrift
# WHAT IT DOES: A ghost drifts about, flickering, until it touches a rider or must go.
# HOW: Its alpha swings between 0x40 and 0xE0. At most three ghosts hang on to one rider.
# Entry: the ghost. Exit: nothing.
.section .text.ClingingGhostDrift, "ax", @progbits
.globl ClingingGhostDrift
ClingingGhostDrift:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0x46($s0)
    beq $v0, $zero, 1f
     nop
    lbu $v0, 0x1E($s0)
    addiu $v0, $v0, -0x10
    sb $v0, 0x1E($s0)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x41
    bnel $v0, $zero, 2f
     sb $zero, 0x46($s0)
    j 2f
     nop
1:
    lbu $v0, 0x1E($s0)
    addiu $v0, $v0, 0x10
    sb $v0, 0x1E($s0)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0xE0
    bne $v0, $zero, 2f
     li $v0, 0x1
    sb $v0, 0x46($s0)
2:
    jal ClingingGhostMove
     addu $a0, $s0, $zero
    beq $v0, $zero, 3f
     addiu $a0, $s0, 0x24
    lui $a0, %hi(ClingingGhostFade)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ClingingGhostFade)
    addiu $a0, $s0, 0x24
3:
    li $a1, -0x1
    jal TouchFindHit
     lui $a2, 0x10                        # 0x00100000
    addu $a0, $v0, $zero
    beq $a0, $zero, 5f
     nop
    lbu $v0, 0xBCF($a0)
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 4f
     nop
    jal HauntingGhostSetOn
     nop
4:
    lui $a0, %hi(ClingingGhostFade)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ClingingGhostFade)
5:
    jal ClingingGhostDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BB6F4 ClingingGhostFade
# WHAT IT DOES: A ghost fades away.
# HOW: The task ends when its alpha is 0.
# Entry: the ghost. Exit: nothing.
.section .text.ClingingGhostFade, "ax", @progbits
.globl ClingingGhostFade
ClingingGhostFade:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($s0)
    addiu $v0, $v0, -0x10
    sb $v0, 0x1E($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 1f
     nop
    jal TaskEnd
     nop
    j 2f
     nop
1:
    jal ClingingGhostMove
     addu $a0, $s0, $zero
    jal ClingingGhostDraw
     addu $a0, $s0, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BB74C ClingingGhostMakerStart
# WHAT IT DOES: Starts the task that makes the ghosts.
# HOW: The first one may come after 20 frames.
# Entry: the task. Exit: nothing.
.section .text.ClingingGhostMakerStart, "ax", @progbits
.globl ClingingGhostMakerStart
ClingingGhostMakerStart:
    addiu $sp, $sp, -0x18
    li $v0, 0x14
    sw $ra, 0x10($sp)
    sh $zero, 0x0($a0)
    sh $v0, 0x2($a0)
    lui $a0, %hi(ClingingGhostMakerRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ClingingGhostMakerRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BB778 ClingingGhostMakerRun
# WHAT IT DOES: Makes ghosts in the rooms the riders are in.
# HOW: Looks at the two rooms in turn. If any rider is in or near the room, a ghost starts at one of its eight places.
# Entry: the task. Exit: nothing.
.section .text.ClingingGhostMakerRun, "ax", @progbits
.globl ClingingGhostMakerRun
ClingingGhostMakerRun:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $a1, $v0, $zero
    lbu $v0, 0x76($a1)
    bne $v0, $zero, 8f
     nop
    lh $v0, 0x2($s1)
    bne $v0, $zero, 7f
     addu $v1, $v0, $zero
    lbu $v0, 0x5E($a1)
    blez $v0, 6f
     addu $v1, $zero, $zero
    lh $a3, 0x0($s1)
    addu $a2, $v0, $zero
    addu $a0, $zero, $zero
1:
    bne $a3, $zero, 2f
     nop
    lw $v0, 0x10($a1)
    addu $v0, $a0, $v0
    lhu $v0, 0xB94($v0)
    addiu $v0, $v0, -0x18
    j 3f
     sltiu $v0, $v0, 0x6
2:
    lw $v0, 0x10($a1)
    addu $v0, $a0, $v0
    lhu $v0, 0xB94($v0)
    addiu $v0, $v0, -0x53
    sltiu $v0, $v0, 0x8
3:
    bne $v0, $zero, 4f
     nop
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xBE8
4:
    lbu $v0, 0x5E($a1)
    slt $v0, $v1, $v0
    beq $v0, $zero, 6f
     addu $a1, $zero, $zero
    lui $a0, %hi(ClingingGhostStart)
    addiu $a0, $a0, %lo(ClingingGhostStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xDC
    addu $s0, $v0, $zero
    beq $s0, $zero, 6f
     nop
    lh $v0, 0x0($s1)
    bne $v0, $zero, 5f
     li $v0, 0x1
    jal RandomNext
     sh $zero, 0x3C($s0)
    andi $v1, $v0, 0x7
    sll $v0, $v1, 3
    lui $v1, %hi(ghost_first_room)
    addu $v1, $v1, $v0
    lw $v1, %lo(ghost_first_room)($v1)
    sw $v1, 0x24($s0)
    lui $at, %hi(ghost_first_room+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(ghost_first_room+0x4)($at)
    j 6f
     sw $v0, 0x2C($s0)
5:
    jal RandomNext
     sh $v0, 0x3C($s0)
    andi $v1, $v0, 0x7
    sll $v1, $v1, 3
    lui $v0, %hi(ghost_second_room)
    addu $v0, $v0, $v1
    lw $v0, %lo(ghost_second_room)($v0)
    sw $v0, 0x24($s0)
    lui $v0, %hi(ghost_second_room+0x4)
    addu $v0, $v0, $v1
    lw $v0, %lo(ghost_second_room+0x4)($v0)
    sw $v0, 0x2C($s0)
6:
    lhu $v0, 0x0($s1)
    li $v1, 0x4
    sh $v1, 0x2($s1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    j 8f
     sh $v0, 0x0($s1)
7:
    addiu $v0, $v1, -0x1
    sh $v0, 0x2($s1)
8:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30
