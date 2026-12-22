# The burst seen where a shot or an item strikes.

.set noreorder
.set noat
.set nomacro

# @routine 8004E02C HitBurstDraw
# WHAT IT DOES: Draws a burst into the current view.
# HOW: The matrix is made on the frame's first view and kept for the others.
#   Two frames to an image, a 32 by 32 one.
# Entry: the burst. Exit: nothing.
.section .text.HitBurstDraw, "ax", @progbits
.globl HitBurstDraw
HitBurstDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xA8
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lui $t7, %hi(xform_identity)
    addiu $t7, $t7, %lo(xform_identity)
    lw $at, 0x0($t7)
    addiu $a0, $sp, 0x88
    sw $at, 0x0($a0)
    lw $t6, 0x4($t7)
    nop
    sw $t6, 0x4($a0)
    lw $at, 0x8($t7)
    nop
    sw $at, 0x8($a0)
    lw $t6, 0xC($t7)
    nop
    sw $t6, 0xC($a0)
    lw $at, 0x10($t7)
    nop
    sw $at, 0x10($a0)
    lw $t6, 0x14($t7)
    nop
    sw $t6, 0x14($a0)
    lw $at, 0x18($t7)
    nop
    sw $at, 0x18($a0)
    lw $t6, 0x1C($t7)
    nop
    sw $t6, 0x1C($a0)
    lw $t9, 0x18($s0)
    nop
    sw $t9, 0x9C($sp)
    lw $t8, 0x1C($s0)
    nop
    sw $t8, 0xA0($sp)
    lw $t7, 0x20($s0)
    jal MatrixMake
     sw $t7, 0xA4($sp)
    sw $v0, 0x30($s0)
1:
    lw $t6, 0x30($s0)
    nop
    beq $t6, $zero, 3f
     lw $ra, 0x1C($sp)
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 2f
     lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t8, 0xBB00                      # 0xBB000001
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0x1
    li $t7, -0x1
    sw $t7, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFF33                      # 0xFF33FFFF
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0xFC12                      # 0xFC121824
    ori $t9, $t9, 0x1824
    ori $t8, $t8, 0xFFFF
    sw $t8, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x50                        # 0x005049D8
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t6, 0xB900                      # 0xB900031D
    ori $t6, $t6, 0x31D
    ori $t9, $t9, 0x49D8
    lui $a0, %hi(loaded_blocks+0x38)
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lhu $t8, 0x10($s0)
    lui $t6, %hi(burst_images)
    sll $t7, $t8, 1
    lh $t9, 0x24($s0)
    addu $t6, $t6, $t7
    lh $t6, %lo(burst_images)($t6)
    sra $t8, $t9, 1
    addu $a1, $t6, $t8
    andi $t7, $a1, 0xFFFF
    move $a1, $t7
    move $a0, $v0
    addiu $a2, $sp, 0x84
    jal SpriteFind
     addiu $a3, $sp, 0x80
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t8, 0x84($sp)
    lui $t6, 0x708                       # 0x07080200
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t5, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x70F                       # 0x070FF400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF400
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $ra, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t9, 0xF540                      # 0xF5400400
    ori $t9, $t9, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x7                         # 0x0007C07C
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t7, 0x80($sp)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x700                       # 0x07000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0xC000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t9, 0x30($s0)
    lui $t8, 0x100                       # 0x01000040
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x40
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, %hi(billboard_mtx)
    sw $t8, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t8, %hi(hit_burst_square)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x400                       # 0x0400103F
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x103F
    addiu $t8, $t8, %lo(hit_burst_square)
    sw $t8, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x6                         # 0x00060200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t9, 0xB106                      # 0xB1060402
    ori $t9, $t9, 0x402
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
2:
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 8004E3BC HitBurstUpdate
# WHAT IT DOES: Runs a burst for eight frames.
# HOW: Age -1 becomes 0 even in a pause, so that the first image shows.
# Entry: the burst. Exit: nothing.
.section .text.HitBurstUpdate, "ax", @progbits
.globl HitBurstUpdate
HitBurstUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lh $t7, 0x24($a0)
    li $at, 0x8
    addiu $t8, $t7, 0x1
    sh $t8, 0x24($a0)
    lh $t9, 0x24($a0)
    nop
    bne $t9, $at, 1f
     nop
    jal ObjectFree
     nop
    b 3f
     lw $ra, 0x14($sp)
1:
    lh $v0, 0x24($a2)
    lui $a0, %hi(scene_draw_list_6)
    bgez $v0, 2f
     addiu $a0, $a0, %lo(scene_draw_list_6)
    addiu $t0, $v0, 0x1
    sh $t0, 0x24($a2)
2:
    lui $a1, %hi(HitBurstDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(HitBurstDraw)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004E438 HitBurstInit
# WHAT IT DOES: Starts a burst, at the given place or beside its rider.
# HOW: Beside a rider, the offset up and forward is turned to the given
#   direction and added to where the rider is.
# Entry: the burst. Exit: nothing.
.section .text.HitBurstInit, "ax", @progbits
.globl HitBurstInit
HitBurstInit:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x34($a0)
    li $t6, -0x1
    move $s0, $a0
    bne $t7, $zero, 1f
     sh $t6, 0x24($a0)
    lh $t8, 0x38($a0)
    lui $t0, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t0, %lo(riders)
    addu $v0, $t9, $t0
    lh $a1, 0x36($s0)
    sw $v0, 0x58($sp)
    jal TurnY
     addiu $a0, $sp, 0x30
    sw $zero, 0x24($sp)
    lw $t1, 0x28($s0)
    addiu $a0, $sp, 0x30
    sw $t1, 0x28($sp)
    lw $t2, 0x2C($s0)
    addiu $a1, $sp, 0x24
    addiu $a2, $s0, 0x18
    jal TurnPoint
     sw $t2, 0x2C($sp)
    lw $v0, 0x58($sp)
    lw $t3, 0x18($s0)
    lw $t4, 0x1C($v0)
    lw $t6, 0x1C($s0)
    addu $t5, $t3, $t4
    sw $t5, 0x18($s0)
    lw $t7, 0x20($v0)
    lw $t9, 0x20($s0)
    addu $t8, $t6, $t7
    sw $t8, 0x1C($s0)
    lw $t0, 0x24($v0)
    nop
    addu $t1, $t9, $t0
    sw $t1, 0x20($s0)
1:
    jal HitBurstUpdate
     move $a0, $s0
    lui $a1, %hi(HitBurstUpdate)
    addiu $a1, $a1, %lo(HitBurstUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8004E518 HitBurstMakeAtRider
# WHAT IT DOES: Makes a burst beside a rider.
# HOW: Leaves the place for its first frame to work out.
# Entry: the rider's number, a direction, which burst, how far up and how far
#   forward. Exit: nothing.
.section .text.HitBurstMakeAtRider, "ax", @progbits
.globl HitBurstMakeAtRider
HitBurstMakeAtRider:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $a2, 0x20($sp)
    sw $a3, 0x24($sp)
    lh $a3, 0x22($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    lui $a0, %hi(HitBurstInit)
    addiu $a0, $a0, %lo(HitBurstInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x32
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    sh $zero, 0x34($v0)
    lh $t6, 0x1E($sp)
    nop
    sh $t6, 0x36($v0)
    lh $t7, 0x1A($sp)
    nop
    sh $t7, 0x38($v0)
    lw $t8, 0x24($sp)
    nop
    sw $t8, 0x28($v0)
    lw $t9, 0x28($sp)
    nop
    sw $t9, 0x2C($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004E594 HitBurstMakeAtPlace
# WHAT IT DOES: Makes a burst at a place.
# HOW: As HitBurstMakeAtRider, but runs later in the frame.
# Entry: the place, which burst. Exit: nothing.
.section .text.HitBurstMakeAtPlace, "ax", @progbits
.globl HitBurstMakeAtPlace
HitBurstMakeAtPlace:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    sw $a3, 0x24($sp)
    sll $t6, $a3, 16
    lui $a0, %hi(HitBurstInit)
    sra $a3, $t6, 16
    addiu $a0, $a0, %lo(HitBurstInit)
    li $a2, 0x2
    jal ObjectMakeRawWithArg
     li $a1, 0x5
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t8, 0x18($sp)
    li $t1, 0x1
    sw $t8, 0x18($v0)
    lw $t9, 0x1C($sp)
    nop
    sw $t9, 0x1C($v0)
    lw $t0, 0x20($sp)
    sh $t1, 0x34($v0)
    sw $t0, 0x20($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
