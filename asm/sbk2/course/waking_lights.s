# Eight pictures along course 9 that light up two by two as the riders
# come nearer, and the sound that goes with it.

.set noreorder
.set noat
.set nomacro

# @routine 8B0BC13C WakingLightsLoad
# WHAT IT DOES: Loads the pictures of the lights.
# HOW: They are in the course's own file.
# Entry: the task. Exit: nothing.
.section .text.WakingLightsLoad, "ax", @progbits
.globl WakingLightsLoad
WakingLightsLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadSecondFile
     li $a0, 0x9
    lui $a0, %hi(WakingLightsEnd)
    addiu $a0, $a0, %lo(WakingLightsEnd)
    sw $v0, 0x4($s0)
    jal TaskSetEnd
     sw $zero, 0x0($s0)
    lui $a0, %hi(WakingLightsPlace)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WakingLightsPlace)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BC184 WakingLightsPlace
# WHAT IT DOES: Puts the eight lights in their places.
# HOW: Makes a matrix for each.
# Entry: the task. Exit: nothing.
.section .text.WakingLightsPlace, "ax", @progbits
.globl WakingLightsPlace
WakingLightsPlace:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    li $a0, 0x200
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal TaskGetBlock
     sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
    lui $s3, %hi(ground_pull_x)
    addiu $s3, $s3, %lo(ground_pull_x)
    lui $s1, %hi(waking_light_places)
    addiu $s1, $s1, %lo(waking_light_places)
    sw $v0, 0x0($s2)
    addu $a0, $s3, $zero
1:
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    addiu $a0, $s3, -0x14
    addiu $s1, $s1, 0xC
    lw $v0, 0x0($s2)
    sll $a1, $s0, 6
    addiu $s0, $s0, 0x1
    jal MatrixFromXform
     addu $a1, $v0, $a1
    slti $v0, $s0, 0x8
    bne $v0, $zero, 1b
     addu $a0, $s3, $zero
    lui $a0, %hi(WakingLightsRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WakingLightsRun)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8B0BC220 WakingLightsRun
# WHAT IT DOES: Lights as many as the riders have come to and has them drawn.
# HOW: Of the riders on the pieces of ground 7 to 11 the furthest counts: 7 lights two, 8 four, 9 six, 10 and 11 all.
# Entry: the task. Exit: nothing.
.section .text.WakingLightsRun, "ax", @progbits
.globl WakingLightsRun
WakingLightsRun:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v1, 0x5E($v0)
    addu $a1, $zero, $zero
    blez $v1, 4f
     addu $s0, $zero, $zero
    addu $a2, $v1, $zero
    lw $a0, 0x10($v0)
1:
    lhu $v1, 0xB94($a0)
    addiu $v0, $v1, -0x7
    sltiu $v0, $v0, 0x5
    beql $v0, $zero, 3f
     addiu $s0, $s0, 0x1
    andi $v1, $v1, 0xFFFF
    slt $v0, $a1, $v1
    bnel $v0, $zero, 2f
     addu $a1, $v1, $zero
2:
    addiu $s0, $s0, 0x1
3:
    slt $v0, $s0, $a2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xBE8
4:
    slti $v0, $a1, 0x7
    xori $v0, $v0, 0x1
    sll $v1, $v0, 1
    slti $v0, $a1, 0x8
    beql $v0, $zero, 5f
     li $v1, 0x4
5:
    slti $v0, $a1, 0x9
    beql $v0, $zero, 6f
     li $v1, 0x6
6:
    slti $v0, $a1, 0xA
    beql $v0, $zero, 7f
     li $v1, 0x8
7:
    beq $v1, $zero, 9f
     addu $s0, $zero, $zero
    li $a0, 0x8
    addu $v0, $s1, $s0
8:
    sb $a0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v1
    bne $v0, $zero, 8b
     addu $v0, $s1, $s0
9:
    addu $s0, $v1, $zero
    slti $v0, $s0, 0x8
    beq $v0, $zero, 11f
     li $v1, 0x9
    addu $v0, $s1, $s0
10:
    sb $v1, 0x8($v0)
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x8
    bne $v0, $zero, 10b
     addu $v0, $s1, $s0
11:
    addu $s0, $zero, $zero
    andi $a0, $s0, 0xFFFF
12:
    li $a1, 0x4
    lui $a2, %hi(WakingLightsDraw)
    addiu $a2, $a2, %lo(WakingLightsDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 12b
     andi $a0, $s0, 0xFFFF
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8B0BC340 WakingLightsEnd
# WHAT IT DOES: Gives back the memory of the lights.
# HOW: Frees the matrices and the pictures.
# Entry: the task. Exit: nothing.
.section .text.WakingLightsEnd, "ax", @progbits
.globl WakingLightsEnd
WakingLightsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BC378 WakingLightsDraw
# WHAT IT DOES: Draws the lights one view can see.
# HOW: A picture is loaded only when it differs from the one before.
# Entry: the task. Exit: nothing.
.section .text.WakingLightsDraw, "ax", @progbits
.globl WakingLightsDraw
WakingLightsDraw:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    addiu $sp, $sp, -0x40
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x2C($sp)
    li $s3, -0x1
    sw $s0, 0x20($sp)
    addu $s0, $zero, $zero
    sw $s6, 0x38($sp)
    lui $s6, 0xE600                      # 0xE6000000
    sw $s5, 0x34($sp)
    lui $s5, 0x700                       # 0x07000000
    sw $s4, 0x30($sp)
    lui $s4, 0xE700                      # 0xE7000000
    sw $s1, 0x24($sp)
    addu $s1, $zero, $zero
    li $v0, -0x1
    sw $ra, 0x3C($sp)
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($v1)
1:
    lui $a0, %hi(waking_light_places)
    addiu $a0, $a0, %lo(waking_light_places)
    jal PlaceTooFar
     addu $a0, $s1, $a0
    bnel $v0, $zero, 9f
     addiu $s0, $s0, 0x1
    addu $v0, $s2, $s0
    lbu $v0, 0x8($v0)
    beql $v0, $s3, 8f
     lui $v0, 0xDA38                      # 0xDA380000
    addu $s3, $v0, $zero
    lw $a0, 0x4($s2)
    addu $a1, $s3, $zero
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0x708                       # 0x07080200
    lui $v0, 0xFD50                      # 0xFD500000
    ori $a0, $a0, 0x200
    sw $v0, 0x0($v1)
    lw $a1, 0x10($sp)
    li $a2, 0x800
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($v1)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    sw $a0, 0xC($v1)
    sw $s6, 0x10($v1)
    sw $zero, 0x14($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x4($v1)
    lhu $a1, 0x18($sp)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v1, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    srl $a0, $a1, 4
    beq $a0, $zero, 2f
     addu $a3, $v0, $zero
    addiu $a2, $a0, 0x7FF
2:
    lhu $v0, 0x1A($sp)
    mult $a1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 3f
     li $v1, 0x7FF
3:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 6f
     or $a1, $v0, $s5
    div $zero, $a2, $a0
    bne $a0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 5f
     nop
    break 6
5:
    mflo $v0
    nop
    nop
    j 7f
     andi $v0, $v0, 0xFFF
6:
    andi $v0, $a2, 0xFFF
7:
    or $v0, $a1, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v0, 0x4($a3)
    sw $s4, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v0, 0x18($sp)
    lui $a3, 0xF500                      # 0xF5000100
    ori $a3, $a3, 0x100
    sw $v1, 0xC($a1)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lhu $v1, 0x18($sp)
    lhu $a0, 0x1A($sp)
    lui $a2, 0x703                       # 0x07030000
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x14($a1)
    lw $v1, 0x14($sp)
    ori $a2, $a2, 0xC000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x24($a1)
    sw $a3, 0x28($a1)
    sw $s5, 0x2C($a1)
    sw $s6, 0x30($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $a2, 0x3C($a1)
    sw $s4, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lui $v0, 0xDA38                      # 0xDA380003
8:
    ori $v0, $v0, 0x3
    lui $a2, 0xDA38                      # 0xDA380001
    ori $a2, $a2, 0x1
    lui $a3, 0x100                       # 0x01004008
    ori $a3, $a3, 0x4008
    lui $t1, 0x600                       # 0x06000604
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a1, %hi(view_turn_matrix)
    lw $a1, %lo(view_turn_matrix)($a1)
    ori $t1, $t1, 0x604
    lui $t0, 0x4                         # 0x00040200
    sw $v0, 0x0($v1)
    lw $a0, 0x0($s2)
    ori $t0, $t0, 0x200
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, %hi(waking_light_corners)
    addiu $v0, $v0, %lo(waking_light_corners)
    sw $v0, 0x14($v1)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $s0, 6
    sw $a2, 0x8($v1)
    sw $a1, 0xC($v1)
    sw $a3, 0x10($v1)
    sw $t1, 0x18($v1)
    sw $t0, 0x1C($v1)
    addu $a0, $a0, $v0
    sw $a0, 0x4($v1)
    addiu $s0, $s0, 0x1
9:
    slti $v0, $s0, 0x8
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xC
    lw $ra, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8B0BC72C WakingLightsSoundStart
# WHAT IT DOES: Starts the task that plays the sound of the lights.
# HOW: Waits for the first lap.
# Entry: the task. Exit: nothing.
.section .text.WakingLightsSoundStart, "ax", @progbits
.globl WakingLightsSoundStart
WakingLightsSoundStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sh $zero, 0x0($a0)
    lui $a0, %hi(WakingLightsSoundRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WakingLightsSoundRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BC750 WakingLightsSoundRun
# WHAT IT DOES: Plays a sound when the first player of a lap comes to the lights.
# HOW: The pieces of ground 7 to 10 count; once a lap.
# Entry: the task. Exit: nothing.
.section .text.WakingLightsSoundRun, "ax", @progbits
.globl WakingLightsSoundRun
WakingLightsSoundRun:
    addiu $sp, $sp, -0x38
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0x5F($s2)
    blez $v0, 3f
     addu $s0, $zero, $zero
    addu $s1, $zero, $zero
1:
    lw $v0, 0x10($s2)
    lh $v1, 0x0($s3)
    addu $a0, $s1, $v0
    lbu $v0, 0xBC5($a0)
    bne $v0, $v1, 2f
     addu $a1, $v1, $zero
    lhu $v0, 0xB94($a0)
    addiu $v0, $v0, -0x7
    sltiu $v0, $v0, 0x4
    beq $v0, $zero, 2f
     addiu $v0, $a1, 0x1
    sh $v0, 0x0($s3)
    li $a0, 0xC
    jal SoundOnceFullEcho
     li $a1, 0x6
2:
    lbu $v0, 0x5F($s2)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xBE8
3:
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38
