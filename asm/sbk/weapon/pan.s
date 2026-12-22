# The pans: one goes up from the rider who uses them for each of the others,
# and comes down on that one's head.

.set noreorder
.set noat
.set nomacro

# @routine 80060544 PanDraw
# WHAT IT DOES: Draws a pan.
# HOW: 3.5 units above its place; one matrix a frame for all views.
# Entry: the pan. Exit: nothing.
.section .text.PanDraw, "ax", @progbits
.globl PanDraw
PanDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a2, $a0
    li $t7, 0x1
    sb $t7, 0x58($a0)
1:
    lbu $t8, 0x58($a2)
    lui $at, 0x3                         # 0x00038000
    beq $t8, $zero, 2f
     ori $at, $at, 0x8000
    lw $t1, 0x1C($a2)
    lw $t9, 0x18($a2)
    lw $t3, 0x20($a2)
    addu $t2, $t1, $at
    sb $zero, 0x58($a2)
    sw $t2, 0x3C($a2)
    sw $t9, 0x38($a2)
    sw $t3, 0x40($a2)
    sw $a2, 0x48($sp)
    jal MatrixMake
     addiu $a0, $a2, 0x24
    lw $a2, 0x48($sp)
    nop
    sw $v0, 0x44($a2)
2:
    lw $t4, 0x44($a2)
    lui $a1, %hi(gfx_next)
    beq $t4, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xBC00                      # 0xBC000806
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t8, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    sw $a2, 0x48($sp)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t1, 0xBC00                      # 0xBC000C06
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t1, $t1, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t1, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x18($sp)
    lw $t0, 0x18($sp)
    lw $a2, 0x48($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t0)
    lw $v1, 0x0($a1)
    lui $t3, 0x102                       # 0x01020040
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    ori $t3, $t3, 0x40
    sw $t3, 0x0($v1)
    lw $t4, 0x44($a2)
    lui $t7, 0x200                       # 0x02000000
    sw $t4, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t7, $t7, 0x2660
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 8006069C PanBounce
# WHAT IT DOES: Lets a pan bounce off the head it hit, for 20 frames.
# HOW: Sideways at a steady speed, up and down under its weight.
# Entry: the pan. Exit: nothing.
.section .text.PanBounce, "ax", @progbits
.globl PanBounce
PanBounce:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lw $t7, 0x4C($a0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    lw $t9, 0x18($a0)
    addu $t8, $t7, $at
    lui $at, 0x2                         # 0x00020000
    lw $t1, 0x1C($a0)
    lw $t4, 0x20($a0)
    lh $t6, 0x56($a0)
    addu $t0, $t9, $at
    lui $at, 0x1                         # 0x00010000
    addu $t3, $t1, $t8
    addu $t5, $t4, $at
    addiu $t7, $t6, -0x1
    sw $t8, 0x4C($a0)
    sw $t0, 0x18($a0)
    sw $t3, 0x1C($a0)
    sw $t5, 0x20($a0)
    sh $t7, 0x56($a0)
1:
    lh $t8, 0x56($a2)
    lui $a0, %hi(scene_draw_list_2)
    bne $t8, $zero, 2f
     addiu $a0, $a0, %lo(scene_draw_list_2)
    jal ObjectFree
     move $a0, $a2
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a1, %hi(PanDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(PanDraw)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80060738 PanFall
# WHAT IT DOES: Lets a pan come down on its target.
# HOW: Falls faster and faster over the rider's head. Under 32 units it hits:
#   the sound, bit 0x1000 in touches and the sender's number in hit_by. Under 16 it
#   goes over to bouncing off.
# Entry: the pan. Exit: the target's touches, hit_by and attack_coming.
.section .text.PanFall, "ax", @progbits
.globl PanFall
PanFall:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 3f
     sw $ra, 0x1C($sp)
    lw $t7, 0x4C($a0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    lw $t9, 0x48($a0)
    addu $t8, $t7, $at
    lui $at, 0x20                        # 0x00200000
    addu $v1, $t9, $t8
    slt $at, $v1, $at
    sw $t8, 0x4C($a0)
    beq $at, $zero, 1f
     sw $v1, 0x48($a0)
    lbu $t2, 0x59($a0)
    li $a0, 0xC
    beq $t2, $zero, 1f
     lui $t6, %hi(riders)
    lh $t3, 0x52($s0)
    addiu $t6, $t6, %lo(riders)
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addiu $t5, $t4, 0x1C
    addu $a1, $t5, $t6
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lh $t7, 0x52($s0)
    lui $t9, %hi(riders)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addiu $t9, $t9, %lo(riders)
    addu $v0, $t8, $t9
    lhu $t0, 0x2C6($v0)
    lui $at, %hi(riders+0x2D2)
    ori $t1, $t0, 0x1000
    sh $t1, 0x2C6($v0)
    lh $t3, 0x52($s0)
    lh $t2, 0x50($s0)
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addu $at, $at, $t4
    sh $t2, %lo(riders+0x2D2)($at)
    lw $v1, 0x48($s0)
    sb $zero, 0x59($s0)
1:
    lui $at, 0x10                        # 0x00100000
    slt $at, $v1, $at
    beq $at, $zero, 2f
     li $t5, 0x14
    lui $t6, 0x8                         # 0x00080000
    lui $a1, %hi(PanBounce)
    sh $t5, 0x56($s0)
    sw $t6, 0x4C($s0)
    addiu $a1, $a1, %lo(PanBounce)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $v1, 0x48($s0)
    nop
2:
    lh $t7, 0x52($s0)
    lui $t9, %hi(riders)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addiu $t9, $t9, %lo(riders)
    addu $v0, $t8, $t9
    lw $t0, 0x28($v0)
    nop
    sw $t0, 0x18($s0)
    lw $t1, 0x2C($v0)
    nop
    addu $t3, $t1, $v1
    sw $t3, 0x1C($s0)
    lw $t2, 0x30($v0)
    nop
    sw $t2, 0x20($s0)
3:
    lh $t5, 0x52($s0)
    lui $at, %hi(riders+0x51A)
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $at, $at, $t6
    li $t4, 0x1
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(PanDraw)
    sb $t4, %lo(riders+0x51A)($at)
    addiu $a1, $a1, %lo(PanDraw)
    addiu $a0, $a0, %lo(scene_draw_list_3)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80060914 PanRise
# WHAT IT DOES: Sends a pan up from the rider who used it.
# HOW: Waits its turn, then rises faster and faster over him, growing to 16
#   64ths. Above 160 units it goes over to its target.
# Entry: the pan. Exit: the target's attack_coming.
.section .text.PanRise, "ax", @progbits
.globl PanRise
PanRise:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x56($a0)
    move $a2, $a0
    bne $v0, $zero, 12f
     lui $t6, %hi(race_paused)
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    lui $at, 0x1                         # 0x00010000
    bne $t6, $zero, 11f
     lui $t2, %hi(xform_identity)
    lw $t7, 0x4C($a0)
    lw $t9, 0x48($a0)
    addu $t8, $t7, $at
    addu $t0, $t9, $t8
    sw $t8, 0x4C($a0)
    sw $t0, 0x48($a0)
    addiu $t2, $t2, %lo(xform_identity)
    lw $at, 0x0($t2)
    lh $t5, 0x50($a0)
    sw $at, 0x24($a0)
    lw $t4, 0x4($t2)
    sll $t6, $t5, 2
    sw $t4, 0x28($a0)
    lw $at, 0x8($t2)
    subu $t6, $t6, $t5
    sw $at, 0x2C($a0)
    lw $t4, 0xC($t2)
    sll $t6, $t6, 5
    sw $t4, 0x30($a0)
    lw $at, 0x10($t2)
    lh $v0, 0x54($a0)
    sw $at, 0x34($a0)
    lw $t4, 0x14($t2)
    addu $t6, $t6, $t5
    sw $t4, 0x38($a0)
    lw $at, 0x18($t2)
    sll $t6, $t6, 2
    sw $at, 0x3C($a0)
    lw $t4, 0x1C($t2)
    lh $t2, 0x24($a0)
    lui $t7, %hi(riders)
    multu $t2, $v0
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addiu $t7, $t7, %lo(riders)
    addu $v1, $t6, $t7
    sw $t4, 0x40($a0)
    lw $t8, 0x28($v1)
    lui $a1, %hi(PanFall)
    sw $t8, 0x18($a0)
    lw $t9, 0x2C($v1)
    addiu $a1, $a1, %lo(PanFall)
    addu $t1, $t9, $t0
    sw $t1, 0x1C($a0)
    lw $t3, 0x30($v1)
    mflo $t4
    sw $t3, 0x20($a0)
    lh $t6, 0x26($a2)
    lh $t9, 0x28($a2)
    multu $t6, $v0
    lh $t3, 0x2A($a2)
    bgez $t4, 1f
     sra $t5, $t4, 6
    addiu $at, $t4, 0x3F
    sra $t5, $at, 6
1:
    sh $t5, 0x24($a2)
    lh $t5, 0x2C($a2)
    move $a0, $a2
    mflo $t7
    bgez $t7, 2f
     sra $t8, $t7, 6
    addiu $at, $t7, 0x3F
    sra $t8, $at, 6
2:
    multu $t9, $v0
    sh $t8, 0x26($a2)
    lh $t8, 0x2E($a2)
    mflo $t0
    bgez $t0, 3f
     sra $t1, $t0, 6
    addiu $at, $t0, 0x3F
    sra $t1, $at, 6
3:
    multu $t3, $v0
    sh $t1, 0x28($a2)
    lh $t1, 0x30($a2)
    mflo $t2
    bgez $t2, 4f
     sra $t4, $t2, 6
    addiu $at, $t2, 0x3F
    sra $t4, $at, 6
4:
    multu $t5, $v0
    sh $t4, 0x2A($a2)
    lh $t4, 0x32($a2)
    mflo $t6
    bgez $t6, 5f
     sra $t7, $t6, 6
    addiu $at, $t6, 0x3F
    sra $t7, $at, 6
5:
    multu $t8, $v0
    sh $t7, 0x2C($a2)
    lh $t7, 0x34($a2)
    mflo $t9
    bgez $t9, 6f
     sra $t0, $t9, 6
    addiu $at, $t9, 0x3F
    sra $t0, $at, 6
6:
    multu $t1, $v0
    sh $t0, 0x2E($a2)
    addiu $t0, $v0, 0x1
    mflo $t3
    bgez $t3, 7f
     sra $t2, $t3, 6
    addiu $at, $t3, 0x3F
    sra $t2, $at, 6
7:
    multu $t4, $v0
    sh $t2, 0x30($a2)
    lui $t3, 0xFFFF                      # 0xFFFF0000
    mflo $t5
    bgez $t5, 8f
     sra $t6, $t5, 6
    addiu $at, $t5, 0x3F
    sra $t6, $at, 6
8:
    multu $t7, $v0
    sh $t6, 0x32($a2)
    mflo $t8
    bgez $t8, 9f
     sra $t9, $t8, 6
    addiu $at, $t8, 0x3F
    sra $t9, $at, 6
9:
    li $at, 0x10
    beq $v0, $at, 10f
     sh $t9, 0x34($a2)
    sh $t0, 0x54($a2)
10:
    lw $t1, 0x48($a2)
    lui $at, 0xA0                        # 0x00A00001
    ori $at, $at, 0x1
    slt $at, $t1, $at
    bne $at, $zero, 11f
     nop
    sw $t3, 0x4C($a2)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
11:
    lh $t4, 0x52($a2)
    lui $at, %hi(riders+0x51A)
    sll $t5, $t4, 2
    subu $t5, $t5, $t4
    sll $t5, $t5, 5
    addu $t5, $t5, $t4
    sll $t5, $t5, 2
    subu $t5, $t5, $t4
    sll $t5, $t5, 2
    addu $at, $at, $t5
    li $t2, 0x1
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(PanDraw)
    sb $t2, %lo(riders+0x51A)($at)
    addiu $a1, $a1, %lo(PanDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_3)
    b 13f
     lw $ra, 0x14($sp)
12:
    lbu $t6, %lo(race_paused)($t6)
    addiu $t7, $v0, -0x1
    bne $t6, $zero, 13f
     lw $ra, 0x14($sp)
    sh $t7, 0x56($a2)
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80060BC4 PanInit
# WHAT IT DOES: Sets a pan up.
# HOW: Tiny, at its sender's middle, with the sound of throwing.
# Entry: the pan. Exit: nothing.
.section .text.PanInit, "ax", @progbits
.globl PanInit
PanInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    li $t6, 0x1
    li $t7, 0x1
    move $s0, $a0
    sh $t6, 0x54($a0)
    sw $zero, 0x48($a0)
    sw $zero, 0x4C($a0)
    sb $t7, 0x59($a0)
    lh $t8, 0x50($s0)
    lui $t1, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t9, 0x1C
    addiu $t1, $t1, %lo(riders)
    addu $a1, $t0, $t1
    li $a0, 0xD
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lui $a1, %hi(PanRise)
    addiu $a1, $a1, %lo(PanRise)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80060C4C PanMakeAll
# WHAT IT DOES: Uses the pans: one for every rider but the one who has them.
# HOW: Each goes up three frames after the one before.
# Entry: the rider's number. Exit: nothing.
.section .text.PanMakeAll, "ax", @progbits
.globl PanMakeAll
PanMakeAll:
    addiu $sp, $sp, -0x30
    sw $s5, 0x28($sp)
    lui $s5, %hi(rider_count)
    addiu $s5, $s5, %lo(rider_count)
    sw $s2, 0x1C($sp)
    lb $t7, 0x0($s5)
    sll $s2, $a0, 16
    sra $t6, $s2, 16
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    move $s2, $t6
    sw $ra, 0x2C($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $a0, 0x30($sp)
    move $s1, $zero
    blez $t7, 3f
     move $s0, $zero
    lui $s3, %hi(PanInit)
    addiu $s3, $s3, %lo(PanInit)
    li $s4, 0x3
1:
    beq $s2, $s0, 2f
     move $a0, $s3
    move $a1, $zero
    jal ObjectMakeRaw
     li $a2, 0x1E
    beq $v0, $zero, 2f
     nop
    multu $s1, $s4
    sh $s2, 0x50($v0)
    sh $s0, 0x52($v0)
    addiu $s1, $s1, 0x1
    mflo $t8
    sh $t8, 0x56($v0)
    nop
2:
    lb $t9, 0x0($s5)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t9
    bne $at, $zero, 1b
     nop
3:
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
