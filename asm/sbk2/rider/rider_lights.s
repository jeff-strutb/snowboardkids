# What is seen on a rider for a moment: the light at the ends of his board
# when he leaves a jump, the light on his back, and the ring that goes up
# round him.

.set noreorder
.set noat
.set nomacro

# @routine 80051348 BoardLightsInit
# WHAT IT DOES: Starts the lights at the two ends of a rider's board.
# HOW: Keeps both places as offsets from the rider, so the lights go with him but do not turn. The number of tricks marked on the rider picks the palette.
# Entry: the lights, their rider already set. Exit: nothing.
.section .text.BoardLightsInit, "ax", @progbits
.globl BoardLightsInit
BoardLightsInit:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal EffectPicturesLoad
     addu $s0, $v0, $zero
    sw $v0, 0x4($s1)
    lw $v0, 0x44($s0)
    lw $a0, 0x0($s1)
    li $v1, 0xFF
    sb $v1, 0x22($s1)
    addiu $v0, $v0, 0x13C0
    sw $v0, 0x8($s1)
    lbu $v0, 0x22($s1)
    lw $v1, 0x8($s1)
    sb $v0, 0x42($s1)
    sw $v1, 0x28($s1)
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 2f
     addu $s2, $zero, $zero
    addu $s0, $s1, $zero
    li $s4, 0x48
    lui $s3, %hi(board_ends_backwards)
    addiu $s3, $s3, %lo(board_ends_backwards)
1:
    lw $a1, 0x0($s1)
    addu $a0, $s3, $zero
    addu $a2, $s1, $s4
    jal PointThroughXform
     addiu $a1, $a1, 0x3F8
    lw $v1, 0x0($s1)
    lw $v0, 0x48($s0)
    lw $v1, 0x434($v1)
    subu $v0, $v0, $v1
    sw $v0, 0x48($s0)
    lw $v1, 0x0($s1)
    lw $v0, 0x4C($s0)
    lw $v1, 0x438($v1)
    subu $v0, $v0, $v1
    sw $v0, 0x4C($s0)
    lw $v1, 0x0($s1)
    addiu $s4, $s4, 0xC
    lw $v0, 0x50($s0)
    lw $v1, 0x43C($v1)
    addiu $s3, $s3, 0xC
    addiu $s2, $s2, 0x1
    subu $v0, $v0, $v1
    sw $v0, 0x50($s0)
    slti $v0, $s2, 0x2
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
    j 4f
     nop
2:
    addu $s0, $s1, $zero
    li $s4, 0x48
    lui $s3, %hi(board_ends)
    addiu $s3, $s3, %lo(board_ends)
3:
    lw $a1, 0x0($s1)
    addu $a0, $s3, $zero
    addu $a2, $s1, $s4
    jal PointThroughXform
     addiu $a1, $a1, 0x3F8
    lw $v1, 0x0($s1)
    lw $v0, 0x48($s0)
    lw $v1, 0x434($v1)
    subu $v0, $v0, $v1
    sw $v0, 0x48($s0)
    lw $v1, 0x0($s1)
    lw $v0, 0x4C($s0)
    lw $v1, 0x438($v1)
    subu $v0, $v0, $v1
    sw $v0, 0x4C($s0)
    lw $v1, 0x0($s1)
    addiu $s4, $s4, 0xC
    lw $v0, 0x50($s0)
    lw $v1, 0x43C($v1)
    addiu $s3, $s3, 0xC
    addiu $s2, $s2, 0x1
    subu $v0, $v0, $v1
    sw $v0, 0x50($s0)
    slti $v0, $s2, 0x2
    bne $v0, $zero, 3b
     addiu $s0, $s0, 0xC
4:
    lw $v1, 0x0($s1)
    addu $s2, $zero, $zero
    li $v0, -0x1
    sh $zero, 0x60($s1)
    sh $v0, 0x62($s1)
5:
    lh $v0, 0xBAE($v1)
    srav $v0, $v0, $s2
    andi $v0, $v0, 0x1
    beq $v0, $zero, 6f
     addiu $s2, $s2, 0x1
    lhu $v0, 0x62($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x62($s1)
6:
    slti $v0, $s2, 0x8
    bne $v0, $zero, 5b
     nop
    lhu $v0, 0x62($s1)
    lui $a0, %hi(BoardLightsEnd)
    addiu $a0, $a0, %lo(BoardLightsEnd)
    addiu $v0, $v0, 0x15
    jal TaskSetEnd
     sh $v0, 0x62($s1)
    lui $a0, %hi(BoardLightsRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BoardLightsRun)
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8005152C BoardLightsRun
# WHAT IT DOES: Draws the lights at the ends of a rider's board.
# HOW: Eight pictures, one a frame, that are seen less and less; both lights show the same one.
# Entry: the lights. Exit: nothing.
.section .text.BoardLightsRun, "ax", @progbits
.globl BoardLightsRun
BoardLightsRun:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $a0, $s0, 0x8
    lw $a1, 0x4($s0)
    lh $a2, 0x60($s0)
    lh $a3, 0x62($s0)
    addu $s2, $v0, $zero
    jal WorldPictureSetFrameColours
     addiu $a2, $a2, 0x61
    lw $v0, 0x18($s0)
    lw $v1, 0x1C($s0)
    lbu $a0, 0x20($s0)
    lbu $a1, 0x21($s0)
    lw $a2, 0x0($s0)
    sw $v0, 0x38($s0)
    lw $v0, 0x48($s0)
    sw $v1, 0x3C($s0)
    sb $a0, 0x40($s0)
    sb $a1, 0x41($s0)
    lw $v1, 0x434($a2)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0xC($s0)
    lw $v0, 0x4C($s0)
    lw $v1, 0x438($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($s0)
    lw $v0, 0x50($s0)
    lw $v1, 0x43C($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s0)
    lw $v0, 0x54($s0)
    lw $v1, 0x434($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x2C($s0)
    lw $v0, 0x58($s0)
    lw $v1, 0x438($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x30($s0)
    lw $v0, 0x5C($s0)
    lw $v1, 0x43C($a0)
    addu $s1, $zero, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x34($s0)
    addu $a0, $s1, $zero
1:
    jal SmallFadedPictureShow
     addiu $a1, $s0, 0x8
    addu $a0, $s1, $zero
    jal SmallFadedPictureShow
     addiu $a1, $s0, 0x28
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s1, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 2f
     nop
    lbu $v1, 0x22($s0)
    lbu $a0, 0x42($s0)
    lhu $v0, 0x60($s0)
    addiu $v1, $v1, -0x14
    addiu $a0, $a0, -0x14
    addiu $v0, $v0, 0x1
    sh $v0, 0x60($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sb $v1, 0x22($s0)
    li $v1, 0x8
    bne $v0, $v1, 2f
     sb $a0, 0x42($s0)
    jal TaskEnd
     nop
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80051688 BoardLightsEnd
# WHAT IT DOES: Ends the lights at the ends of a rider's board.
# HOW: Gives their sheet back.
# Entry: the lights. Exit: nothing.
.section .text.BoardLightsEnd, "ax", @progbits
.globl BoardLightsEnd
BoardLightsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800516B4 BoardLightsMake
# WHAT IT DOES: Shows lights at the ends of a rider's board.
# HOW: Makes their task.
# Entry: the rider. Exit: nothing.
.section .text.BoardLightsMake, "ax", @progbits
.globl BoardLightsMake
BoardLightsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(BoardLightsInit)
    addiu $a0, $a0, %lo(BoardLightsInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xDD
    bnel $v0, $zero, 1f
     sw $s0, 0x0($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800516F4 BackLightInit
# WHAT IT DOES: Starts the light on a rider's back.
# HOW: Has a size of its own, not one of the race's.
# Entry: the light, its rider already set. Exit: nothing.
.section .text.BackLightInit, "ax", @progbits
.globl BackLightInit
BackLightInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal EffectPicturesLoad
     nop
    sw $v0, 0x4($s0)
    lw $a1, 0x4($s0)
    addiu $a0, $s0, 0x8
    lui $v0, %hi(back_light_corners)
    addiu $v0, $v0, %lo(back_light_corners)
    sw $v0, 0x8($s0)
    li $v0, 0xFF
    li $a2, 0x6A
    jal WorldPictureSetFrame
     sb $v0, 0x22($s0)
    lui $a0, %hi(BackLightEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(BackLightEnd)
    lui $a0, %hi(BackLightRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BackLightRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80051760 BackLightRun
# WHAT IT DOES: Draws the light on a rider's back.
# HOW: Finds the place on the turned part each frame; it is seen less and less and ends when a quarter is left.
# Entry: the light. Exit: nothing.
.section .text.BackLightRun, "ax", @progbits
.globl BackLightRun
BackLightRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a1, 0x0($s1)
    lui $a0, %hi(back_light_place)
    addiu $a0, $a0, %lo(back_light_place)
    addu $s0, $zero, $zero
    addu $s2, $v0, $zero
    addiu $a2, $s1, 0xC
    jal PointThroughXform
     addiu $a1, $a1, 0x164
    addu $a0, $s0, $zero
1:
    jal SmallFadedPictureShow
     addiu $a1, $s1, 0x8
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x22($s1)
    addiu $v0, $v0, -0x10
    sb $v0, 0x22($s1)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x40
    beq $v0, $zero, 2f
     nop
    jal TaskEnd
     nop
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80051800 BackLightEnd
# WHAT IT DOES: Ends the light on a rider's back.
# HOW: Gives its sheet back.
# Entry: the light. Exit: nothing.
.section .text.BackLightEnd, "ax", @progbits
.globl BackLightEnd
BackLightEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005182C BackLightMake
# WHAT IT DOES: Shows a light on a rider's back.
# HOW: Makes its task.
# Entry: the rider. Exit: nothing.
.section .text.BackLightMake, "ax", @progbits
.globl BackLightMake
BackLightMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(BackLightInit)
    addiu $a0, $a0, %lo(BackLightInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xDD
    bnel $v0, $zero, 1f
     sw $s0, 0x0($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005186C RiderRingInit
# WHAT IT DOES: Starts the ring round a rider.
# HOW: Loads the sheet.
# Entry: the ring, its rider, picture and kind already set. Exit: nothing.
.section .text.RiderRingInit, "ax", @progbits
.globl RiderRingInit
RiderRingInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(RiderRingEnd)
    addiu $a0, $a0, %lo(RiderRingEnd)
    jal TaskSetEnd
     sw $v0, 0xC0($s0)
    lui $a0, %hi(RiderRingSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(RiderRingSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800518AC RiderRingSetUp
# WHAT IT DOES: Sets the ring up a frame after it was made.
# HOW: Six pictures of one size. The two kinds start at different distances and are seen more or less.
# Entry: the ring. Exit: nothing.
.section .text.RiderRingSetUp, "ax", @progbits
.globl RiderRingSetUp
RiderRingSetUp:
    addiu $sp, $sp, -0x30
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $zero, $zero
    sw $s5, 0x24($sp)
    lui $s5, %hi(rider_ring_corners)
    addiu $s5, $s5, %lo(rider_ring_corners)
    sw $s4, 0x20($sp)
    li $s4, 0x90
    sw $s3, 0x1C($sp)
    li $s3, 0xF0
    sw $s0, 0x10($sp)
    addu $s0, $s1, $zero
    sw $ra, 0x28($sp)
1:
    lw $a1, 0xC0($s1)
    lb $a2, 0xD4($s1)
    jal WorldPictureSetFrame
     addu $a0, $s0, $zero
    sw $s5, 0x0($s0)
    lbu $v0, 0xD6($s1)
    bne $v0, $zero, 2f
     addiu $a0, $s1, 0xC8
    lui $a1, %hi(ring_growth)
    addiu $a1, $a1, %lo(ring_growth)
    jal memcpy
     li $a2, 0xC
    j 3f
     sb $s4, 0x1A($s0)
2:
    lui $a1, %hi(ground_ring_start)
    addiu $a1, $a1, %lo(ground_ring_start)
    jal memcpy
     li $a2, 0xC
    sb $s3, 0x1A($s0)
3:
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x6
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x20
    lui $a0, %hi(RiderRingRun)
    addiu $a0, $a0, %lo(RiderRingRun)
    jal TaskRunStep
     sb $zero, 0xD5($s1)
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80051978 RiderRingRun
# WHAT IT DOES: Makes the ring round a rider wider and draws it.
# HOW: Turns the offset by a sixth of a turn for each picture, and by how the rider lies. The picture changes every four frames; the ring ends after ten.
# Entry: the ring. Exit: nothing.
.section .text.RiderRingRun, "ax", @progbits
.globl RiderRingRun
RiderRingRun:
    addiu $sp, $sp, -0x80
    sw $s2, 0x68($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x7C($sp)
    sw $s6, 0x78($sp)
    sw $s5, 0x74($sp)
    sw $s4, 0x70($sp)
    sw $s3, 0x6C($sp)
    sw $s1, 0x64($sp)
    jal SceneMemory
     sw $s0, 0x60($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 6f
     addu $s3, $zero, $zero
    lw $v0, 0xC8($s2)
    lui $v1, %hi(ring_growth)
    lw $v1, %lo(ring_growth)($v1)
    addiu $s5, $sp, 0x20
    addu $v0, $v0, $v1
    sw $v0, 0xC8($s2)
    lw $v0, 0xCC($s2)
    lui $v1, %hi(ring_growth+0x4)
    lw $v1, %lo(ring_growth+0x4)($v1)
    addiu $s4, $sp, 0x40
    lui $s6, 0x8                         # 0x00080000
    addu $v0, $v0, $v1
    sw $v0, 0xCC($s2)
    lw $v0, 0xD0($s2)
    lui $v1, %hi(ring_growth+0x8)
    lw $v1, %lo(ring_growth+0x8)($v1)
    addu $s0, $s2, $zero
    addu $s1, $zero, $zero
    addu $v0, $v0, $v1
    sw $v0, 0xD0($s2)
1:
    addu $a0, $s5, $zero
    jal TurnY
     andi $a1, $s1, 0xFFFF
    lw $a1, 0xC4($s2)
    addu $a0, $s5, $zero
    addu $a2, $s4, $zero
    jal TurnJoin
     addiu $a1, $a1, 0x9F0
    addiu $a0, $s2, 0xC8
    addu $a1, $s4, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v1, 0xC4($s2)
    lw $v0, 0x10($sp)
    lw $v1, 0x434($v1)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s0)
    lw $v1, 0xC4($s2)
    lw $v0, 0x14($sp)
    lw $v1, 0x438($v1)
    addu $v0, $v0, $v1
    addu $v0, $v0, $s6
    sw $v0, 0x8($s0)
    lw $v1, 0xC4($s2)
    lw $v0, 0x18($sp)
    lw $v1, 0x43C($v1)
    addu $v0, $v0, $v1
    sw $v0, 0xC($s0)
    lbu $v0, 0xD6($s2)
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x1A($s0)
    j 3f
     addiu $v0, $v0, -0x9
2:
    lbu $v0, 0x1A($s0)
    addiu $v0, $v0, -0x15
3:
    sb $v0, 0x1A($s0)
    addiu $s0, $s0, 0x20
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x6
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x555
    lbu $a2, 0xD5($s2)
    andi $v0, $a2, 0x1
    bne $v0, $zero, 5f
     addu $a0, $s2, $zero
    lw $a1, 0xC0($s2)
    li $s3, 0x1
    lb $v0, 0xD4($s2)
    sll $a2, $a2, 24
    sra $a2, $a2, 26
    jal WorldPictureSetFrame
     addu $a2, $v0, $a2
    addiu $v1, $s2, 0x20
4:
    lw $v0, 0x10($s2)
    sw $v0, 0x10($v1)
    lw $v0, 0x14($s2)
    sw $v0, 0x14($v1)
    lbu $v0, 0x18($s2)
    sb $v0, 0x18($v1)
    lbu $v0, 0x19($s2)
    addiu $s3, $s3, 0x1
    sb $v0, 0x19($v1)
    slti $v0, $s3, 0x6
    bne $v0, $zero, 4b
     addiu $v1, $v1, 0x20
5:
    lbu $v0, 0xD5($s2)
    li $v1, 0xA
    addiu $v0, $v0, 0x1
    sb $v0, 0xD5($s2)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    bne $v0, $v1, 6f
     addu $s3, $zero, $zero
    jal TaskEnd
     nop
6:
    addu $s1, $zero, $zero
7:
    addu $s0, $s2, $zero
8:
    addu $a0, $s3, $zero
    jal FadedPictureShow
     addu $a1, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x6
    bne $v0, $zero, 8b
     addiu $s0, $s0, 0x20
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x4
    bne $v0, $zero, 7b
     addu $s1, $zero, $zero
    lw $ra, 0x7C($sp)
    lw $s6, 0x78($sp)
    lw $s5, 0x74($sp)
    lw $s4, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80051B8C RiderRingEnd
# WHAT IT DOES: Ends the ring round a rider.
# HOW: Gives its sheet back.
# Entry: the ring. Exit: nothing.
.section .text.RiderRingEnd, "ax", @progbits
.globl RiderRingEnd
RiderRingEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0xC0($s0)
    sw $v0, 0xC0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80051BB8 RiderRingMakeLight
# WHAT IT DOES: Shows a faint ring that goes up round a rider.
# HOW: Makes its task.
# Entry: the rider. Exit: nothing.
.section .text.RiderRingMakeLight, "ax", @progbits
.globl RiderRingMakeLight
RiderRingMakeLight:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(RiderRingInit)
    addiu $a0, $a0, %lo(RiderRingInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xE7
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     li $v0, 0x12
    sw $s0, 0xC4($v1)
    sb $v0, 0xD4($v1)
    sb $zero, 0xD6($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80051C08 RiderRingMakeGround
# WHAT IT DOES: Shows a ring of what a rider hits with his board.
# HOW: The kind of ground picks the picture; ground that throws nothing up gives snow.
# Entry: the rider, the kind of ground. Exit: nothing.
.section .text.RiderRingMakeGround, "ax", @progbits
.globl RiderRingMakeGround
RiderRingMakeGround:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lui $s0, %hi(ground_spray_pictures)
    addu $s0, $s0, $a1
    lbu $s0, %lo(ground_spray_pictures)($s0)
    li $v0, 0xFF
    bne $s0, $v0, 1f
     addu $s1, $a0, $zero
    li $s0, 0xD
1:
    lui $a0, %hi(RiderRingInit)
    addiu $a0, $a0, %lo(RiderRingInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE7
    addu $v1, $v0, $zero
    beq $v1, $zero, 2f
     li $v0, 0x1
    sw $s1, 0xC4($v1)
    sb $s0, 0xD4($v1)
    sb $v0, 0xD6($v1)
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
