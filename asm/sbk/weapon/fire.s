# Using what a rider carries: Z fires his shots, B uses his item.

.set noreorder
.set noat
.set nomacro

# @routine 800849E0 RiderShotFire
# WHAT IT DOES: Lets a rider fire: the shot he carries, and the thing shots_left
#   counts, whichever he has.
# HOW: A player presses Z. A computer rider tries every ten frames, by the odds
#   in his record, and only fires with a player before him within reach; then
#   he waits a good while (the count is set to 194, which a signed byte holds
#   as -62, and runs round). Each shot is an object in its rider's own pool.
# Entry: the rider. Exit: nothing.
.section .text.RiderShotFire, "ax", @progbits
.globl RiderShotFire
RiderShotFire:
    addiu $sp, $sp, -0x38
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $t6, 0x4($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     move $t0, $zero
    lw $t7, 0x88($a0)
    nop
    andi $t8, $t7, 0x2000
    beq $t8, $zero, 7f
     nop
    b 7f
     li $t0, 0x1
1:
    lb $v0, 0x52D($s0)
    li $t9, 0xA
    bne $v0, $zero, 2f
     addiu $t2, $v0, -0x1
    sb $t9, 0x52D($s0)
    jal RandomDraw
     sw $t0, 0x34($sp)
    lbu $t1, 0x1B($s0)
    lw $t0, 0x34($sp)
    slt $at, $t1, $v0
    bne $at, $zero, 3f
     nop
    b 3f
     li $t0, 0x1
2:
    sb $t2, 0x52D($s0)
3:
    beq $t0, $zero, 7f
     nop
    lb $t3, 0x514($s0)
    lui $v1, %hi(riders)
    beq $t3, $zero, 7f
     addiu $v1, $v1, %lo(riders)
    lui $a3, 0xFA00                      # 0xFA000001
    move $t0, $zero
    ori $a3, $a3, 0x1
    lui $a2, 0x600                       # 0x06000000
4:
    lbu $t4, 0x4($v1)
    nop
    bne $t4, $zero, 6f
     nop
    lw $t5, 0x1C($v1)
    lw $t6, 0x1C($s0)
    lw $t7, 0x24($v1)
    lw $t8, 0x24($s0)
    subu $a0, $t5, $t6
    slt $at, $a0, $a2
    beq $at, $zero, 6f
     subu $a1, $t7, $t8
    slt $at, $a0, $a3
    bne $at, $zero, 6f
     slt $at, $a1, $a2
    beq $at, $zero, 6f
     slt $at, $a1, $a3
    bne $at, $zero, 6f
     nop
    sw $v1, 0x20($sp)
    jal DirectionOfLine
     sw $t0, 0x34($sp)
    lh $t3, 0x2EC($s0)
    lw $v1, 0x20($sp)
    subu $a0, $v0, $t3
    andi $t4, $a0, 0xFFF
    sll $t5, $t4, 16
    sra $t6, $t5, 16
    lui $a3, 0xFA00                      # 0xFA000001
    lw $t0, 0x34($sp)
    slti $at, $t6, 0xE01
    ori $a3, $a3, 0x1
    beq $at, $zero, 5f
     lui $a2, 0x600                       # 0x06000000
    slti $at, $t6, 0x200
    beq $at, $zero, 6f
5:
     li $t7, -0x3E
    li $t0, 0x1
    sb $t7, 0x52D($s0)
6:
    lui $t8, %hi(frame_counter)
    addiu $t8, $t8, %lo(frame_counter)
    addiu $v1, $v1, 0x60C
    bne $v1, $t8, 4b
     nop
7:
    beq $t0, $zero, 15f
     lw $ra, 0x1C($sp)
    lb $t9, 0x514($s0)
    nop
    beq $t9, $zero, 13f
     nop
    lb $t1, 0x512($s0)
    li $at, 0x1
    bne $t1, $at, 8f
     lui $a0, %hi(ShotPlainInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(ShotPlainInit)
    addiu $a1, $a3, 0x1
    andi $t2, $a1, 0xFFFF
    move $a1, $t2
    jal ObjectMakeRawWithArg
     li $a2, 0x3C
    beq $v0, $zero, 8f
     lui $a0, %hi(MuzzleFlashInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(MuzzleFlashInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x4
    lb $t3, 0x514($s0)
    nop
    addiu $t4, $t3, -0x1
    sb $t4, 0x514($s0)
8:
    lb $t5, 0x512($s0)
    li $at, 0x2
    bne $t5, $at, 9f
     lui $a0, %hi(ShotParachuteInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(ShotParachuteInit)
    addiu $a1, $a3, 0x1
    andi $t6, $a1, 0xFFFF
    move $a1, $t6
    jal ObjectMakeRawWithArg
     li $a2, 0x3C
    beq $v0, $zero, 9f
     lui $a0, %hi(MuzzleFlashInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(MuzzleFlashInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x4
    lb $t7, 0x514($s0)
    nop
    addiu $t8, $t7, -0x1
    sb $t8, 0x514($s0)
9:
    lb $t9, 0x512($s0)
    li $at, 0x3
    bne $t9, $at, 10f
     lui $a0, %hi(ShotIceInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(ShotIceInit)
    addiu $a1, $a3, 0x1
    andi $t1, $a1, 0xFFFF
    move $a1, $t1
    jal ObjectMakeRawWithArg
     li $a2, 0x3C
    beq $v0, $zero, 10f
     lui $a0, %hi(MuzzleFlashInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(MuzzleFlashInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x4
    lb $t2, 0x514($s0)
    nop
    addiu $t3, $t2, -0x1
    sb $t3, 0x514($s0)
10:
    lb $t4, 0x512($s0)
    li $at, 0x4
    bne $t4, $at, 11f
     lui $a0, %hi(ShotSnowmanInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(ShotSnowmanInit)
    addiu $a1, $a3, 0x1
    andi $t5, $a1, 0xFFFF
    move $a1, $t5
    jal ObjectMakeRawWithArg
     li $a2, 0x3C
    beq $v0, $zero, 11f
     lui $a0, %hi(MuzzleFlashInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(MuzzleFlashInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x4
    lb $t6, 0x514($s0)
    nop
    addiu $t7, $t6, -0x1
    sb $t7, 0x514($s0)
11:
    lb $t8, 0x512($s0)
    li $at, 0x5
    bne $t8, $at, 12f
     lui $a0, %hi(ShotBombInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(ShotBombInit)
    addiu $a1, $a3, 0x1
    andi $t9, $a1, 0xFFFF
    move $a1, $t9
    jal ObjectMakeRawWithArg
     li $a2, 0x3C
    beq $v0, $zero, 12f
     lui $a0, %hi(MuzzleFlashInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(MuzzleFlashInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x4
    lb $t1, 0x514($s0)
    nop
    addiu $t2, $t1, -0x1
    sb $t2, 0x514($s0)
12:
    lb $t3, 0x514($s0)
    nop
    bne $t3, $zero, 13f
     nop
    sb $zero, 0x512($s0)
13:
    lh $t4, 0x510($s0)
    lui $a0, %hi(TargetShotInit)
    beq $t4, $zero, 14f
     addiu $a0, $a0, %lo(TargetShotInit)
    lhu $a3, 0x0($s0)
    li $a2, 0x3C
    addiu $a1, $a3, 0x1
    andi $t5, $a1, 0xFFFF
    jal ObjectMakeRawWithArg
     move $a1, $t5
    beq $v0, $zero, 14f
     lui $a0, %hi(MuzzleFlashInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(MuzzleFlashInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x4
    lh $t6, 0x510($s0)
    nop
    addiu $t7, $t6, -0x1
    sh $t7, 0x510($s0)
14:
    lw $ra, 0x1C($sp)
15:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80084D74 RiderItemUse
# WHAT IT DOES: Lets a rider use his item.
# HOW: A player presses B. A computer rider tries every ten frames, by the odds
#   in his record; item 6 he uses only when attack_coming tells him to. The fan waits
#   while another turns; item 6 waits for flicker_timer to run out.
# Entry: the rider. Exit: nothing.
.section .text.RiderItemUse, "ax", @progbits
.globl RiderItemUse
RiderItemUse:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $t6, 0x4($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     move $v1, $zero
    lw $t7, 0x88($a0)
    nop
    andi $t8, $t7, 0x4000
    beq $t8, $zero, 5f
     nop
    b 5f
     li $v1, 0x1
1:
    lb $v0, 0x52C($s0)
    nop
    bne $v0, $zero, 3f
     addiu $t1, $v0, -0x1
    jal RandomDraw
     sw $v1, 0x24($sp)
    lbu $t9, 0x1A($s0)
    lw $v1, 0x24($sp)
    slt $at, $t9, $v0
    bne $at, $zero, 2f
     li $t0, 0xA
    li $v1, 0x1
2:
    b 4f
     sb $t0, 0x52C($s0)
3:
    sb $t1, 0x52C($s0)
4:
    lb $t2, 0x515($s0)
    li $at, 0x6
    bne $t2, $at, 5f
     nop
    lbu $t3, 0x51A($s0)
    move $v1, $zero
    beq $t3, $zero, 5f
     nop
    b 5f
     li $v1, 0x1
5:
    beq $v1, $zero, 13f
     lw $ra, 0x1C($sp)
    lb $v1, 0x515($s0)
    li $at, 0x1
    beq $v1, $zero, 13f
     lw $ra, 0x1C($sp)
    bne $v1, $at, 6f
     li $at, 0x2
    lh $t4, 0x2DA($s0)
    nop
    bne $t4, $zero, 6f
     li $at, 0x2
    jal FanGive
     move $a0, $s0
    sb $zero, 0x515($s0)
    lb $v1, 0x515($s0)
    nop
    li $at, 0x2
6:
    bne $v1, $at, 7f
     li $at, 0x3
    lh $a0, 0x0($s0)
    jal GhostMake
     nop
    sb $zero, 0x515($s0)
    lb $v1, 0x515($s0)
    nop
    li $at, 0x3
7:
    bne $v1, $at, 8f
     li $at, 0x4
    lh $a0, 0x0($s0)
    jal PanMakeAll
     nop
    sb $zero, 0x515($s0)
    lb $v1, 0x515($s0)
    nop
    li $at, 0x4
8:
    bne $v1, $at, 9f
     lui $a0, %hi(RockInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(RockInit)
    move $a1, $zero
    jal ObjectMakeRawWithArg
     li $a2, 0x3C
    sb $zero, 0x515($s0)
    lb $v1, 0x515($s0)
    nop
9:
    li $at, 0x5
    bne $v1, $at, 11f
     li $at, 0x6
    lbu $t5, 0x4($s0)
    lui $a0, %hi(RatFaceInit)
    bne $t5, $zero, 10f
     addiu $a0, $a0, %lo(RatFaceInit)
    lhu $a3, 0x0($s0)
    move $a1, $zero
    jal ObjectMakeRawWithArg
     li $a2, 0x3
10:
    sb $zero, 0x515($s0)
    lb $v1, 0x515($s0)
    nop
    li $at, 0x6
11:
    bne $v1, $at, 13f
     lw $ra, 0x1C($sp)
    lh $t6, 0x320($s0)
    li $t7, 0xB4
    bne $t6, $zero, 12f
     li $a0, 0x10
    sh $t7, 0x320($s0)
    sb $zero, 0x515($s0)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
12:
    lw $ra, 0x1C($sp)
13:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
