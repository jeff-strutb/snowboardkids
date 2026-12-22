# What stands behind the ending's riders: two far pictures that scroll with
# the ride, and a third in front of them that comes down at the start and
# goes up at the end.

.set noreorder
.set noat
.set nomacro

# @routine 8003D3C0 BackdropDraw
# WHAT IT DOES: Draws the first backdrop.
# HOW: The picture at its place, in mode 1.
# Entry: the backdrop. Exit: nothing.
.section .text.BackdropDraw, "ax", @progbits
.globl BackdropDraw
BackdropDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $t6, $a0
    lh $a2, 0x18($t6)
    lh $a3, 0x1A($t6)
    addiu $a0, $a0, 0x20
    jal TileMapDraw
     li $a1, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D3F4 BackdropStandLast
# WHAT IT DOES: The first backdrop after its last ride: stands still.
# HOW: Drawn every frame; no routine follows.
# Entry: the backdrop. Exit: nothing.
.section .text.BackdropStandLast, "ax", @progbits
.globl BackdropStandLast
BackdropStandLast:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(back_draw_list)
    lui $a1, %hi(BackdropDraw)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(back_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D424 BackdropLastRideEnd
# WHAT IT DOES: The first backdrop, scrolling to the end of its last ride.
# HOW: Scrolls back by the speed while it is not at 0, and round when it
#   passes it; at step 0x3A of the scene it stops.
# Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
.section .text.BackdropLastRideEnd, "ax", @progbits
.globl BackdropLastRideEnd
BackdropLastRideEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    move $a2, $a0
    blez $t6, 1f
     lui $a1, %hi(BackdropDraw)
    addiu $v0, $a0, 0x20
    lui $t8, %hi(backdrop_speed)
    lbu $t8, %lo(backdrop_speed)($t8)
    lh $t7, 0x0($v0)
    lui $at, %hi(backdrop_scroll)
    subu $t9, $t7, $t8
    sh $t9, 0x0($v0)
    lh $t0, 0x0($v0)
    li $t1, 0x140
    sh $t0, %lo(backdrop_scroll)($at)
    lh $v1, 0x0($v0)
    nop
    bgtz $v1, 1f
     subu $t2, $t1, $v1
    sh $t2, 0x0($v0)
1:
    lui $a0, %hi(back_draw_list)
    addiu $a0, $a0, %lo(back_draw_list)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lui $t3, %hi(ending_step)
    lw $a2, 0x18($sp)
    lhu $t3, %lo(ending_step)($t3)
    li $at, 0x3A
    bne $t3, $at, 2f
     move $a0, $a2
    lui $a1, %hi(BackdropStandLast)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BackdropStandLast)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D4C0 BackdropLastRide
# WHAT IT DOES: The first backdrop, scrolling back through its last ride.
# HOW: As BackdropLastRideEnd; at step 0x39 it is moved right and shows the top of
#   the picture.
# Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
.section .text.BackdropLastRide, "ax", @progbits
.globl BackdropLastRide
BackdropLastRide:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    move $a2, $a0
    blez $t6, 1f
     lui $a1, %hi(BackdropDraw)
    addiu $v0, $a0, 0x20
    lui $t8, %hi(backdrop_speed)
    lbu $t8, %lo(backdrop_speed)($t8)
    lh $t7, 0x0($v0)
    lui $at, %hi(backdrop_scroll)
    subu $t9, $t7, $t8
    sh $t9, 0x0($v0)
    lh $t0, 0x0($v0)
    li $t1, 0x140
    sh $t0, %lo(backdrop_scroll)($at)
    lh $v1, 0x0($v0)
    nop
    bgtz $v1, 1f
     subu $t2, $t1, $v1
    sh $t2, 0x0($v0)
1:
    lui $a0, %hi(back_draw_list)
    addiu $a0, $a0, %lo(back_draw_list)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     sw $a2, 0x28($sp)
    lui $t3, %hi(ending_step)
    lw $a2, 0x28($sp)
    lhu $t3, %lo(ending_step)($t3)
    li $at, 0x39
    bne $t3, $at, 2f
     move $a0, $a2
    lui $a1, %hi(BackdropLastRideEnd)
    addiu $v0, $a2, 0x20
    sw $v0, 0x1C($sp)
    addiu $a1, $a1, %lo(BackdropLastRideEnd)
    jal ObjectSetUpdate
     sw $a2, 0x28($sp)
    lw $v0, 0x1C($sp)
    lw $a2, 0x28($sp)
    li $t4, 0x28
    li $t5, 0x10
    sh $t4, 0x18($a2)
    sh $t5, 0x2($v0)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003D580 BackdropWaitLastRide
# WHAT IT DOES: The first backdrop, standing still before its last ride.
# HOW: At step 0x33 it gets its speed, and starts from the picture's end when
#   it stood at 0.
# Entry: the backdrop. Exit: backdrop_speed is the speed, 8.
.section .text.BackdropWaitLastRide, "ax", @progbits
.globl BackdropWaitLastRide
BackdropWaitLastRide:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(back_draw_list)
    lui $a1, %hi(BackdropDraw)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(back_draw_list)
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x33
    bne $t6, $at, 1f
     lui $a1, %hi(BackdropLastRide)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BackdropLastRide)
    lw $v0, 0x18($sp)
    li $t7, 0x8
    lui $at, %hi(backdrop_speed)
    sb $t7, %lo(backdrop_speed)($at)
    lh $t8, 0x20($v0)
    li $t9, 0x140
    bne $t8, $zero, 1f
     addiu $v0, $v0, 0x20
    sh $t9, 0x0($v0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D5F8 BackdropRoundBack
# WHAT IT DOES: The first backdrop, scrolling round and round.
# HOW: 8 points a frame, from the end again when it comes to 0; at step 0x2A
#   it stops.
# Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
.section .text.BackdropRoundBack, "ax", @progbits
.globl BackdropRoundBack
BackdropRoundBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    move $a2, $a0
    blez $t6, 1f
     lui $a1, %hi(BackdropDraw)
    addiu $v0, $a0, 0x20
    lh $t7, 0x0($v0)
    lui $at, %hi(backdrop_scroll)
    addiu $t8, $t7, -0x8
    sh $t8, 0x0($v0)
    lh $t9, 0x0($v0)
    li $t1, 0x140
    sh $t9, %lo(backdrop_scroll)($at)
    lh $t0, 0x0($v0)
    nop
    bne $t0, $zero, 1f
     nop
    sh $t1, 0x0($v0)
1:
    lui $a0, %hi(back_draw_list)
    addiu $a0, $a0, %lo(back_draw_list)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lui $t2, %hi(ending_step)
    lw $a2, 0x18($sp)
    lhu $t2, %lo(ending_step)($t2)
    li $at, 0x2A
    bne $t2, $at, 2f
     move $a0, $a2
    lui $a1, %hi(BackdropWaitLastRide)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BackdropWaitLastRide)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D68C BackdropBackToStart
# WHAT IT DOES: The first backdrop, scrolling back to its start.
# HOW: 8 points a frame to 0; there it is moved left and goes round from then
#   on.
# Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
.section .text.BackdropBackToStart, "ax", @progbits
.globl BackdropBackToStart
BackdropBackToStart:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    move $a2, $a0
    blez $t6, 1f
     lui $a1, %hi(BackdropDraw)
    addiu $v0, $a0, 0x20
    lh $t7, 0x0($v0)
    lui $at, %hi(backdrop_scroll)
    addiu $t8, $t7, -0x8
    sh $t8, 0x0($v0)
    lh $t9, 0x0($v0)
    nop
    sh $t9, %lo(backdrop_scroll)($at)
1:
    lui $a0, %hi(back_draw_list)
    addiu $v0, $a2, 0x20
    sw $v0, 0x1C($sp)
    addiu $a0, $a0, %lo(back_draw_list)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     sw $a2, 0x28($sp)
    lw $v0, 0x1C($sp)
    lw $a2, 0x28($sp)
    lh $t0, 0x0($v0)
    li $t1, 0x14
    bne $t0, $zero, 2f
     li $t2, 0x140
    sh $t1, 0x18($a2)
    lui $a1, %hi(BackdropRoundBack)
    sh $t2, 0x0($v0)
    addiu $a1, $a1, %lo(BackdropRoundBack)
    jal ObjectSetUpdate
     move $a0, $a2
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003D720 BackdropRunOut
# WHAT IT DOES: The first backdrop, running out to its end at the riders' stop.
# HOW: Scrolls on by the speed until the picture's end shows, and stays there
#   until step 0x20.
# Entry: the backdrop. Exit: backdrop_scroll is where it has got to, backdrop_run_out_time how
#   many frames it has moved.
.section .text.BackdropRunOut, "ax", @progbits
.globl BackdropRunOut
BackdropRunOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    move $a2, $a0
    slti $at, $t6, 0x140
    beq $at, $zero, 1f
     lui $a1, %hi(BackdropDraw)
    addiu $v0, $a0, 0x20
    lui $t8, %hi(backdrop_speed)
    lbu $t8, %lo(backdrop_speed)($t8)
    lh $t7, 0x0($v0)
    lui $v1, %hi(backdrop_run_out_time)
    addu $t9, $t7, $t8
    sh $t9, 0x0($v0)
    lh $t0, 0x0($v0)
    lui $at, %hi(backdrop_scroll)
    addiu $v1, $v1, %lo(backdrop_run_out_time)
    sh $t0, %lo(backdrop_scroll)($at)
    lhu $t1, 0x0($v1)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x0($v1)
1:
    lui $a0, %hi(back_draw_list)
    addiu $a0, $a0, %lo(back_draw_list)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lui $t3, %hi(ending_step)
    lw $a2, 0x18($sp)
    lhu $t3, %lo(ending_step)($t3)
    li $at, 0x20
    bne $t3, $at, 2f
     move $a0, $a2
    lui $a1, %hi(BackdropBackToStart)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BackdropBackToStart)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D7C0 BackdropRoundOn
# WHAT IT DOES: The first backdrop, scrolling round and round the other way.
# HOW: By the speed, back by a width when the end is passed. At step 0x13 it is
#   moved right and starts from 0.
# Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
.section .text.BackdropRoundOn, "ax", @progbits
.globl BackdropRoundOn
BackdropRoundOn:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    lui $t7, %hi(backdrop_speed)
    lbu $t7, %lo(backdrop_speed)($t7)
    lh $t6, 0x20($a0)
    lui $a1, %hi(BackdropDraw)
    addu $t8, $t6, $t7
    sh $t8, 0x20($a0)
    lh $t9, 0x20($a0)
    move $a2, $a0
    slti $at, $t9, 0x140
    bne $at, $zero, 1f
     addiu $a1, $a1, %lo(BackdropDraw)
    addiu $v0, $a0, 0x20
    lh $t0, 0x0($v0)
    nop
    addiu $t1, $t0, -0x140
    sh $t1, 0x0($v0)
1:
    addiu $v0, $a2, 0x20
    lh $t2, 0x0($v0)
    lui $at, %hi(backdrop_scroll)
    lui $a0, %hi(back_draw_list)
    addiu $a0, $a0, %lo(back_draw_list)
    sw $a2, 0x28($sp)
    sw $v0, 0x1C($sp)
    jal DrawQueueAdd
     sh $t2, %lo(backdrop_scroll)($at)
    lui $t3, %hi(ending_step)
    lw $a2, 0x28($sp)
    lhu $t3, %lo(ending_step)($t3)
    lw $v0, 0x1C($sp)
    li $at, 0x13
    bne $t3, $at, 2f
     move $a0, $a2
    lui $a1, %hi(BackdropRunOut)
    addiu $a1, $a1, %lo(BackdropRunOut)
    sw $v0, 0x1C($sp)
    jal ObjectSetUpdate
     sw $a2, 0x28($sp)
    lw $v0, 0x1C($sp)
    lw $a2, 0x28($sp)
    li $t4, 0x28
    sh $t4, 0x18($a2)
    sh $zero, 0x0($v0)
    lh $t5, 0x0($v0)
    lui $at, %hi(backdrop_scroll)
    sh $t5, %lo(backdrop_scroll)($at)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003D88C BackdropWaitFirstRide
# WHAT IT DOES: The first backdrop, standing still before the first ride.
# HOW: At step 0x10 it is moved left, shows a lower part of the picture and
#   gets its speed.
# Entry: the backdrop. Exit: backdrop_speed is the speed, 20.
.section .text.BackdropWaitFirstRide, "ax", @progbits
.globl BackdropWaitFirstRide
BackdropWaitFirstRide:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(back_draw_list)
    lui $a1, %hi(BackdropDraw)
    addiu $a1, $a1, %lo(BackdropDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(back_draw_list)
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x10
    bne $t6, $at, 1f
     lui $a1, %hi(BackdropRoundOn)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BackdropRoundOn)
    lw $t8, 0x18($sp)
    li $t7, 0x14
    sh $t7, 0x18($t8)
    addiu $v0, $t8, 0x20
    li $t9, 0x100
    sh $zero, 0x0($v0)
    sh $t9, 0x2($v0)
    li $t0, 0x14
    lui $at, %hi(backdrop_speed)
    sb $t0, %lo(backdrop_speed)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D908 BackdropInit
# WHAT IT DOES: Starts the first backdrop.
# HOW: At the place the picture's own data gives.
# Entry: the backdrop. Exit: backdrop_run_out_time is 0.
.section .text.BackdropInit, "ax", @progbits
.globl BackdropInit
BackdropInit:
    move $a2, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(background_block)
    sw $ra, 0x14($sp)
    lh $a0, %lo(background_block)($a0)
    jal MemoryAddress
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    move $a1, $v0
    jal TileMapOpen
     addiu $a0, $a2, 0x20
    lw $a0, 0x18($sp)
    li $t6, 0x10
    lh $t7, 0x28($a0)
    lh $t8, 0x2A($a0)
    lui $at, %hi(backdrop_run_out_time)
    lui $a1, %hi(BackdropWaitFirstRide)
    sh $t6, 0x22($a0)
    sh $t7, 0x18($a0)
    sh $t8, 0x1A($a0)
    sh $zero, %lo(backdrop_run_out_time)($at)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BackdropWaitFirstRide)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D974 SlowBackdropDraw
# WHAT IT DOES: Draws the second backdrop.
# HOW: The picture at its place, in mode 1.
# Entry: the backdrop. Exit: nothing.
.section .text.SlowBackdropDraw, "ax", @progbits
.globl SlowBackdropDraw
SlowBackdropDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $t6, $a0
    lh $a2, 0x18($t6)
    lh $a3, 0x1A($t6)
    addiu $a0, $a0, 0x20
    jal TileMapDraw
     li $a1, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D9A8 SlowBackdropBack
# WHAT IT DOES: The second backdrop, scrolling slowly back.
# HOW: A point a frame, from the picture's end again below 0; at step 0x2A or
#   0x3A it stops.
# Entry: the backdrop. Exit: nothing.
.section .text.SlowBackdropBack, "ax", @progbits
.globl SlowBackdropBack
SlowBackdropBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    lui $a1, %hi(SlowBackdropDraw)
    addiu $t7, $t6, -0x1
    sh $t7, 0x20($a0)
    lh $t8, 0x20($a0)
    move $a2, $a0
    bgez $t8, 1f
     addiu $a1, $a1, %lo(SlowBackdropDraw)
    li $t9, 0x140
    sh $t9, 0x20($a0)
1:
    lui $a0, %hi(back_draw_list)
    addiu $a0, $a0, %lo(back_draw_list)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lui $v0, %hi(ending_step)
    lw $a2, 0x18($sp)
    lhu $v0, %lo(ending_step)($v0)
    li $at, 0x2A
    beq $v0, $at, 2f
     move $a0, $a2
    li $at, 0x3A
    bne $v0, $at, 3f
2:
     lui $a1, %hi(SlowBackdropWait)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SlowBackdropWait)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DA24 SlowBackdropOn
# WHAT IT DOES: The second backdrop, scrolling slowly on.
# HOW: A point a frame, from 0 again at the picture's end; at step 0x14 it
#   stops.
# Entry: the backdrop. Exit: nothing.
.section .text.SlowBackdropOn, "ax", @progbits
.globl SlowBackdropOn
SlowBackdropOn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    li $at, 0x140
    addiu $t7, $t6, 0x1
    sh $t7, 0x20($a0)
    lh $t8, 0x20($a0)
    move $a2, $a0
    bne $t8, $at, 1f
     lui $a1, %hi(SlowBackdropDraw)
    sh $zero, 0x20($a0)
1:
    lui $a0, %hi(back_draw_list)
    addiu $a0, $a0, %lo(back_draw_list)
    addiu $a1, $a1, %lo(SlowBackdropDraw)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lui $t9, %hi(ending_step)
    lw $a2, 0x18($sp)
    lhu $t9, %lo(ending_step)($t9)
    li $at, 0x14
    bne $t9, $at, 2f
     move $a0, $a2
    lui $a1, %hi(SlowBackdropWait)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SlowBackdropWait)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DA98 SlowBackdropWait
# WHAT IT DOES: The second backdrop, standing still between two rides.
# HOW: Scrolls on from step 0x10, and back from steps 0x20 and 0x33.
# Entry: the backdrop. Exit: nothing.
.section .text.SlowBackdropWait, "ax", @progbits
.globl SlowBackdropWait
SlowBackdropWait:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(back_draw_list)
    lui $a1, %hi(SlowBackdropDraw)
    addiu $a1, $a1, %lo(SlowBackdropDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(back_draw_list)
    lui $v0, %hi(ending_step)
    lhu $v0, %lo(ending_step)($v0)
    li $at, 0x10
    bne $v0, $at, 1f
     lui $a1, %hi(SlowBackdropOn)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SlowBackdropOn)
    lui $v0, %hi(ending_step)
    lhu $v0, %lo(ending_step)($v0)
    nop
1:
    li $at, 0x20
    beq $v0, $at, 2f
     lui $a1, %hi(SlowBackdropBack)
    li $at, 0x33
    bne $v0, $at, 3f
     lw $ra, 0x14($sp)
2:
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SlowBackdropBack)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DB1C SlowBackdropInit
# WHAT IT DOES: Starts the second backdrop.
# HOW: Another part of the first one's picture, further down.
# Entry: the backdrop. Exit: nothing.
.section .text.SlowBackdropInit, "ax", @progbits
.globl SlowBackdropInit
SlowBackdropInit:
    move $a2, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(background_block)
    sw $ra, 0x14($sp)
    lh $a0, %lo(background_block)($a0)
    jal MemoryAddress
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    move $a1, $v0
    jal TileMapOpen
     addiu $a0, $a2, 0x20
    lw $a0, 0x18($sp)
    li $t6, 0x1F0
    lh $t8, 0x2A($a0)
    li $t7, 0x14
    lui $a1, %hi(SlowBackdropWait)
    addiu $a1, $a1, %lo(SlowBackdropWait)
    sh $zero, 0x20($a0)
    sh $t6, 0x22($a0)
    sh $t7, 0x18($a0)
    jal ObjectSetUpdate
     sh $t8, 0x1A($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DB84 FrontPictureDraw
# WHAT IT DOES: Draws the front picture.
# HOW: The picture at its place, in mode 0.
# Entry: the backdrop. Exit: nothing.
.section .text.FrontPictureDraw, "ax", @progbits
.globl FrontPictureDraw
FrontPictureDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $t6, $a0
    lh $a2, 0x18($t6)
    lh $a3, 0x1A($t6)
    addiu $a0, $a0, 0x20
    jal TileMapDraw
     move $a1, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DBB8 FrontPictureStandLast
# WHAT IT DOES: The front picture back where it started: stands still.
# HOW: Drawn every frame; no routine follows.
# Entry: the backdrop. Exit: nothing.
.section .text.FrontPictureStandLast, "ax", @progbits
.globl FrontPictureStandLast
FrontPictureStandLast:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FrontPictureDraw)
    addiu $a1, $a1, %lo(FrontPictureDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DBE8 FrontPictureReturn
# WHAT IT DOES: The front picture, going back at the end of the scene.
# HOW: A line every other frame until the part first shown is reached, which
#   brings on the closing picture.
# Entry: the backdrop. Exit: the scene step 0x43.
.section .text.FrontPictureReturn, "ax", @progbits
.globl FrontPictureReturn
FrontPictureReturn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x1C($a0)
    move $a2, $a0
    addiu $t8, $t6, 0x1
    andi $t9, $t8, 0x1
    sh $t8, 0x1C($a0)
    andi $t0, $t9, 0xFFFF
    bne $t0, $zero, 1f
     sh $t9, 0x1C($a0)
    addiu $v0, $a0, 0x20
    lh $t1, 0x2($v0)
    li $at, 0x10
    addiu $t2, $t1, -0x1
    sh $t2, 0x2($v0)
    lh $t3, 0x2($v0)
    lui $a1, %hi(FrontPictureStandLast)
    bne $t3, $at, 1f
     addiu $a1, $a1, %lo(FrontPictureStandLast)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    li $t4, 0x43
    lui $at, %hi(ending_step)
    lw $a2, 0x18($sp)
    sh $t4, %lo(ending_step)($at)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FrontPictureDraw)
    addiu $a1, $a1, %lo(FrontPictureDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DC70 FrontPictureWait
# WHAT IT DOES: The front picture, standing still while the riders act.
# HOW: Until step 0x42 of the scene.
# Entry: the backdrop. Exit: nothing.
.section .text.FrontPictureWait, "ax", @progbits
.globl FrontPictureWait
FrontPictureWait:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FrontPictureDraw)
    addiu $a1, $a1, %lo(FrontPictureDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lui $t6, %hi(ending_step)
    lw $a2, 0x18($sp)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x42
    bne $t6, $at, 1f
     move $a0, $a2
    lui $a1, %hi(FrontPictureReturn)
    sh $zero, 0x1C($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FrontPictureReturn)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DCCC FrontPictureLeave
# WHAT IT DOES: The front picture, making way at the start of the scene.
# HOW: 120 frames after the screen has come up from black it moves a line
#   every other frame, 80 lines in all.
# Entry: the backdrop. Exit: nothing.
.section .text.FrontPictureLeave, "ax", @progbits
.globl FrontPictureLeave
FrontPictureLeave:
    lui $t6, %hi(screen_dark)
    lh $t6, %lo(screen_dark)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lhu $t7, 0x1C($a0)
    nop
    addiu $t8, $t7, 0x1
    andi $v0, $t8, 0xFFFF
    slti $at, $v0, 0x78
    bne $at, $zero, 1f
     sh $t8, 0x1C($a0)
    andi $t9, $v0, 0x1
    bne $t9, $zero, 1f
     addiu $v0, $a0, 0x20
    lh $t0, 0x2($v0)
    li $at, 0x60
    addiu $t1, $t0, 0x1
    sh $t1, 0x2($v0)
    lh $t2, 0x2($v0)
    lui $a1, %hi(FrontPictureWait)
    bne $t2, $at, 1f
     addiu $a1, $a1, %lo(FrontPictureWait)
    sh $zero, 0x1C($a0)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FrontPictureDraw)
    addiu $a1, $a1, %lo(FrontPictureDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DD64 FrontPictureInit
# WHAT IT DOES: Starts the front picture.
# HOW: At the place the picture's own data gives. The timer is not set: it
#   counts from the 0 a new object has.
# Entry: the backdrop. Exit: nothing.
.section .text.FrontPictureInit, "ax", @progbits
.globl FrontPictureInit
FrontPictureInit:
    move $a2, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(ending_front_block)
    sw $ra, 0x14($sp)
    lh $a0, %lo(ending_front_block)($a0)
    jal MemoryAddress
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    move $a1, $v0
    jal TileMapOpen
     addiu $a0, $a2, 0x20
    lw $a0, 0x18($sp)
    li $t6, 0x10
    lh $t7, 0x28($a0)
    lh $t8, 0x2A($a0)
    lui $a1, %hi(FrontPictureLeave)
    addiu $a1, $a1, %lo(FrontPictureLeave)
    sh $zero, 0x20($a0)
    sh $t6, 0x22($a0)
    sh $t7, 0x18($a0)
    jal ObjectSetUpdate
     sh $t8, 0x1A($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
