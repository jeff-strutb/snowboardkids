# The ghost a rider sets on another: it rises over his head, and when it has
# faded away it goes over to somebody in front and holds him back.

.set noreorder
.set noat
.set nomacro

# @routine 8005ECA8 GhostLeave
# WHAT IT DOES: Fades the ghost away over its first rider, then puts it on one
#   in front.
# HOW: Stays over the rider's head, waits, shrinks and fades. Gone, it draws a
#   random byte. 0 leaves it with the same rider; else it asks fourth, third,
#   second and first place in turn and goes to the last that will do: somebody
#   else, with flags bit 0x40 clear, and a byte of at least 1, 2, 3 and 4. The
#   bit is not looked at for the fourth, and when nobody will do rider 0 has it.
# Entry: the ghost. Exit: ghost_count of the rider it went to is one higher.
.section .text.GhostLeave, "ax", @progbits
.globl GhostLeave
GhostLeave:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x68
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 11f
     sw $ra, 0x1C($sp)
    lui $t7, %hi(frame_counter)
    lh $t7, %lo(frame_counter)($t7)
    nop
    andi $t8, $t7, 0x1
    beq $t8, $zero, 1f
     nop
    lbu $t9, 0x5A($a0)
    nop
    addiu $t2, $t9, 0x1
    andi $t3, $t2, 0x3
    sb $t3, 0x5A($a0)
1:
    sw $zero, 0x34($sp)
    lw $t4, 0x4C($s0)
    sw $zero, 0x3C($sp)
    sw $t4, 0x38($sp)
    lbu $t5, 0x59($s0)
    li $t1, 0x60C
    multu $t5, $t1
    lui $t0, %hi(riders)
    addiu $t0, $t0, %lo(riders)
    addiu $a0, $sp, 0x40
    mflo $t6
    addu $v0, $t0, $t6
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     nop
    addiu $a0, $sp, 0x40
    addiu $a1, $sp, 0x34
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lbu $t7, 0x59($s0)
    li $t1, 0x60C
    multu $t7, $t1
    lui $t0, %hi(riders)
    addiu $t0, $t0, %lo(riders)
    lw $t9, 0x18($s0)
    lw $t4, 0x1C($s0)
    lw $t7, 0x20($s0)
    lh $v1, 0x54($s0)
    mflo $t8
    addu $v0, $t0, $t8
    lw $t2, 0x28($v0)
    nop
    addu $t3, $t9, $t2
    sw $t3, 0x18($s0)
    lw $t5, 0x2C($v0)
    addiu $t3, $v1, -0x1
    addu $t6, $t4, $t5
    sw $t6, 0x1C($s0)
    lw $t8, 0x30($v0)
    nop
    addu $t9, $t7, $t8
    bne $v1, $zero, 10f
     sw $t9, 0x20($s0)
    lh $t5, 0x56($s0)
    lh $t2, 0x50($s0)
    addiu $t6, $t5, -0x200
    lh $t3, 0x52($s0)
    sh $t6, 0x56($s0)
    lh $t7, 0x56($s0)
    addu $t4, $t2, $t3
    bgez $t7, 2f
     sh $t4, 0x50($s0)
    sh $zero, 0x56($s0)
2:
    lh $t8, 0x50($s0)
    li $t9, 0x10
    bgez $t8, 11f
     nop
    sh $zero, 0x50($s0)
    jal RandomDraw
     sh $t9, 0x52($s0)
    lui $t0, %hi(riders)
    addiu $t0, $t0, %lo(riders)
    li $t1, 0x60C
    blez $v0, 8f
     move $a1, $v0
    lui $a2, %hi(rider_count)
    lb $a2, %lo(rider_count)($a2)
    move $a0, $zero
    slti $at, $a2, 0x4
    bne $at, $zero, 3f
     lui $a3, %hi(race_order)
    addiu $a3, $a3, %lo(race_order)
    lbu $v0, 0x3($a3)
    lbu $t2, 0x59($s0)
    nop
    beq $t2, $v0, 3f
     nop
    blez $a1, 3f
     nop
    move $a0, $v0
3:
    lui $a3, %hi(race_order)
    slti $at, $a2, 0x3
    bne $at, $zero, 4f
     addiu $a3, $a3, %lo(race_order)
    lbu $v0, 0x2($a3)
    lbu $t3, 0x59($s0)
    slti $at, $a1, 0x2
    beq $t3, $v0, 4f
     nop
    bne $at, $zero, 5f
     slti $at, $a2, 0x2
    multu $v0, $t1
    mflo $t4
    addu $t5, $t0, $t4
    lw $t6, 0x2FC($t5)
    nop
    andi $t7, $t6, 0x40
    bne $t7, $zero, 5f
     slti $at, $a2, 0x2
    move $a0, $v0
4:
    slti $at, $a2, 0x2
5:
    bne $at, $zero, 6f
     nop
    lbu $v0, 0x1($a3)
    lbu $t8, 0x59($s0)
    slti $at, $a1, 0x3
    beq $t8, $v0, 6f
     nop
    bne $at, $zero, 6f
     nop
    multu $v0, $t1
    mflo $t9
    addu $t2, $t0, $t9
    lw $t3, 0x2FC($t2)
    nop
    andi $t4, $t3, 0x40
    bne $t4, $zero, 6f
     nop
    move $a0, $v0
6:
    blez $a2, 7f
     andi $t2, $a0, 0x3
    lbu $v0, 0x0($a3)
    lbu $t5, 0x59($s0)
    slti $at, $a1, 0x4
    beq $t5, $v0, 7f
     andi $t2, $a0, 0x3
    bne $at, $zero, 7f
     andi $t2, $a0, 0x3
    multu $v0, $t1
    mflo $t6
    addu $t7, $t0, $t6
    lw $t8, 0x2FC($t7)
    nop
    andi $t9, $t8, 0x40
    bne $t9, $zero, 7f
     andi $t2, $a0, 0x3
    move $a0, $v0
    andi $t2, $a0, 0x3
7:
    sb $t2, 0x59($s0)
8:
    lbu $t3, 0x59($s0)
    lui $t8, %hi(camera_shown)
    multu $t3, $t1
    li $a0, 0x53
    mflo $t4
    addu $v0, $t0, $t4
    lh $t5, 0x2D8($v0)
    nop
    addiu $t6, $t5, 0x1
    sh $t6, 0x2D8($v0)
    lbu $v1, 0x59($s0)
    nop
    sll $t7, $v1, 2
    subu $t7, $t7, $v1
    sll $t7, $t7, 2
    subu $t7, $t7, $v1
    sll $t7, $t7, 4
    addu $t8, $t8, $t7
    lb $t8, %lo(camera_shown)($t8)
    nop
    beq $t8, $zero, 9f
     nop
    jal SoundPlay
     li $a1, 0x5A
    lui $t0, %hi(riders)
    lbu $v1, 0x59($s0)
    addiu $t0, $t0, %lo(riders)
    li $t1, 0x60C
9:
    multu $v1, $t1
    li $a0, 0x10
    li $a2, 0x7F
    li $a3, 0x32
    mflo $t9
    addu $a1, $t0, $t9
    jal SoundRequestOnce
     addiu $a1, $a1, 0x1C
    li $t2, 0x12C
    lui $a1, %hi(CirclingGhostUpdate)
    sh $t2, 0x54($s0)
    addiu $a1, $a1, %lo(CirclingGhostUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    b 11f
     nop
10:
    sh $t3, 0x54($s0)
11:
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(CirclingGhostDraw)
    addiu $a1, $a1, %lo(CirclingGhostDraw)
    addiu $a0, $a0, %lo(scene_draw_list_7)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8005EFFC GhostRise
# WHAT IT DOES: Lets the ghost rise out of the rider who used it.
# HOW: Two units higher and 16 clearer each frame; when it is all there it waits
#   20 frames for GhostLeave.
# Entry: the ghost. Exit: nothing.
.section .text.GhostRise, "ax", @progbits
.globl GhostRise
GhostRise:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x58
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 3f
     sw $ra, 0x1C($sp)
    lui $t7, %hi(frame_counter)
    lh $t7, %lo(frame_counter)($t7)
    lui $t5, %hi(riders)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 1f
     nop
    lbu $t9, 0x5A($a0)
    nop
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0x3
    sb $t1, 0x5A($a0)
1:
    sw $zero, 0x2C($sp)
    lw $t2, 0x4C($s0)
    sw $zero, 0x34($sp)
    sw $t2, 0x30($sp)
    lbu $t3, 0x59($s0)
    addiu $t5, $t5, %lo(riders)
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addu $v0, $t4, $t5
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     addiu $a0, $sp, 0x38
    addiu $a0, $sp, 0x38
    addiu $a1, $sp, 0x2C
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lbu $t6, 0x59($s0)
    lui $t8, %hi(riders)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(riders)
    addu $v0, $t7, $t8
    lw $t0, 0x28($v0)
    lw $t9, 0x18($s0)
    lw $t2, 0x1C($s0)
    addu $t1, $t9, $t0
    sw $t1, 0x18($s0)
    lw $t3, 0x2C($v0)
    lh $t9, 0x52($s0)
    lh $t8, 0x50($s0)
    addu $t4, $t2, $t3
    sw $t4, 0x1C($s0)
    lw $t6, 0x30($v0)
    addu $t0, $t8, $t9
    sh $t0, 0x50($s0)
    lw $t5, 0x20($s0)
    lh $t1, 0x50($s0)
    addu $t7, $t5, $t6
    slti $at, $t1, 0x100
    bne $at, $zero, 2f
     sw $t7, 0x20($s0)
    li $t2, 0xFF
    li $t3, -0x20
    li $t4, 0x14
    lui $a1, %hi(GhostLeave)
    sh $t2, 0x50($s0)
    sh $t3, 0x52($s0)
    sh $t4, 0x54($s0)
    addiu $a1, $a1, %lo(GhostLeave)
    jal ObjectSetUpdate
     move $a0, $s0
2:
    lw $t5, 0x4C($s0)
    lui $at, 0x2                         # 0x00020000
    addu $t6, $t5, $at
    sw $t6, 0x4C($s0)
3:
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(CirclingGhostDraw)
    addiu $a1, $a1, %lo(CirclingGhostDraw)
    addiu $a0, $a0, %lo(scene_draw_list_7)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8005F174 GhostInit
# WHAT IT DOES: Sets a new ghost up.
# HOW: Clear and at full size; finds its four pictures and plays its sound.
# Entry: the ghost. Exit: nothing.
.section .text.GhostInit, "ax", @progbits
.globl GhostInit
GhostInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lui $t6, 0x2                         # 0x00020000
    li $t7, 0x10
    li $t8, 0x1000
    move $s0, $a0
    sw $t6, 0x4C($a0)
    sh $zero, 0x50($a0)
    sh $t7, 0x52($a0)
    sb $zero, 0x5A($a0)
    sh $t8, 0x56($a0)
    sh $zero, 0x28($a0)
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x23
    addiu $a2, $s0, 0x3C
    jal SpriteFind
     addiu $a3, $s0, 0x2C
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x24
    addiu $a2, $s0, 0x40
    jal SpriteFind
     addiu $a3, $s0, 0x30
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x25
    addiu $a2, $s0, 0x44
    jal SpriteFind
     addiu $a3, $s0, 0x34
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x26
    addiu $a2, $s0, 0x48
    jal SpriteFind
     addiu $a3, $s0, 0x38
    lbu $t9, 0x59($s0)
    lui $t2, %hi(riders)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    addiu $t1, $t0, 0x1C
    addiu $t2, $t2, %lo(riders)
    addu $a1, $t1, $t2
    li $a0, 0x10
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lui $a1, %hi(GhostRise)
    addiu $a1, $a1, %lo(GhostRise)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005F298 GhostMake
# WHAT IT DOES: Makes a ghost, for a rider who uses one.
# HOW: Priority 0x62, from the common pool; nothing if that is empty.
# Entry: the rider's number. Exit: nothing.
.section .text.GhostMake, "ax", @progbits
.globl GhostMake
GhostMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lui $a0, %hi(GhostInit)
    addiu $a0, $a0, %lo(GhostInit)
    move $a1, $zero
    jal ObjectMakeRaw
     li $a2, 0x62
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lh $t6, 0x1A($sp)
    nop
    sb $t6, 0x59($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
