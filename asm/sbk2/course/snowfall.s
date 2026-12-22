# The snow that falls round each camera.

.set noreorder
.set noat
.set nomacro

# @routine 80041010 SnowfallInit
# WHAT IT DOES: Starts the snow of one view.
# HOW: Loads the sheet of course 11 and takes memory for the flakes.
# Entry: its work, with the count. Exit: nothing.
.section .text.SnowfallInit, "ax", @progbits
.globl SnowfallInit
SnowfallInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadSecondFile
     li $a0, 0xB
    lh $v1, 0x1A($s0)
    sw $v0, 0x0($s0)
    sll $a0, $v1, 3
    subu $a0, $a0, $v1
    jal TaskGetBlock
     sll $a0, $a0, 3
    lui $a0, %hi(SnowfallFree)
    addiu $a0, $a0, %lo(SnowfallFree)
    jal TaskSetEnd
     sw $v0, 0x4($s0)
    lui $a0, %hi(SnowfallStrew)
    jal TaskRunStep
     addiu $a0, $a0, %lo(SnowfallStrew)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004106C SnowfallStrew
# WHAT IT DOES: Strews the flakes about.
# HOW: Each gets a place in the cube and a speed of its own down, by chance; all drift the same way.
# Entry: its work. Exit: nothing.
.section .text.SnowfallStrew, "ax", @progbits
.globl SnowfallStrew
SnowfallStrew:
    addiu $sp, $sp, -0x30
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x1A($s1)
    blez $v0, 2f
     addu $s2, $zero, $zero
    lui $s3, 0x4                         # 0x00040000
    lui $s4, %hi(snowflake_quad)
    addiu $s4, $s4, %lo(snowflake_quad)
    addu $s0, $zero, $zero
1:
    jal RandomNext
     addiu $s2, $s2, 0x1
    lw $v1, 0x4($s1)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 17
    addu $v1, $s0, $v1
    jal RandomNext
     sw $v0, 0x20($v1)
    lw $v1, 0x4($s1)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 17
    addu $v1, $s0, $v1
    jal RandomNext
     sw $v0, 0x24($v1)
    lw $v1, 0x4($s1)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 17
    addu $v1, $s0, $v1
    sw $v0, 0x28($v1)
    lw $v0, 0x4($s1)
    addu $v0, $s0, $v0
    jal RandomNext
     sw $s3, 0x2C($v0)
    lw $v1, 0x4($s1)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 8
    subu $v0, $zero, $v0
    subu $v0, $v0, $s3
    addu $v1, $s0, $v1
    sw $v0, 0x30($v1)
    lw $v0, 0x4($s1)
    addu $v0, $s0, $v0
    sw $zero, 0x34($v0)
    lw $a0, 0x4($s1)
    lw $a1, 0x0($s1)
    addu $a2, $zero, $zero
    jal WorldPictureSetFrame
     addu $a0, $a0, $s0
    lw $v0, 0x4($s1)
    addu $v0, $s0, $v0
    sw $s4, 0x0($v0)
    lh $v0, 0x1A($s1)
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x38
2:
    lw $a1, 0x8($s1)
    addiu $a0, $s1, 0xC
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x134
    lui $a0, %hi(SnowfallRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(SnowfallRun)
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004119C SnowfallRun
# WHAT IT DOES: Lets the snow of one view fall for a frame and draws it.
# HOW: The flakes live in a cube round the camera. The camera's own way is taken off their place, and the place is cut to the cube's size, so
#   that a flake that leaves on one side comes back on the other. One that reaches the bottom starts again at the top elsewhere.
# Entry: its work. Exit: nothing.
.section .text.SnowfallRun, "ax", @progbits
.globl SnowfallRun
SnowfallRun:
    addiu $sp, $sp, -0x38
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lh $v0, 0x1A($s0)
    li $s3, 0x1
    blez $v0, 4f
     addu $s2, $zero, $zero
    lui $s4, 0x1FF                       # 0x01FFFFFF
    ori $s4, $s4, 0xFFFF
    lui $s5, 0xFF00                      # 0xFF000000
    addu $s1, $zero, $zero
1:
    lbu $v0, 0x1C($s0)
    beq $v0, $zero, 2f
     nop
    jal SceneMemory
     nop
    lbu $v0, 0x76($v0)
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $s3, $s3, $v0
2:
    beq $s3, $zero, 3f
     nop
    lw $a0, 0x4($s0)
    addu $a0, $s1, $a0
    lw $v0, 0x20($a0)
    lw $v1, 0x2C($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x20($a0)
    lw $a0, 0x4($s0)
    addu $a0, $s1, $a0
    lw $v0, 0x24($a0)
    lw $v1, 0x30($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x24($a0)
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    lw $v0, 0x24($v0)
    bgez $v0, 3f
     nop
    jal RandomNext
     nop
    lw $v1, 0x4($s0)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 17
    addu $v1, $s1, $v1
    sw $v0, 0x20($v1)
    lw $v0, 0x4($s0)
    lui $v1, 0x200                       # 0x02000000
    addu $v0, $s1, $v0
    jal RandomNext
     sw $v1, 0x24($v0)
    lw $v1, 0x4($s0)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 17
    addu $v1, $s1, $v1
    jal RandomNext
     sw $v0, 0x28($v1)
    lw $a0, 0x4($s0)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 8
    lui $v1, 0xFFFC                      # 0xFFFC0000
    subu $v1, $v1, $v0
    addu $a0, $s1, $a0
    sw $v1, 0x30($a0)
3:
    lw $a1, 0x4($s0)
    lw $v0, 0x8($s0)
    lw $a0, 0xC($s0)
    addu $a1, $s1, $a1
    lw $v1, 0x134($v0)
    lw $v0, 0x20($a1)
    subu $v1, $v1, $a0
    subu $v0, $v0, $v1
    sw $v0, 0x20($a1)
    lw $v1, 0x4($s0)
    addu $v1, $s1, $v1
    lw $v0, 0x20($v1)
    and $v0, $v0, $s4
    sw $v0, 0x20($v1)
    lw $a1, 0x4($s0)
    lw $v0, 0x8($s0)
    lw $a0, 0x14($s0)
    addu $a1, $s1, $a1
    lw $v1, 0x13C($v0)
    lw $v0, 0x28($a1)
    subu $v1, $v1, $a0
    subu $v0, $v0, $v1
    sw $v0, 0x28($a1)
    lw $v1, 0x4($s0)
    addu $v1, $s1, $v1
    lw $v0, 0x28($v1)
    and $v0, $v0, $s4
    sw $v0, 0x28($v1)
    lw $a0, 0x4($s0)
    lw $v0, 0x8($s0)
    addu $a0, $s1, $a0
    lw $v0, 0x134($v0)
    lw $v1, 0x20($a0)
    addu $v0, $v0, $s5
    addu $v1, $v1, $v0
    sw $v1, 0x4($a0)
    lw $a0, 0x4($s0)
    lw $v0, 0x8($s0)
    addu $a0, $s1, $a0
    lw $v0, 0x138($v0)
    lw $v1, 0x24($a0)
    addu $v0, $v0, $s5
    addu $v1, $v1, $v0
    sw $v1, 0x8($a0)
    lw $a0, 0x4($s0)
    lw $v0, 0x8($s0)
    addu $a0, $s1, $a0
    lw $v0, 0x13C($v0)
    lw $v1, 0x28($a0)
    addu $v0, $v0, $s5
    addu $v1, $v1, $v0
    sw $v1, 0xC($a0)
    lw $a1, 0x4($s0)
    lh $a0, 0x18($s0)
    jal WorldPictureShow
     addu $a1, $a1, $s1
    lh $v0, 0x1A($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x38
4:
    lw $a1, 0x8($s0)
    addiu $a0, $s0, 0xC
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x134
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800413E0 SnowfallFree
# WHAT IT DOES: Gives the memory of a view's snow back when it ends.
# HOW: The sheet and the flakes.
# Entry: its work. Exit: nothing.
.section .text.SnowfallFree, "ax", @progbits
.globl SnowfallFree
SnowfallFree:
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

# @routine 80041418 SnowfallMakeForRace
# WHAT IT DOES: Makes the snow of a race, one task for each view.
# HOW: 100 flakes for one view, 50 for each of two, 25 for each of more.
# Entry: nothing. Exit: nothing.
.section .text.SnowfallMakeForRace, "ax", @progbits
.globl SnowfallMakeForRace
SnowfallMakeForRace:
    addiu $sp, $sp, -0x38
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x5D($s1)
    blez $v0, 5f
     addu $s0, $zero, $zero
    li $s6, 0x2
    li $s2, 0x1
    li $s5, 0x64
    li $s4, 0x32
    li $s3, 0x19
1:
    lui $a0, %hi(SnowfallInit)
    addiu $a0, $a0, %lo(SnowfallInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xF0
    addu $a1, $v0, $zero
    beq $a1, $zero, 4f
     sll $v0, $s0, 16
    sra $v0, $v0, 16
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sh $s0, 0x18($a1)
    lw $a0, 0x8($s1)
    subu $v1, $v1, $v0
    sll $v1, $v1, 3
    addu $a0, $a0, $v1
    sw $a0, 0x8($a1)
    lbu $v1, 0x5D($s1)
    beq $v1, $s6, 2f
     slti $v0, $v1, 0x3
    beql $v0, $zero, 3f
     sh $s3, 0x1A($a1)
    bnel $v1, $s2, 3f
     sh $s3, 0x1A($a1)
    j 3f
     sh $s5, 0x1A($a1)
2:
    sh $s4, 0x1A($a1)
3:
    sb $s2, 0x1C($a1)
4:
    lbu $v0, 0x5D($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     nop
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

# @routine 80041518 SnowfallMakeForScene
# WHAT IT DOES: Makes the snow of a scene that is no race.
# HOW: 100 flakes that no pause stops, in view 0.
# Entry: the view whose camera it falls round. Exit: nothing.
.section .text.SnowfallMakeForScene, "ax", @progbits
.globl SnowfallMakeForScene
SnowfallMakeForScene:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(SnowfallInit)
    addiu $a0, $a0, %lo(SnowfallInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xF0
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     li $v0, 0x64
    sh $zero, 0x18($v1)
    sw $s0, 0x8($v1)
    sh $v0, 0x1A($v1)
    sb $zero, 0x1C($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
