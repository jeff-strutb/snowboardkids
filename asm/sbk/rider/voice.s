# What a rider earns, shouts, and the point over its board.

.set noreorder
.set noat
.set nomacro

# @routine 8008BB5C RiderEarnMoney
# WHAT IT DOES: Pays a rider.
# HOW: Adds to both purses and stops each at 99999. A rider out of play gets nothing.
# Entry: the rider, how much. Exit: coins, coins_earned.
.section .text.RiderEarnMoney, "ax", @progbits
.globl RiderEarnMoney
RiderEarnMoney:
    lb $t6, 0x13($a0)
    lui $v0, 0x1                         # 0x000186A0
    beq $t6, $zero, 2f
     nop
    lw $t7, 0x568($a0)
    ori $v0, $v0, 0x86A0
    addu $t8, $t7, $a1
    slt $at, $t8, $v0
    bne $at, $zero, 1f
     sw $t8, 0x568($a0)
    lui $t0, 0x1                         # 0x0001869F
    ori $t0, $t0, 0x869F
    sw $t0, 0x568($a0)
1:
    lw $t1, 0x56C($a0)
    lui $t4, 0x1                         # 0x0001869F
    addu $t2, $t1, $a1
    slt $at, $t2, $v0
    bne $at, $zero, 2f
     sw $t2, 0x56C($a0)
    ori $t4, $t4, 0x869F
    sw $t4, 0x56C($a0)
2:
    jr $ra
     nop

# @routine 8008BBB8 RiderShout
# WHAT IT DOES: Makes a rider shout, in its character's voice.
# HOW: The first four kinds pick one of the character's two sounds by chance, the
#   others have one each. Kind 3 is kind 2 with another last argument. A rider
#   whose is_ghost is set stays silent.
# Entry: the rider, the kind of shout, 0 to 7. Exit: nothing.
# @table 800E18E4 RiderShout_table
.section .text.RiderShout, "ax", @progbits
.globl RiderShout
RiderShout:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $a1, 0x2C($sp)
    lb $t8, 0x14($a0)
    sll $t6, $a1, 16
    sra $t7, $t6, 16
    bne $t8, $zero, 9f
     move $s0, $a0
    sltiu $at, $t7, 0x8
    beq $at, $zero, 9f
     sll $t9, $t7, 2
    lui $at, %hi(RiderShout_table)
    addu $at, $at, $t9
    lw $t9, %lo(RiderShout_table)($at)
    nop
    jr $t9
     nop
1:
    jal RandomDraw
     nop
    lbu $t3, 0x10($s0)
    andi $t0, $v0, 0x1
    sll $t1, $t0, 1
    sll $t4, $t3, 2
    addu $t5, $t1, $t4
    lui $a0, %hi(voice_trick_sounds)
    lhu $t6, 0x0($s0)
    addu $a0, $a0, $t5
    lh $a0, %lo(voice_trick_sounds)($a0)
    sw $zero, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t6, 0x10($sp)
    b 10f
     lw $ra, 0x24($sp)
2:
    jal RandomDraw
     nop
    lbu $t0, 0x10($s0)
    andi $t7, $v0, 0x1
    sll $t8, $t7, 1
    sll $t2, $t0, 2
    addu $t3, $t8, $t2
    lui $a0, %hi(voice_big_trick_sounds)
    lhu $t1, 0x0($s0)
    addu $a0, $a0, $t3
    lh $a0, %lo(voice_big_trick_sounds)($a0)
    sw $zero, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t1, 0x10($sp)
    b 10f
     lw $ra, 0x24($sp)
3:
    jal RandomDraw
     nop
    lbu $t7, 0x10($s0)
    andi $t4, $v0, 0x1
    sll $t5, $t4, 1
    sll $t9, $t7, 2
    addu $t0, $t5, $t9
    lui $a0, %hi(voice_hurt_sounds)
    lhu $t8, 0x0($s0)
    addu $a0, $a0, $t0
    lh $a0, %lo(voice_hurt_sounds)($a0)
    sw $zero, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t8, 0x10($sp)
    b 10f
     lw $ra, 0x24($sp)
4:
    jal RandomDraw
     nop
    lbu $t4, 0x10($s0)
    andi $t2, $v0, 0x1
    sll $t3, $t2, 1
    sll $t6, $t4, 2
    addu $t7, $t3, $t6
    lui $a0, %hi(voice_hurt_sounds)
    lhu $t5, 0x0($s0)
    addu $a0, $a0, $t7
    lh $a0, %lo(voice_hurt_sounds)($a0)
    li $t9, 0x60
    sw $t9, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t5, 0x10($sp)
    b 10f
     lw $ra, 0x24($sp)
5:
    lbu $t0, 0x10($s0)
    lui $a0, %hi(voice_slide_sounds)
    sll $t8, $t0, 1
    lhu $t2, 0x0($s0)
    addu $a0, $a0, $t8
    lh $a0, %lo(voice_slide_sounds)($a0)
    sw $zero, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t2, 0x10($sp)
    b 10f
     lw $ra, 0x24($sp)
6:
    lbu $t1, 0x10($s0)
    lui $a0, %hi(voice_hit_other_sounds)
    sll $t4, $t1, 1
    lhu $t3, 0x0($s0)
    addu $a0, $a0, $t4
    lh $a0, %lo(voice_hit_other_sounds)($a0)
    sw $zero, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t3, 0x10($sp)
    b 10f
     lw $ra, 0x24($sp)
7:
    lbu $t6, 0x10($s0)
    lui $a0, %hi(voice_goal_sounds)
    sll $t7, $t6, 1
    lhu $t5, 0x0($s0)
    addu $a0, $a0, $t7
    lh $a0, %lo(voice_goal_sounds)($a0)
    sw $zero, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t5, 0x10($sp)
    b 10f
     lw $ra, 0x24($sp)
8:
    lbu $t9, 0x10($s0)
    lui $a0, %hi(voice_landed_sounds)
    sll $t0, $t9, 1
    lhu $t8, 0x0($s0)
    addu $a0, $a0, $t0
    lh $a0, %lo(voice_landed_sounds)($a0)
    sw $zero, 0x14($sp)
    addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x5A
    jal SoundRequestForRider
     sw $t8, 0x10($sp)
9:
    lw $ra, 0x24($sp)
10:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.RiderShout_table, "a", @progbits
RiderShout_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b

# @routine 8008BE1C RiderFindPointAbove
# WHAT IT DOES: Finds the point over the board, 0xC0000 up along the rider.
# HOW: Turns the straight-up offset by the rider's pitch and heading and adds its place.
# Entry: the rider. Exit: above is the point.
.section .text.RiderFindPointAbove, "ax", @progbits
.globl RiderFindPointAbove
RiderFindPointAbove:
    addiu $sp, $sp, -0x50
    sw $ra, 0x14($sp)
    move $a3, $a0
    lh $a1, 0x2EA($a3)
    lh $a2, 0x2EC($a3)
    sw $a3, 0x50($sp)
    jal TurnXY
     addiu $a0, $sp, 0x30
    lui $t6, 0xC                         # 0x000C0000
    sw $zero, 0x24($sp)
    sw $t6, 0x28($sp)
    sw $zero, 0x2C($sp)
    addiu $a0, $sp, 0x30
    addiu $a1, $sp, 0x24
    jal TurnPoint
     addiu $a2, $sp, 0x18
    lw $a3, 0x50($sp)
    lw $t8, 0x18($sp)
    lw $t7, 0x1C($a3)
    lw $t0, 0x20($a3)
    addu $t9, $t7, $t8
    sw $t9, 0x290($a3)
    lw $t1, 0x1C($sp)
    lw $t3, 0x24($a3)
    addu $t2, $t0, $t1
    sw $t2, 0x294($a3)
    lw $t4, 0x20($sp)
    nop
    addu $t5, $t3, $t4
    sw $t5, 0x298($a3)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x50
    jr $ra
     nop
