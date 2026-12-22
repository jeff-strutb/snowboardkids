# The start signal: it comes down in front of the riders, counts them off, and
# goes up again.

.set noreorder
.set noat
.set nomacro

# @routine 80065808 StartSignalDraw
# WHAT IT DOES: Draws the start signal.
# HOW: Turned to the eye; two pictures of 48 by 40, the fixed one and the one
#   that changes.
# Entry: the signal. Exit: nothing.
.section .text.StartSignalDraw, "ax", @progbits
.globl StartSignalDraw
StartSignalDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xC8
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x48($a0)
1:
    lbu $t8, 0x48($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x48($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x9C
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($a1)
    nop
    sw $t8, 0xB0($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0xB4($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0xC8($sp)
    jal MatrixMake
     sw $t9, 0xB8($sp)
    lw $a1, 0xC8($sp)
    nop
    sw $v0, 0x34($a1)
2:
    lw $t7, 0x34($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(cutout_setup_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(cutout_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD48                      # 0xFD480017
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x17
    sw $t8, 0x0($v0)
    lw $t6, 0x3C($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF548                      # 0xF5480600
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x600
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x706                       # 0x070600A0
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xA0
    lui $t8, 0xF400                      # 0xF4000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400600
    ori $t6, $t6, 0x600
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xC                         # 0x000C00A0
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xA0
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x38($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x34($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(start_signal_corners)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400207F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x207F
    addiu $t6, $t6, %lo(start_signal_corners)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD48                      # 0xFD480017
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x17
    sw $t9, 0x0($v0)
    lw $t7, 0x44($a1)
    lui $t9, 0x708                       # 0x07080200
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF548                      # 0xF5480600
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x600
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x706                       # 0x070600A0
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0xA0
    lui $t9, 0xF400                      # 0xF4000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x8                         # 0x00080200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF540                      # 0xF5400600
    ori $t7, $t7, 0x600
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xC                         # 0x000C00A0
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0xA0
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x40($a1)
    lui $t8, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x700                       # 0x07000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE                         # 0x000E0A08
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xB10E                      # 0xB10E0C0A
    ori $t8, $t8, 0xC0A
    ori $t6, $t6, 0xA08
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0xC8
    jr $ra
     nop

# @routine 80065CB8 StartSignalLeave
# WHAT IT DOES: Takes the signal up and away, then is done.
# HOW: Faster and faster, until wait is over.
# Entry: the signal. Exit: nothing.
.section .text.StartSignalLeave, "ax", @progbits
.globl StartSignalLeave
StartSignalLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v1, 0x30($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     addiu $t9, $v1, -0x1
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    addiu $t8, $v0, 0x2000
    addu $t7, $t6, $v0
    sw $t7, 0x1C($a0)
    sw $t8, 0x28($a0)
    b 2f
     sh $t9, 0x30($a0)
1:
    jal ObjectFree
     move $a0, $a2
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(StartSignalDraw)
    addiu $a1, $a1, %lo(StartSignalDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_3)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80065D24 StartSignalCount
# WHAT IT DOES: Waits, then runs through the pictures of the signal.
# HOW: 20 frames, the sound with the first picture, a new one every other frame.
#   After the eleventh step it leaves over 60 frames. It is already rising a
#   little all the time.
# Entry: the signal. Exit: nothing.
.section .text.StartSignalCount, "ax", @progbits
.globl StartSignalCount
StartSignalCount:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x30($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     addiu $t3, $v0, -0x1
    lh $t6, 0x32($a0)
    li $a0, 0x9
    bne $t6, $zero, 1f
     addiu $a1, $s0, 0x18
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
1:
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lh $a1, 0x32($s0)
    move $a0, $v0
    sra $t7, $a1, 1
    addiu $a1, $t7, 0x3B
    andi $t8, $a1, 0xFFFF
    move $a1, $t8
    addiu $a2, $s0, 0x44
    jal SpriteFind
     addiu $a3, $s0, 0x40
    lh $t9, 0x32($s0)
    li $t2, 0x3C
    addiu $t0, $t9, 0x1
    sh $t0, 0x32($s0)
    lh $t1, 0x32($s0)
    move $a0, $s0
    slti $at, $t1, 0xB
    bne $at, $zero, 3f
     lui $a1, %hi(StartSignalLeave)
    sh $t2, 0x30($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(StartSignalLeave)
    b 4f
     lw $v0, 0x28($s0)
2:
    sh $t3, 0x30($s0)
3:
    lw $v0, 0x28($s0)
4:
    lw $t4, 0x1C($s0)
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(StartSignalDraw)
    addiu $t6, $v0, 0xC00
    addu $t5, $t4, $v0
    sw $t5, 0x1C($s0)
    sw $t6, 0x28($s0)
    addiu $a1, $a1, %lo(StartSignalDraw)
    addiu $a0, $a0, %lo(scene_draw_list_3)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80065E0C StartSignalDescend
# WHAT IT DOES: Brings the signal down.
# HOW: Slower and slower; at rest it waits 20 frames.
# Entry: the signal. Exit: nothing.
.section .text.StartSignalDescend, "ax", @progbits
.globl StartSignalDescend
StartSignalDescend:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v1, 0x30($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     li $t0, 0x14
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    addiu $t9, $v1, -0x1
    addiu $t8, $v0, -0x2000
    subu $t7, $t6, $v0
    sw $t7, 0x1C($a0)
    sw $t8, 0x28($a0)
    b 2f
     sh $t9, 0x30($a0)
1:
    sh $t0, 0x30($a2)
    sh $zero, 0x32($a2)
    lui $a1, %hi(StartSignalCount)
    addiu $a1, $a1, %lo(StartSignalCount)
    sw $a2, 0x18($sp)
    jal ObjectSetUpdate
     move $a0, $a2
    lw $a2, 0x18($sp)
    nop
2:
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(StartSignalDraw)
    addiu $a1, $a1, %lo(StartSignalDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_3)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80065E90 StartSignalInit
# WHAT IT DOES: Sets the start signal up over the course.
# HOW: 112 units before the first rider, 32 above the ground; from there it
#   works out backwards where and how fast it has to begin to come to rest there
#   after 64 frames.
# Entry: the signal. Exit: nothing.
.section .text.StartSignalInit, "ax", @progbits
.globl StartSignalInit
StartSignalInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x18($a0)
    lui $t6, %hi(riders+0x24)
    lw $t6, %lo(riders+0x24)($t6)
    lui $at, 0xFF90                      # 0xFF900000
    addu $t7, $t6, $at
    move $s0, $a0
    sw $t7, 0x20($a0)
    sw $zero, 0x28($a0)
    lw $a2, 0x20($s0)
    move $a0, $zero
    jal GroundCellFind
     move $a1, $zero
    lw $a1, 0x18($s0)
    lw $a2, 0x20($s0)
    jal GroundHeight
     move $a0, $v0
    lui $at, 0x20                        # 0x00200000
    addu $t8, $v0, $at
    lw $v1, 0x28($s0)
    sw $t8, 0x1C($s0)
    li $v0, 0x40
    move $a0, $zero
1:
    lh $t2, 0x30($s0)
    lw $t0, 0x1C($s0)
    addiu $t3, $t2, 0x1
    sh $t3, 0x30($s0)
    lh $t7, 0x30($s0)
    addiu $t9, $v1, 0x2000
    addiu $t8, $t7, 0x1
    sh $t8, 0x30($s0)
    lh $t2, 0x30($s0)
    addu $t1, $t0, $t9
    addiu $t4, $t9, 0x2000
    addu $t6, $t1, $t4
    sw $t9, 0x28($s0)
    sw $t1, 0x1C($s0)
    addiu $t3, $t2, 0x1
    sh $t3, 0x30($s0)
    addiu $t9, $t4, 0x2000
    lh $t7, 0x30($s0)
    addu $t1, $t6, $t9
    sw $t6, 0x1C($s0)
    addiu $v1, $t9, 0x2000
    sw $t4, 0x28($s0)
    sw $t9, 0x28($s0)
    addu $t6, $t1, $v1
    sw $t1, 0x1C($s0)
    addiu $a0, $a0, 0x4
    addiu $t8, $t7, 0x1
    sh $t8, 0x30($s0)
    sw $t6, 0x1C($s0)
    bne $a0, $v0, 1b
     sw $v1, 0x28($s0)
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x3A
    addiu $a2, $s0, 0x3C
    jal SpriteFind
     addiu $a3, $s0, 0x38
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x3B
    addiu $a2, $s0, 0x44
    jal SpriteFind
     addiu $a3, $s0, 0x40
    lui $a1, %hi(StartSignalDescend)
    addiu $a1, $a1, %lo(StartSignalDescend)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
