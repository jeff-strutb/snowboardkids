# The banner that slides in with how far a run is from the best time.

.set noreorder
.set noat
.set nomacro

# @routine 80064F4C RecordBannerDraw
# WHAT IT DOES: Draws the banner, in the first view only.
# HOW: A plate and a colour of figures for faster, others for slower.
# Entry: the banner. Exit: nothing.
.section .text.RecordBannerDraw, "ax", @progbits
.globl RecordBannerDraw
RecordBannerDraw:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 2f
     sw $ra, 0x1C($sp)
    lb $t7, 0x30($a0)
    lui $a0, %hi(loaded_blocks+0x3E)
    beq $t7, $zero, 1f
     nop
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lw $a0, 0x1C($s0)
    lh $a1, 0x22($s0)
    addiu $a0, $a0, -0x66
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x98
    lw $a1, 0x1C($s0)
    lw $a2, 0x20($s0)
    addiu $a0, $s0, 0x2C
    li $a3, 0xC
    jal LapScreenDrawTime
     addiu $a1, $a1, 0x26
    b 3f
     lw $ra, 0x1C($sp)
1:
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lw $a0, 0x1C($s0)
    lh $a1, 0x22($s0)
    addiu $a0, $a0, -0x62
    sll $t0, $a0, 16
    sra $a0, $t0, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x97
    lw $a1, 0x1C($s0)
    lw $a2, 0x20($s0)
    addiu $a0, $s0, 0x2C
    li $a3, 0x10
    jal LapScreenDrawTime
     addiu $a1, $a1, 0x22
2:
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006501C RecordBannerSlideOut
# WHAT IT DOES: Slides the banner out to the left, then is done.
# HOW: Four faster each frame, until the step is 56.
# Entry: the banner. Exit: nothing.
.section .text.RecordBannerSlideOut, "ax", @progbits
.globl RecordBannerSlideOut
RecordBannerSlideOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    li $at, 0x38
    addiu $t8, $v0, 0x4
    subu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $at, 1f
     sw $t8, 0x28($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(RecordBannerDraw)
    addiu $a1, $a1, %lo(RecordBannerDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006507C RecordBannerStand
# WHAT IT DOES: Lets the banner stand.
# HOW: Counts wait down, then slides it out.
# Entry: the banner. Exit: nothing.
.section .text.RecordBannerStand, "ax", @progbits
.globl RecordBannerStand
RecordBannerStand:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x18($a0)
    move $a2, $a0
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $zero, 1f
     sh $t7, 0x18($a0)
    lui $a1, %hi(RecordBannerSlideOut)
    addiu $a1, $a1, %lo(RecordBannerSlideOut)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(RecordBannerDraw)
    addiu $a1, $a1, %lo(RecordBannerDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800650D8 RecordBannerSlideIn
# WHAT IT DOES: Slides the banner in from the right.
# HOW: Four slower each frame; at rest it stands for 90 frames.
# Entry: the banner. Exit: nothing.
.section .text.RecordBannerSlideIn, "ax", @progbits
.globl RecordBannerSlideIn
RecordBannerSlideIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    addiu $t8, $v0, -0x4
    subu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $zero, 1f
     sw $t8, 0x28($a0)
    li $t0, 0x5A
    sh $t0, 0x18($a0)
    lui $a1, %hi(RecordBannerStand)
    addiu $a1, $a1, %lo(RecordBannerStand)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(RecordBannerDraw)
    addiu $a1, $a1, %lo(RecordBannerDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80065144 RecordBannerInit
# WHAT IT DOES: Sets the banner up.
# HOW: Takes the run's time and the saved one of the course apart.
# Entry: the banner. Exit: nothing.
.section .text.RecordBannerInit, "ax", @progbits
.globl RecordBannerInit
RecordBannerInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x2C
    li $t7, 0x1A4
    li $t8, 0x38
    sw $t6, 0x20($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x28($a0)
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    move $a3, $a0
    lui $t2, %hi(save_records)
    sll $t0, $t9, 2
    addiu $t1, $t0, 0x12A
    addiu $t2, $t2, %lo(save_records)
    lui $a0, %hi(clock_up)
    addiu $a0, $a0, %lo(clock_up)
    addu $a1, $t1, $t2
    addiu $a2, $a3, 0x2C
    jal TimeCompare
     sw $a3, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $a1, %hi(RecordBannerSlideIn)
    addiu $a1, $a1, %lo(RecordBannerSlideIn)
    jal ObjectSetUpdate
     sb $v0, 0x30($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
