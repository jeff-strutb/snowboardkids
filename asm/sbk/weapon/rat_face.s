# The rat face: it comes down over the rider who uses it, takes coins from all
# the others, and flies off. Its pictures follow a script.

.set noreorder
.set noat
.set nomacro

# @routine 800643B4 RatFaceSetStep
# WHAT IT DOES: Shows a step of the face's script.
# HOW: Takes its time and flags and finds its picture.
# Entry: the face, the step. Exit: nothing.
.section .text.RatFaceSetStep, "ax", @progbits
.globl RatFaceSetStep
RatFaceSetStep:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x30($a0)
    lhu $t6, 0x0($a1)
    move $s0, $a0
    sh $t6, 0x34($a0)
    lhu $t7, 0x2($a1)
    nop
    sh $t7, 0x36($a0)
    lui $a0, %hi(loaded_blocks+0x3C)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     sw $a1, 0x24($sp)
    lw $t8, 0x24($sp)
    move $a0, $v0
    lhu $a1, 0x4($t8)
    addiu $a2, $s0, 0x44
    jal SpriteFind
     addiu $a3, $s0, 0x40
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80064414 RatFaceAdvance
# WHAT IT DOES: Moves the face's script on by a frame.
# HOW: Counts the step's time down, then takes the next step.
# Entry: the face. Exit: 1 when the script is over, else 0; no caller looks.
.section .text.RatFaceAdvance, "ax", @progbits
.globl RatFaceAdvance
RatFaceAdvance:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x34($a0)
    nop
    andi $t6, $v0, 0x7FFF
    bne $t6, $zero, 2f
     addiu $t8, $v0, -0x1
    andi $t7, $v0, 0x8000
    beq $t7, $zero, 1f
     nop
    b 3f
     li $v0, 0x1
1:
    lw $a1, 0x30($a0)
    jal RatFaceSetStep
     addiu $a1, $a1, 0x6
    b 3f
     move $v0, $zero
2:
    sh $t8, 0x34($a0)
    move $v0, $zero
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80064470 RatFaceDraw
# WHAT IT DOES: Draws the face.
# HOW: A 16 colour picture 32 wide on a square turned to the eye; tall pictures
#   have corners of their own.
# Entry: the face. Exit: nothing.
.section .text.RatFaceDraw, "ax", @progbits
.globl RatFaceDraw
RatFaceDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xA0
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x58($a0)
1:
    lbu $t8, 0x58($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x58($s0)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x7C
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
    lw $t8, 0x18($s0)
    nop
    sw $t8, 0x90($sp)
    lw $t6, 0x1C($s0)
    nop
    sw $t6, 0x94($sp)
    lw $t9, 0x20($s0)
    jal MatrixMake
     sw $t9, 0x98($sp)
    sw $v0, 0x38($s0)
2:
    lw $t7, 0x38($s0)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 7f
     addiu $v1, $v1, %lo(gfx_next)
    lh $t8, 0x36($s0)
    li $ra, 0x20
    andi $t6, $t8, 0x4
    beq $t6, $zero, 3f
     lui $t8, 0x600                       # 0x06000000
    li $t9, 0x4
    li $ra, 0x40
    b 4f
     sw $t9, 0x74($sp)
3:
    sw $zero, 0x74($sp)
4:
    lw $v0, 0x0($v1)
    lui $t6, %hi(cutout_setup_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t6, $t6, %lo(cutout_setup_dl)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x44($s0)
    lui $t7, 0x708                       # 0x07080200
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x200
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sll $t0, $ra, 5
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $t4, 0x0($v1)
    addiu $t0, $t0, 0x3
    sra $t8, $t0, 2
    addiu $t0, $t8, -0x1
    addiu $t9, $t4, 0x8
    sw $t9, 0x0($v1)
    slti $at, $t0, 0x7FF
    lui $t7, 0xF300                      # 0xF3000000
    beq $at, $zero, 5f
     sw $t7, 0x0($t4)
    b 6f
     move $t5, $t0
5:
    li $t5, 0x7FF
6:
    andi $t6, $t5, 0xFFF
    sll $t9, $t6, 12
    lui $at, 0x700                       # 0x07000000
    or $t7, $t9, $at
    ori $t8, $t7, 0x400
    sw $t8, 0x4($t4)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF540                      # 0xF5400400
    ori $t8, $t8, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    addiu $t8, $ra, -0x1
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sll $t6, $t8, 2
    lui $t7, 0xF200                      # 0xF2000000
    lui $at, 0x7                         # 0x0007C000
    ori $at, $at, 0xC000
    andi $t9, $t6, 0xFFF
    sw $t7, 0x0($v0)
    or $t7, $t9, $at
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x40($s0)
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
    lui $t8, 0x102                       # 0x01020040
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v0)
    lw $t6, 0x38($s0)
    lui $t7, 0x100                       # 0x01000040
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t8, %hi(billboard_mtx)
    sw $t7, 0x0($v0)
    lw $t8, %lo(billboard_mtx)($t8)
    lui $t9, 0x400                       # 0x0400103F
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x103F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0x74($sp)
    lui $t6, %hi(rat_face_corners)
    addiu $t6, $t6, %lo(rat_face_corners)
    sll $t8, $t7, 4
    addu $t9, $t8, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x6                         # 0x00060200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xB106                      # 0xB1060402
    ori $t8, $t8, 0x402
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
7:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 800647E0 RatFaceLeave
# WHAT IT DOES: Flies the face off upwards, then is done.
# HOW: Faster and faster over its rider's head, until it is 48 units up.
# Entry: the face. Exit: nothing.
.section .text.RatFaceLeave, "ax", @progbits
.globl RatFaceLeave
RatFaceLeave:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a3, $a0
    lhu $t7, 0x10($a3)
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
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    sw $a3, 0x48($sp)
    jal TurnXY
     addiu $a0, $sp, 0x24
    lw $a3, 0x48($sp)
    addiu $a0, $sp, 0x24
    addiu $a1, $a3, 0x24
    jal TurnPoint
     addiu $a2, $a3, 0x18
    lw $a3, 0x48($sp)
    lui $t2, %hi(riders)
    lhu $t0, 0x10($a3)
    addiu $t2, $t2, %lo(riders)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addu $v0, $t1, $t2
    lw $t4, 0x28($v0)
    lw $t3, 0x18($a3)
    lw $t6, 0x1C($a3)
    addu $t5, $t3, $t4
    sw $t5, 0x18($a3)
    lw $t7, 0x2C($v0)
    lw $v1, 0x50($a3)
    addu $t8, $t6, $t7
    lw $a0, 0x54($a3)
    addu $t9, $t8, $v1
    lui $at, 0x1                         # 0x00010000
    sw $t9, 0x1C($a3)
    lw $t1, 0x30($v0)
    addu $t4, $a0, $at
    lw $t0, 0x20($a3)
    lui $at, 0x30                        # 0x00300001
    ori $at, $at, 0x1
    addu $t3, $v1, $a0
    slt $at, $t3, $at
    addu $t2, $t0, $t1
    sw $t2, 0x20($a3)
    sw $t3, 0x50($a3)
    bne $at, $zero, 1f
     sw $t4, 0x54($a3)
    jal ObjectFree
     move $a0, $a3
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(RatFaceDraw)
    addiu $a1, $a1, %lo(RatFaceDraw)
    addiu $a0, $a0, %lo(scene_draw_list_4)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 80064914 RatFaceTakeCoins
# WHAT IT DOES: Takes the coins: up to 166 a frame from every other rider in the
#   race, given to the one who used the face.
# HOW: Runs until the script says go, with a sound where it asks for one.
# Entry: the face. Exit: the riders' coins.
.section .text.RatFaceTakeCoins, "ax", @progbits
.globl RatFaceTakeCoins
RatFaceTakeCoins:
    addiu $sp, $sp, -0x68
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x1C($sp)
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    bne $t6, $zero, 5f
     sw $s0, 0x18($sp)
    lhu $t7, 0x10($s1)
    li $s4, 0x60C
    multu $t7, $s4
    lui $s3, %hi(riders)
    addiu $s3, $s3, %lo(riders)
    addiu $s0, $sp, 0x44
    move $a0, $s0
    mflo $t8
    addu $v0, $s3, $t8
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     nop
    move $a0, $s0
    addiu $a1, $s1, 0x24
    jal TurnPoint
     addiu $a2, $s1, 0x18
    lhu $t9, 0x10($s1)
    lw $t1, 0x18($s1)
    multu $t9, $s4
    lw $t4, 0x1C($s1)
    lw $t7, 0x20($s1)
    move $a0, $s1
    mflo $t0
    addu $v0, $s3, $t0
    lw $t2, 0x28($v0)
    nop
    addu $t3, $t1, $t2
    sw $t3, 0x18($s1)
    lw $t5, 0x2C($v0)
    nop
    addu $t6, $t4, $t5
    sw $t6, 0x1C($s1)
    lw $t8, 0x30($v0)
    nop
    addu $t9, $t7, $t8
    jal RatFaceAdvance
     sw $t9, 0x20($s1)
    lui $s0, %hi(riders)
    lui $s2, %hi(frame_counter)
    addiu $s2, $s2, %lo(frame_counter)
    addiu $s0, $s0, %lo(riders)
1:
    lb $t0, 0x13($s0)
    nop
    beq $t0, $zero, 3f
     nop
    lhu $t1, 0x10($s1)
    lhu $t2, 0x0($s0)
    nop
    beq $t1, $t2, 3f
     nop
    lw $v0, 0x568($s0)
    nop
    slti $at, $v0, 0xA6
    bne $at, $zero, 2f
     move $a1, $v0
    b 2f
     li $a1, 0xA6
2:
    subu $t3, $v0, $a1
    sw $t3, 0x568($s0)
    lhu $t4, 0x10($s1)
    nop
    multu $t4, $s4
    mflo $t5
    addu $a0, $s3, $t5
    jal RiderEarnMoney
     nop
3:
    addiu $s0, $s0, 0x60C
    bne $s0, $s2, 1b
     nop
    lh $v0, 0x36($s1)
    nop
    andi $t6, $v0, 0x8
    beq $t6, $zero, 4f
     andi $t1, $v0, 0x1
    lhu $t7, 0x10($s1)
    li $a0, 0x69
    multu $t7, $s4
    li $a2, 0x7F
    li $a3, 0x32
    mflo $t8
    addu $a1, $s3, $t8
    jal SoundRequestOnce
     addiu $a1, $a1, 0x28
    lh $t9, 0x36($s1)
    nop
    andi $t0, $t9, 0xFFF7
    sh $t0, 0x36($s1)
    lh $v0, 0x36($s1)
    nop
    andi $t1, $v0, 0x1
4:
    beq $t1, $zero, 5f
     nop
    lhu $t2, 0x10($s1)
    sw $zero, 0x54($s1)
    multu $t2, $s4
    sw $zero, 0x50($s1)
    li $a0, 0x6A
    li $a2, 0x7F
    li $a3, 0x32
    mflo $t3
    addu $a1, $s3, $t3
    jal SoundRequestOnce
     addiu $a1, $a1, 0x28
    lui $a1, %hi(RatFaceLeave)
    addiu $a1, $a1, %lo(RatFaceLeave)
    jal ObjectSetUpdate
     move $a0, $s1
5:
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(RatFaceDraw)
    addiu $a1, $a1, %lo(RatFaceDraw)
    addiu $a0, $a0, %lo(scene_draw_list_4)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80064B28 RatFaceHop
# WHAT IT DOES: Lets the face hop up and come down again, then it starts to
#   take.
# HOW: Falls under its weight on to its place above the rider.
# Entry: the face. Exit: nothing.
.section .text.RatFaceHop, "ax", @progbits
.globl RatFaceHop
RatFaceHop:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x50
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lhu $t7, 0x10($s0)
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
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     addiu $a0, $sp, 0x2C
    addiu $a0, $sp, 0x2C
    addiu $a1, $s0, 0x24
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lhu $t0, 0x10($s0)
    lui $t2, %hi(riders)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t2, %lo(riders)
    addu $v0, $t1, $t2
    lw $t4, 0x28($v0)
    lw $t3, 0x18($s0)
    lw $t6, 0x1C($s0)
    addu $t5, $t3, $t4
    sw $t5, 0x18($s0)
    lw $t7, 0x2C($v0)
    lw $v1, 0x50($s0)
    addu $t8, $t6, $t7
    addu $t9, $t8, $v1
    sw $t9, 0x1C($s0)
    lw $t1, 0x30($v0)
    lw $t3, 0x54($s0)
    lw $t0, 0x20($s0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    addu $t4, $t3, $at
    addu $t6, $v1, $t4
    addu $t2, $t0, $t1
    sw $t2, 0x20($s0)
    sw $t4, 0x54($s0)
    bgtz $t6, 1f
     sw $t6, 0x50($s0)
    sw $zero, 0x50($s0)
    li $a0, 0x68
    addiu $a1, $v0, 0x28
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    jal RatFaceAdvance
     move $a0, $s0
    lui $a1, %hi(RatFaceTakeCoins)
    addiu $a1, $a1, %lo(RatFaceTakeCoins)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(RatFaceDraw)
    addiu $a1, $a1, %lo(RatFaceDraw)
    addiu $a0, $a0, %lo(scene_draw_list_4)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80064C68 RatFaceHold
# WHAT IT DOES: Holds the face over its rider until the script says go.
# HOW: Then gives it a push of five units upwards.
# Entry: the face. Exit: nothing.
.section .text.RatFaceHold, "ax", @progbits
.globl RatFaceHold
RatFaceHold:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x50
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lhu $t7, 0x10($s0)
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
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     addiu $a0, $sp, 0x2C
    addiu $a0, $sp, 0x2C
    addiu $a1, $s0, 0x24
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lhu $t0, 0x10($s0)
    lui $t2, %hi(riders)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t2, %lo(riders)
    addu $v0, $t1, $t2
    lw $t4, 0x28($v0)
    lw $t3, 0x18($s0)
    lw $t6, 0x1C($s0)
    addu $t5, $t3, $t4
    sw $t5, 0x18($s0)
    lw $t7, 0x2C($v0)
    lw $t9, 0x20($s0)
    addu $t8, $t6, $t7
    sw $t8, 0x1C($s0)
    lw $t0, 0x30($v0)
    move $a0, $s0
    addu $t1, $t9, $t0
    jal RatFaceAdvance
     sw $t1, 0x20($s0)
    lh $t2, 0x36($s0)
    move $a0, $s0
    beq $t2, $zero, 1f
     lui $a1, %hi(RatFaceHop)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RatFaceHop)
    lw $t3, 0x50($s0)
    lui $v0, 0x5                         # 0x00050000
    addu $t4, $t3, $v0
    sw $v0, 0x54($s0)
    sw $t4, 0x50($s0)
1:
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(RatFaceDraw)
    addiu $a1, $a1, %lo(RatFaceDraw)
    addiu $a0, $a0, %lo(scene_draw_list_4)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80064D88 RatFaceDrop
# WHAT IT DOES: Drops the face from above on to its place over the rider.
# HOW: Faster and faster, from 48 units up.
# Entry: the face. Exit: nothing.
.section .text.RatFaceDrop, "ax", @progbits
.globl RatFaceDrop
RatFaceDrop:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x50
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lhu $t7, 0x10($s0)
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
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     addiu $a0, $sp, 0x2C
    addiu $a0, $sp, 0x2C
    addiu $a1, $s0, 0x24
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lhu $t0, 0x10($s0)
    lui $t2, %hi(riders)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t2, %lo(riders)
    addu $v0, $t1, $t2
    lw $t4, 0x28($v0)
    lw $t3, 0x18($s0)
    lw $t6, 0x1C($s0)
    addu $t5, $t3, $t4
    sw $t5, 0x18($s0)
    lw $t7, 0x2C($v0)
    lw $v1, 0x50($s0)
    addu $t8, $t6, $t7
    addu $t9, $t8, $v1
    sw $t9, 0x1C($s0)
    lw $t1, 0x30($v0)
    lw $a0, 0x54($s0)
    lw $t0, 0x20($s0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    addu $t3, $v1, $a0
    addu $t4, $a0, $at
    addu $t2, $t0, $t1
    sw $t2, 0x20($s0)
    sw $t3, 0x50($s0)
    bgtz $t3, 1f
     sw $t4, 0x54($s0)
    lui $a1, %hi(RatFaceHold)
    sw $zero, 0x50($s0)
    addiu $a1, $a1, %lo(RatFaceHold)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(RatFaceDraw)
    addiu $a1, $a1, %lo(RatFaceDraw)
    addiu $a0, $a0, %lo(scene_draw_list_4)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80064EAC RatFaceInit
# WHAT IT DOES: Starts a rat face for the rider in arg.
# HOW: 40 units over him and 48 more to fall, at the start of its script.
# Entry: the face. Exit: nothing.
.section .text.RatFaceInit, "ax", @progbits
.globl RatFaceInit
RatFaceInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lui $t6, 0x28                        # 0x00280000
    lui $t7, 0x30                        # 0x00300000
    lui $a1, %hi(rat_face_script)
    move $s0, $a0
    sw $zero, 0x24($a0)
    sw $t6, 0x28($a0)
    sw $zero, 0x2C($a0)
    sh $zero, 0x3C($a0)
    sw $zero, 0x4C($a0)
    sw $t7, 0x50($a0)
    sw $zero, 0x54($a0)
    jal RatFaceSetStep
     addiu $a1, $a1, %lo(rat_face_script)
    lhu $t8, 0x10($s0)
    lui $t1, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t9, 0x28
    addiu $t1, $t1, %lo(riders)
    addu $a1, $t0, $t1
    li $a0, 0x66
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lui $a1, %hi(RatFaceDrop)
    addiu $a1, $a1, %lo(RatFaceDrop)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
