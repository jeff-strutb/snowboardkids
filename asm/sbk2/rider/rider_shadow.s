# A rider's shadow: nine points on the snow around him with a picture over them.

.set noreorder
.set noat
.set nomacro

# @routine 820B9500 RiderShadowDraw
# WHAT IT DOES: Draws a rider's shadow in one view.
# HOW: The first view of the frame makes the points, seen from the first of them, and the matrix; the others use the same. A soft round
#   picture of 32 by 32 dots is laid over four squares.
# Entry: the rider. Exit: nothing; shadow_is_new is 0 when the points are made.
.section .text.RiderShadowDraw, "ax", @progbits
.globl RiderShadowDraw
RiderShadowDraw:
    addiu $sp, $sp, -0x38
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lbu $v0, 0xBC1($s3)
    beq $v0, $zero, 4f
     nop
    jal PictureAlloc
     li $a0, 0x90
    beq $v0, $zero, 2f
     sw $v0, 0x30($s3)
    addu $a3, $zero, $zero
    li $t0, 0x50
    addu $a2, $s3, $zero
1:
    lw $v1, 0x30($s3)
    lw $v0, 0xA10($a2)
    lw $a0, 0xA10($s3)
    sll $a1, $a3, 4
    addu $v1, $a1, $v1
    subu $v0, $v0, $a0
    sra $v0, $v0, 14
    sh $v0, 0x0($v1)
    lw $v1, 0x30($s3)
    lw $v0, 0xA14($a2)
    lw $a0, 0xA14($s3)
    addu $v1, $a1, $v1
    subu $v0, $v0, $a0
    sra $v0, $v0, 14
    sh $v0, 0x2($v1)
    lw $v1, 0x30($s3)
    lw $v0, 0xA18($a2)
    lw $a0, 0xA18($s3)
    addu $v1, $a1, $v1
    subu $v0, $v0, $a0
    sra $v0, $v0, 14
    sh $v0, 0x4($v1)
    lw $v0, 0x30($s3)
    addu $v0, $a1, $v0
    sb $zero, 0xC($v0)
    lw $v0, 0x30($s3)
    addu $v0, $a1, $v0
    sb $zero, 0xD($v0)
    lw $v0, 0x30($s3)
    addu $v0, $a1, $v0
    sb $zero, 0xE($v0)
    lw $v0, 0x30($s3)
    addiu $a3, $a3, 0x1
    addiu $a2, $a2, 0xC
    addu $a1, $a1, $v0
    slti $v0, $a3, 0x9
    bne $v0, $zero, 1b
     sb $t0, 0xF($a1)
    lw $v0, 0x30($s3)
    li $a0, -0x20
    sh $a0, 0x8($v0)
    lw $v0, 0x30($s3)
    sh $a0, 0xA($v0)
    lw $v0, 0x30($s3)
    li $v1, 0x3E0
    sh $v1, 0x18($v0)
    lw $v0, 0x30($s3)
    sh $a0, 0x1A($v0)
    lw $v0, 0x30($s3)
    li $a1, 0x7E0
    sh $a1, 0x28($v0)
    lw $v0, 0x30($s3)
    sh $a0, 0x2A($v0)
    lw $v0, 0x30($s3)
    sh $a0, 0x38($v0)
    lw $v0, 0x30($s3)
    sh $v1, 0x3A($v0)
    lw $v0, 0x30($s3)
    sh $v1, 0x48($v0)
    lw $v0, 0x30($s3)
    sh $v1, 0x4A($v0)
    lw $v0, 0x30($s3)
    sh $a1, 0x58($v0)
    lw $v0, 0x30($s3)
    sh $v1, 0x5A($v0)
    lw $v0, 0x30($s3)
    sh $a0, 0x68($v0)
    lw $v0, 0x30($s3)
    sh $a1, 0x6A($v0)
    lw $v0, 0x30($s3)
    sh $v1, 0x78($v0)
    lw $v0, 0x30($s3)
    sh $a1, 0x7A($v0)
    lw $v0, 0x30($s3)
    sh $a1, 0x88($v0)
    lw $v0, 0x30($s3)
    sh $a1, 0x8A($v0)
2:
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 3f
     sw $v0, 0x34($s3)
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s3, 0xA10
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x34($s3)
    jal MatrixFromXformSmall
     addiu $a0, $s0, -0x14
3:
    sb $zero, 0xBC1($s3)
4:
    lw $v0, 0x30($s3)
    beq $v0, $zero, 5f
     nop
    lw $v0, 0x34($s3)
    beq $v0, $zero, 5f
     lui $v0, 0xDA38                      # 0xDA380003
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x3
    sw $v0, 0x0($v1)
    lw $a0, 0x34($s3)
    addu $a1, $zero, $zero
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x8($v1)
    lui $v0, %hi(race_data)
    addiu $v0, $v0, %lo(race_data)
    sw $v0, 0xC($v1)
    sw $a0, 0x4($v1)
    lw $a0, 0x18($s3)
    li $v0, -0x1
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v1, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lui $a1, 0x709                       # 0x07094250
    ori $a1, $a1, 0x4250
    lui $a2, 0x70F                       # 0x070FF400
    ori $a2, $a2, 0xF400
    lui $t1, 0xF580                      # 0xF5800400
    ori $t1, $t1, 0x400
    lui $a3, 0x9                         # 0x00094250
    ori $a3, $a3, 0x4250
    lui $t2, 0x7                         # 0x0007C07C
    ori $t2, $t2, 0xC07C
    lui $t0, 0x100                       # 0x01009012
    ori $t0, $t0, 0x9012
    lui $s2, 0x600                       # 0x06000206
    ori $s2, $s2, 0x206
    lui $t7, 0x2                         # 0x00020806
    ori $t7, $t7, 0x806
    lui $t5, 0x602                       # 0x0602040A
    ori $t5, $t5, 0x40A
    lui $t4, 0xA                         # 0x000A0802
    ori $t4, $t4, 0x802
    lui $s0, 0x606                       # 0x0606080E
    ori $s0, $s0, 0x80E
    lui $t6, 0xE                         # 0x000E0C06
    ori $t6, $t6, 0xC06
    lui $s1, 0x608                       # 0x06080A0E
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    ori $s1, $s1, 0xA0E
    lui $v1, 0xFD90                      # 0xFD900000
    sw $v1, 0x0($v0)
    lw $a0, 0x10($sp)
    lui $t3, 0xA                         # 0x000A0000
    lui $v1, 0xF590                      # 0xF5900000
    sw $v1, 0x8($v0)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x10($v0)
    lui $v1, 0xF300                      # 0xF3000000
    sw $v1, 0x18($v0)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x20($v0)
    lui $v1, 0xF200                      # 0xF2000000
    sw $a1, 0xC($v0)
    sw $zero, 0x14($v0)
    sw $a2, 0x1C($v0)
    sw $zero, 0x24($v0)
    sw $t1, 0x28($v0)
    sw $a3, 0x2C($v0)
    sw $v1, 0x30($v0)
    sw $t2, 0x34($v0)
    sw $t0, 0x38($v0)
    sw $a0, 0x4($v0)
    lw $a0, 0x30($s3)
    ori $t3, $t3, 0x100E
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x40
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x48
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x50
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x58
    sw $s2, 0x40($v0)
    sw $t7, 0x44($v0)
    sw $t5, 0x48($v0)
    sw $t4, 0x4C($v0)
    sw $a0, 0x3C($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x60
    sw $s0, 0x50($v0)
    sw $t6, 0x54($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $s1, 0x58($v0)
    sw $t3, 0x5C($v0)
5:
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 820B98CC RiderShadowPlace
# WHAT IT DOES: Lays a rider's shadow on the snow and has it drawn in every view.
# HOW: Nine points around where he stands, each at the height of the ground under it. He throws none while he is drawn out of shape.
# Entry: the rider. Exit: nothing; shadow_is_new tells the drawing that the points are new.
.section .text.RiderShadowPlace, "ax", @progbits
.globl RiderShadowPlace
RiderShadowPlace:
    addiu $sp, $sp, -0x30
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s1, $zero, $zero
    addiu $s5, $v0, 0x30
    li $s4, 0xA10
    addu $s3, $s2, $zero
1:
    lw $v0, 0x984($s2)
    lui $v1, %hi(shadow_offsets-0xA10)
    addu $v1, $v1, $s4
    lw $v1, %lo(shadow_offsets-0xA10)($v1)
    addu $a0, $s2, $zero
    addu $a1, $s5, $zero
    addu $v0, $v0, $v1
    sw $v0, 0xA10($s3)
    lw $v0, 0x98C($s2)
    lui $v1, %hi(D_820BAD60-0xA10)
    addu $v1, $v1, $s4
    lw $v1, %lo(D_820BAD60-0xA10)($v1)
    addu $s0, $s2, $s4
    addu $a3, $s0, $zero
    addu $v0, $v0, $v1
    sw $v0, 0xA18($s3)
    lhu $a2, 0xB94($s2)
    addiu $s1, $s1, 0x1
    jal GroundFindCell
     addiu $s4, $s4, 0xC
    addu $a0, $s5, $zero
    addu $a1, $v0, $zero
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    sw $v0, 0xA14($s3)
    slti $v0, $s1, 0x9
    bne $v0, $zero, 1b
     addiu $s3, $s3, 0xC
    lw $v0, 0xB84($s2)
    li $v1, 0x1
    sb $v1, 0xBC1($s2)
    lui $v1, 0x80                        # 0x00800000
    and $v0, $v0, $v1
    bne $v0, $zero, 3f
     addu $s1, $zero, $zero
    andi $a0, $s1, 0xFFFF
2:
    li $a1, 0x1
    lui $a2, %hi(RiderShadowDraw)
    addiu $a2, $a2, %lo(RiderShadowDraw)
    jal DrawAdd
     addu $a3, $s2, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 2b
     andi $a0, $s1, 0xFFFF
3:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
