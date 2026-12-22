# Building a picture: the views' lists become one display list and one or more
# tasks for the graphics processor. Two display lists are used by turns and three
# framebuffers; after a picture comes a small task that clears the depths and the
# next framebuffer.

.set noreorder
.set noat
.set nomacro

# @routine 8006DC40 PictureInit
# WHAT IT DOES: Gets the drawing of pictures ready when the game starts.
# HOW: Takes the memory for lists, nodes and matrices and the graphics
#   processor's own, makes the first view and three tasks, one for each
#   framebuffer, that fill the depths with the farthest and the framebuffer
#   with black.
# Entry: nothing. Exit: the globals of the display lists.
.section .text.PictureInit, "ax", @progbits
.globl PictureInit
PictureInit:
    addiu $sp, $sp, -0x30
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal DrawListMemoryTake
     sw $s0, 0x18($sp)
    jal NodeMemoryTake
     lui $s3, 0xDB06                      # 0xDB060000
    jal PictureMemoryTake
     lui $s2, 0xDE00                      # 0xDE000000
    addu $a0, $zero, $zero
    li $a1, 0x400
    jal BlockGet
     addiu $a2, $sp, 0x10
    addu $a0, $zero, $zero
    lui $a1, 0x1                         # 0x00010000
    lui $at, %hi(graphics_stack)
    sw $v0, %lo(graphics_stack)($at)
    jal BlockGet
     addiu $a2, $sp, 0x10
    addu $a0, $zero, $zero
    li $a1, 0xC00
    lui $at, %hi(graphics_output)
    sw $v0, %lo(graphics_output)($at)
    jal BlockGet
     addiu $a2, $sp, 0x10
    lui $at, %hi(graphics_yield)
    sw $v0, %lo(graphics_yield)($at)
    jal ViewReset
     lui $s0, 0xED00                      # 0xED000000
    addu $a0, $zero, $zero
    li $a1, 0x3F0
    li $v0, 0x1
    lui $at, %hi(draw_list_busy)
    sw $zero, %lo(draw_list_busy)($at)
    lui $at, %hi(draw_list_busy+0x4)
    sw $zero, %lo(draw_list_busy+0x4)($at)
    lui $at, %hi(frame_made)
    sw $v0, %lo(frame_made)($at)
    lui $at, %hi(frame_drawn)
    sw $zero, %lo(frame_drawn)($at)
    lui $at, %hi(picture_wait)
    sw $zero, %lo(picture_wait)($at)
    lui $at, %hi(picture_rate)
    sw $zero, %lo(picture_rate)($at)
    lui $at, %hi(picture_waiting)
    sb $zero, %lo(picture_waiting)($at)
    jal BlockGet
     addiu $a2, $sp, 0x10
    addu $t0, $v0, $zero
    addu $t2, $zero, $zero
    lui $s1, %hi(draw_list_start)
    addiu $s1, $s1, %lo(draw_list_start)
    lui $t4, 0xFF10                      # 0xFF10013F
    ori $t4, $t4, 0x13F
    lui $t7, 0xF700                      # 0xF7000000
    lui $t3, 0xF64F                      # 0xF64FC3BC
    ori $t3, $t3, 0xC3BC
    lui $t6, 0xE700                      # 0xE7000000
    lui $t8, %hi(rspbootTextStart)
    addiu $t8, $t8, %lo(rspbootTextStart)
    lui $v0, %hi(aspMainTextStart)
    addiu $v0, $v0, %lo(aspMainTextStart)
    subu $t9, $v0, $t8
    lui $t5, %hi(view_microcodes+0x8)
    addiu $t5, $t5, %lo(view_microcodes+0x8)
    addu $t1, $zero, $zero
    addiu $a3, $t0, 0x3C
    lui $at, %hi(clear_tasks)
    sw $t0, %lo(clear_tasks)($at)
1:
    lui $v1, 0x50                        # 0x005003C0
    ori $v1, $v1, 0x3C0
    lui $v0, 0xE300                      # 0xE3000A01
    ori $v0, $v0, 0xA01
    lui $a0, 0xE200                      # 0xE200001C
    ori $a0, $a0, 0x1C
    lui $a1, 0xFFFC                      # 0xFFFCFFFC
    ori $a1, $a1, 0xFFFC
    lui $a2, 0x1                         # 0x00010001
    ori $a2, $a2, 0x1
    sw $v0, 0x2C($a3)
    lui $v0, 0x30                        # 0x00300000
    sw $v0, 0x30($a3)
    lui $v0, %hi(depth_buffer)
    addiu $v0, $v0, %lo(depth_buffer)
    sw $v1, 0x28($a3)
    lui $v1, %hi(framebuffers)
    addiu $v1, $v1, %lo(framebuffers)
    addu $v1, $t1, $v1
    sw $v0, 0x40($a3)
    lui $v0, 0xE900                      # 0xE9000000
    sw $v0, 0x7C($a3)
    lui $v0, 0xDF00                      # 0xDF000000
    sw $v0, 0x84($a3)
    li $v0, 0x2
    sh $v0, 0x12($a3)
    addiu $v0, $t0, 0x50
    sw $s3, 0x14($a3)
    sw $zero, 0x18($a3)
    sw $s2, 0x1C($a3)
    sw $s1, 0x20($a3)
    sw $s0, 0x24($a3)
    sw $a0, 0x34($a3)
    sw $zero, 0x38($a3)
    sw $t4, 0x3C($a3)
    sw $t7, 0x44($a3)
    sw $a1, 0x48($a3)
    sw $t3, 0x4C($a3)
    sw $zero, 0x50($a3)
    sw $t6, 0x54($a3)
    sw $zero, 0x58($a3)
    sw $t4, 0x5C($a3)
    sw $v1, 0x60($a3)
    sw $t7, 0x64($a3)
    sw $a2, 0x68($a3)
    sw $t3, 0x6C($a3)
    sw $zero, 0x70($a3)
    sw $t6, 0x74($a3)
    sw $zero, 0x78($a3)
    sw $zero, 0x80($a3)
    sw $zero, 0x88($a3)
    sw $v1, 0xC($a3)
    sh $zero, 0x10($a3)
    sw $v0, -0xC($a3)
    li $v0, 0x78
    sw $v0, -0x8($a3)
    li $v0, 0x1
    lui $v1, 0x2                         # 0x00025800
    sw $v0, 0x0($t0)
    sw $zero, -0x38($a3)
    sw $t8, -0x34($a3)
    sw $t9, -0x30($a3)
    lw $v0, 0x0($t5)
    ori $v1, $v1, 0x5800
    addu $t1, $t1, $v1
    lui $a0, %hi(graphics_stack)
    lw $a0, %lo(graphics_stack)($a0)
    lui $v1, %hi(graphics_output)
    lw $v1, %lo(graphics_output)($v1)
    sw $v0, -0x2C($a3)
    lw $a1, 0x4($t5)
    addiu $t0, $t0, 0x150
    sw $a0, -0x1C($a3)
    lui $a0, %hi(graphics_yield)
    lw $a0, %lo(graphics_yield)($a0)
    addiu $t2, $t2, 0x1
    li $v0, 0x800
    sw $v0, -0x20($a3)
    li $v0, 0x400
    sw $v0, -0x18($a3)
    lui $v0, 0x1                         # 0x00010000
    sw $v1, -0x14($a3)
    addu $v1, $v1, $v0
    li $v0, 0xC00
    sw $v0, 0x0($a3)
    slti $v0, $t2, 0x3
    sw $v1, -0x10($a3)
    sw $a0, -0x4($a3)
    sw $a1, -0x24($a3)
    bne $v0, $zero, 1b
     addiu $a3, $a3, 0x150
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8006DEE4 PictureSend
# WHAT IT DOES: Sends a picture that is built to the scheduler and changes
#   over to the next display list and framebuffer.
# HOW: Every view that has a task sends it. The task that clears the next
#   framebuffer goes last.
# Entry: nothing. Exit: draw_list_busy, frame_made, draw_list_now and framebuffer_now are
#   moved on.
.section .text.PictureSend, "ax", @progbits
.globl PictureSend
PictureSend:
    addiu $sp, $sp, -0x20
    lui $v1, %hi(view_screen+0x10)
    addiu $v1, $v1, %lo(view_screen+0x10)
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($v1)
    lui $at, %hi(picture_waiting)
    sb $zero, %lo(picture_waiting)($at)
    beql $v0, $zero, 1f
     addiu $v0, $v1, -0x10
1:
    addu $s0, $v0, $zero
    beq $s0, $zero, 4f
     lui $a0, 0xFFF                       # 0x0FFF0000
    lui $s2, %hi(draw_list_busy)
    addiu $s2, $s2, %lo(draw_list_busy)
    li $s1, 0x1
2:
    lw $v0, 0x9C($s0)
    beq $v0, $zero, 3f
     nop
    lui $v0, %hi(draw_list_now)
    lw $v0, %lo(draw_list_now)($v0)
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    sw $s1, 0x0($v0)
    jal SchedulerSendPicture
     lw $a0, 0x9C($s0)
3:
    lw $s0, 0x10($s0)
    bne $s0, $zero, 2b
     lui $a0, 0xFFF                       # 0x0FFFFFFF
4:
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    ori $a0, $a0, 0xFFFF
    lui $v1, %hi(draw_list_now)
    lw $v1, %lo(draw_list_now)($v1)
    addiu $v0, $v0, 0x1
    and $v0, $v0, $a0
    lui $at, %hi(frame_made)
    sw $v0, %lo(frame_made)($at)
    lui $v0, %hi(framebuffer_now)
    lw $v0, %lo(framebuffer_now)($v0)
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x1
    lui $at, %hi(draw_list_now)
    sw $v1, %lo(draw_list_now)($at)
    addiu $v0, $v0, 0x1
    lui $at, %hi(framebuffer_now)
    sw $v0, %lo(framebuffer_now)($at)
    slti $v0, $v0, 0x3
    bne $v0, $zero, 5f
     nop
    lui $at, %hi(framebuffer_now)
    sw $zero, %lo(framebuffer_now)($at)
5:
    lui $v0, %hi(framebuffer_now)
    lw $v0, %lo(framebuffer_now)($v0)
    lui $v1, %hi(clear_tasks)
    lw $v1, %lo(clear_tasks)($v1)
    sll $a0, $v0, 2
    addu $a0, $a0, $v0
    sll $a0, $a0, 2
    addu $a0, $a0, $v0
    sll $a0, $a0, 4
    jal SchedulerSendPicture
     addu $a0, $v1, $a0
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006E000 PictureDone
# WHAT IT DOES: A picture is done: its display list is free again.
# HOW: Keeps the count the picture had, by which others know which memory is
#   no longer drawn from.
# Entry: the display list, from the message. Exit: draw_list_busy, frame_drawn.
.section .text.PictureDone, "ax", @progbits
.globl PictureDone
PictureDone:
    andi $a0, $a0, 0xF
    sll $a0, $a0, 2
    lui $v0, %hi(draw_list_frame)
    addu $v0, $v0, $a0
    lw $v0, %lo(draw_list_frame)($v0)
    lui $at, %hi(draw_list_busy)
    addu $at, $at, $a0
    sw $zero, %lo(draw_list_busy)($at)
    lui $at, %hi(frame_drawn)
    jr $ra
     sw $v0, %lo(frame_drawn)($at)

# @routine 8006E02C PictureSendWaiting
# WHAT IT DOES: Sends off the picture that waits, if there is one.
# HOW: A picture waits when it was built while the other display list was
#   still being drawn.
# Entry: nothing. Exit: nothing.
.section .text.PictureSendWaiting, "ax", @progbits
.globl PictureSendWaiting
PictureSendWaiting:
    lui $v0, %hi(picture_waiting)
    lbu $v0, %lo(picture_waiting)($v0)
    addiu $sp, $sp, -0x18
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    jal PictureSend
     nop
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006E054 PictureBuild
# WHAT IT DOES: Builds the picture from the lists of all views and sends it
#   off, or keeps it until the picture before is done.
# HOW: First the fades go on by a step. When the display list is still being
#   drawn from, or rounds are to be left out, the lists are only emptied.
#   Else the views are taken by priority. Neighbours of the same kind share a
#   task, which stands in the last of them; in front of its commands lies a
#   call that is filled in when they are done, so that a task of which
#   nothing came to be drawn does nothing. Each view sets its edges, clears,
#   sets its camera, lights and fog if it has depth, has everything on its
#   list drawn and lays its fade over it. The whole screen's own list is
#   drawn only when there is no other view, but its fade is laid over the
#   last view. When there is room for only 860 more commands nothing more is
#   drawn. A slip: the last task's message has a half that is never set;
#   nobody reads it.
# Entry: the count of retraces. The picture is to be shown 3 retraces later,
#   or 2 more for each round left out. Exit: the lists are empty.
.section .text.PictureBuild, "ax", @progbits
.globl PictureBuild
PictureBuild:
    addiu $sp, $sp, -0x88
    sw $s4, 0x68($sp)
    sw $s2, 0x60($sp)
    lui $s2, %hi(view_screen)
    addiu $s2, $s2, %lo(view_screen)
    sw $ra, 0x7C($sp)
    sw $fp, 0x78($sp)
    sw $s7, 0x74($sp)
    sw $s6, 0x70($sp)
    sw $s5, 0x6C($sp)
    sw $s3, 0x64($sp)
    sw $s1, 0x5C($sp)
    sw $s0, 0x58($sp)
    sdc1 $f20, 0x80($sp)
    beq $s2, $zero, 5f
     addu $s4, $a0, $zero
1:
    lbu $a0, 0xC1($s2)
    beq $a0, $zero, 4f
     nop
    lbu $v0, 0xC0($s2)
    lbu $v1, 0xBF($s2)
    subu $s1, $v0, $v1
    div $zero, $s1, $a0
    bne $a0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $s1, $at, 3f
     nop
    break 6
3:
    mflo $s1
    lbu $v0, 0xC1($s2)
    addiu $v0, $v0, -0x1
    sb $v0, 0xC1($s2)
    addu $v1, $v1, $s1
    sb $v1, 0xBF($s2)
4:
    lw $s2, 0x10($s2)
    bne $s2, $zero, 1b
     nop
5:
    lui $a0, %hi(draw_list_now)
    lw $a0, %lo(draw_list_now)($a0)
    sll $v0, $a0, 2
    lui $at, %hi(draw_list_busy)
    addu $at, $at, $v0
    lw $v0, %lo(draw_list_busy)($at)
    bne $v0, $zero, 6f
     nop
    lui $v0, %hi(picture_wait)
    lw $v0, %lo(picture_wait)($v0)
    beq $v0, $zero, 9f
     nop
6:
    lui $v0, %hi(picture_wait)
    lw $v0, %lo(picture_wait)($v0)
    beq $v0, $zero, 7f
     addiu $v0, $v0, -0x1
    lui $at, %hi(picture_wait)
    sw $v0, %lo(picture_wait)($at)
7:
    lui $s2, %hi(view_screen)
    addiu $s2, $s2, %lo(view_screen)
    beq $s2, $zero, 43f
     nop
8:
    jal ViewEmpty
     addu $a0, $s2, $zero
    lw $s2, 0x10($s2)
    beq $s2, $zero, 43f
     nop
    j 8b
     nop
9:
    jal PictureMemoryEmpty
     nop
    lui $a0, %hi(draw_list_now)
    jal DrawListBegin
     lw $a0, %lo(draw_list_now)($a0)
    lui $v0, %hi(picture_rate)
    lw $v0, %lo(picture_rate)($v0)
    lui $v1, %hi(draw_list_now)
    lw $v1, %lo(draw_list_now)($v1)
    lui $a0, %hi(frame_made)
    lw $a0, %lo(frame_made)($a0)
    sll $v1, $v1, 2
    lui $at, %hi(picture_wait)
    sw $v0, %lo(picture_wait)($at)
    lui $at, %hi(draw_list_frame)
    addu $at, $at, $v1
    jal ViewPlaceAll
     sw $a0, %lo(draw_list_frame)($at)
    lui $v0, %hi(view_screen+0x10)
    addiu $v0, $v0, %lo(view_screen+0x10)
    lw $s3, 0x0($v0)
    beql $s3, $zero, 10f
     addiu $s3, $v0, -0x10
10:
    addu $s2, $s3, $zero
    beq $s2, $zero, 41f
     li $s7, 0x1
    lui $s6, 0xE700                      # 0xE7000000
    addiu $s4, $s4, 0x3
    sw $s4, 0x44($sp)
    li $s4, 0x1
    lui $s7, %hi(rspbootTextStart)
    addiu $s7, $s7, %lo(rspbootTextStart)
    lui $v0, %hi(aspMainTextStart)
    addiu $v0, $v0, %lo(aspMainTextStart)
    subu $fp, $v0, $s7
11:
    lw $v0, 0x10($s2)
    lbu $s1, 0x15($s2)
    beq $v0, $zero, 13f
     andi $a0, $s1, 0xFF
12:
    lw $v1, 0x10($s2)
    sw $zero, 0x9C($s2)
    lbu $v0, 0x15($v1)
    bne $v0, $a0, 13f
     nop
    lw $v0, 0x10($v1)
    bne $v0, $zero, 12b
     addu $s2, $v1, $zero
13:
    jal PictureAlloc
     li $a0, 0x50
    lui $s5, %hi(draw_list_end)
    lw $s5, %lo(draw_list_end)($s5)
    sw $v0, 0x9C($s2)
    lui $v0, 0xDB06                      # 0xDB060000
    addiu $v1, $s5, 0x8
    sw $v0, 0x0($s5)
    lui $v0, 0xE900                      # 0xE9000000
    sw $zero, 0x4($s5)
    sw $v1, 0x98($s2)
    sw $v0, 0x18($s5)
    lui $v0, 0xDF00                      # 0xDF000000
    sw $s6, 0x8($s5)
    sw $zero, 0xC($s5)
    sw $s6, 0x10($s5)
    sw $zero, 0x14($s5)
    sw $zero, 0x1C($s5)
    sw $v0, 0x20($s5)
    sw $zero, 0x24($s5)
    lw $a0, 0x10($s2)
    addiu $v0, $s5, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $s5, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $s5, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $s5, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    bne $a0, $zero, 14f
     addu $a2, $v0, $zero
    lw $v0, 0x9C($s2)
    lui $v1, %hi(draw_list_now+0x2)
    lhu $v1, %lo(draw_list_now+0x2)($v1)
    sh $s4, 0x4E($v0)
    lw $a0, 0x9C($s2)
    andi $s0, $s0, 0xFFFF
    lui $v0, %hi(main_queue)
    addiu $v0, $v0, %lo(main_queue)
    sw $v0, 0x40($a0)
    lw $v0, 0x9C($s2)
    sll $v1, $v1, 16
    or $s0, $s0, $v1
    j 15f
     sw $s0, 0x44($v0)
14:
    lw $v0, 0x9C($s2)
    sh $zero, 0x4E($v0)
15:
    lui $v0, %hi(framebuffer_now)
    lw $v0, %lo(framebuffer_now)($v0)
    lw $a1, 0x9C($s2)
    lui $a0, %hi(picture_rate)
    lw $a0, %lo(picture_rate)($a0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 11
    lui $v1, %hi(framebuffers)
    addiu $v1, $v1, %lo(framebuffers)
    addu $v0, $v0, $v1
    sw $v0, 0x48($a1)
    lw $t2, 0x44($sp)
    lw $v0, 0x9C($s2)
    sll $a0, $a0, 1
    addu $a0, $t2, $a0
    sh $a0, 0x4C($v0)
    lw $v0, 0x9C($s2)
    sw $s5, 0x30($v0)
    lw $v1, 0x9C($s2)
    subu $v0, $a2, $s5
    sw $v0, 0x34($v1)
    lw $v0, 0x9C($s2)
    sw $s4, 0x0($v0)
    lw $v0, 0x9C($s2)
    sw $zero, 0x4($v0)
    lw $v0, 0x9C($s2)
    sw $s7, 0x8($v0)
    lw $v0, 0x9C($s2)
    sll $a0, $s1, 3
    sw $fp, 0xC($v0)
    lw $v1, 0x9C($s2)
    lui $v0, %hi(view_microcodes)
    addu $v0, $v0, $a0
    lw $v0, %lo(view_microcodes)($v0)
    sw $v0, 0x10($v1)
    lw $v1, 0x9C($s2)
    lui $v0, %hi(view_microcodes+0x4)
    addu $v0, $v0, $a0
    lw $v0, %lo(view_microcodes+0x4)($v0)
    sw $v0, 0x18($v1)
    lw $v1, 0x9C($s2)
    li $v0, 0x800
    sw $v0, 0x1C($v1)
    lw $v1, 0x9C($s2)
    lui $v0, %hi(graphics_stack)
    lw $v0, %lo(graphics_stack)($v0)
    sw $v0, 0x20($v1)
    lw $v1, 0x9C($s2)
    li $v0, 0x400
    sw $v0, 0x24($v1)
    lw $v0, 0x9C($s2)
    lui $v1, %hi(graphics_output)
    lw $v1, %lo(graphics_output)($v1)
    sw $v1, 0x28($v0)
    lw $a0, 0x9C($s2)
    lui $v0, 0x1                         # 0x00010000
    addu $v1, $v1, $v0
    lui $v0, %hi(graphics_yield)
    lw $v0, %lo(graphics_yield)($v0)
    sw $v1, 0x2C($a0)
    lw $v1, 0x9C($s2)
    sw $v0, 0x38($v1)
    lw $v1, 0x9C($s2)
    li $v0, 0xC00
    sw $v0, 0x3C($v1)
    lw $s2, 0x10($s2)
    bne $s2, $zero, 11b
     nop
    addu $s2, $s3, $zero
    beq $s2, $zero, 41f
     li $s7, 0x1
    lui $at, 0x4080                      # 4f
    mtc1 $at, $f20
    lui $t2, 0xDC08                      # 0xDC08000A
    ori $t2, $t2, 0xA
    lui $s6, 0xFFFF                      # 0xFFFF0000
    lui $fp, %hi(view_screen+0xBF)
    addiu $fp, $fp, %lo(view_screen+0xBF)
    sw $t2, 0x4C($sp)
16:
    lui $at, %hi(view_now)
    jal DrawListFull
     sw $s2, %lo(view_now)($at)
    bne $v0, $zero, 38f
     nop
    lh $v0, 0xB0($s2)
    lh $v1, 0xB4($s2)
    slt $v0, $v0, $v1
    beq $v0, $zero, 38f
     nop
    lh $v0, 0xB2($s2)
    lh $v1, 0xB6($s2)
    slt $v0, $v0, $v1
    beq $v0, $zero, 38f
     nop
    beq $s7, $zero, 18f
     lui $t2, 0xE700                      # 0xE7000000
    lui $v0, %hi(draw_first_time)
    lbu $v0, %lo(draw_first_time)($v0)
    lui $s5, %hi(draw_list_end)
    lw $s5, %lo(draw_list_end)($s5)
    beq $v0, $zero, 17f
     addiu $v0, $s5, 0x8
    lui $t2, 0xDE00                      # 0xDE000000
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, %hi(draw_list_first)
    addiu $v0, $v0, %lo(draw_list_first)
    lui $at, %hi(draw_first_time)
    sb $zero, %lo(draw_first_time)($at)
    sw $t2, 0x0($s5)
    sw $v0, 0x4($s5)
17:
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $t2, 0xDE00                      # 0xDE000000
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, %hi(draw_list_start)
    addiu $v1, $v1, %lo(draw_list_start)
    sw $t2, 0x0($v0)
    j 19f
     sw $v1, 0x4($v0)
18:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t2, 0x0($v1)
    sw $zero, 0x4($v1)
19:
    lh $v0, 0xB0($s2)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f20
    lh $v0, 0xB2($s2)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f2, $f2, $f20
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    trunc.w.s $f4, $f0
    mfc1 $v1, $f4
    nop
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    nop
    andi $v0, $v0, 0xFFF
    lui $a0, 0xED00                      # 0xED000000
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    sw $v1, 0x0($a2)
    lh $v0, 0xB4($s2)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f20
    lh $v0, 0xB6($s2)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f2, $f2, $f20
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    trunc.w.s $f4, $f0
    mfc1 $v1, $f4
    nop
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    nop
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x4($a2)
    lbu $v0, 0xB8($s2)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 20f
     lui $v0, 0xE300                      # 0xE3000A01
    ori $v0, $v0, 0xA01
    lui $v1, 0xE200                      # 0xE200001C
    ori $v1, $v1, 0x1C
    lui $a0, 0xFF10                      # 0xFF10013F
    ori $a0, $a0, 0x13F
    lui $a1, 0xFFFC                      # 0xFFFCFFFC
    ori $a1, $a1, 0xFFFC
    sw $v0, 0x8($a2)
    lui $v0, 0x30                        # 0x00300000
    sw $v0, 0xC($a2)
    lui $v0, %hi(depth_buffer)
    addiu $v0, $v0, %lo(depth_buffer)
    sw $v0, 0x1C($a2)
    lui $v0, 0xF700                      # 0xF7000000
    sw $v1, 0x10($a2)
    sw $zero, 0x14($a2)
    sw $a0, 0x18($a2)
    sw $v0, 0x20($a2)
    sw $a1, 0x24($a2)
    lhu $a0, 0xB4($s2)
    lhu $v0, 0xB6($s2)
    lui $v1, 0xF600                      # 0xF6000000
    andi $a0, $a0, 0x3FF
    sll $a0, $a0, 14
    andi $v0, $v0, 0x3FF
    sll $v0, $v0, 2
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    sw $a0, 0x28($a2)
    lhu $v1, 0xB0($s2)
    li $s7, 0x1
    addiu $v0, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a2, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a2, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a2, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lhu $v0, 0xB2($s2)
    andi $v1, $v1, 0x3FF
    sll $v1, $v1, 14
    andi $v0, $v0, 0x3FF
    sll $v0, $v0, 2
    or $v1, $v1, $v0
    sw $v1, 0x2C($a2)
20:
    lbu $v0, 0xB8($s2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 21f
     lui $v1, 0xFF10                      # 0xFF10013F
    ori $v1, $v1, 0x13F
    lui $a2, 0xE300                      # 0xE3000A01
    ori $a2, $a2, 0xA01
    lui $t1, 0xFC62                      # 0xFC62EAC5
    ori $t1, $t1, 0xEAC5
    lui $t0, 0xFFD7                      # 0xFFD7FFFF
    ori $t0, $t0, 0xFFFF
    lui $a3, 0xE200                      # 0xE200001C
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a0, %hi(framebuffer_now)
    lw $a0, %lo(framebuffer_now)($a0)
    ori $a3, $a3, 0x1C
    addiu $v0, $a1, 0x8
    lui $t2, 0xE700                      # 0xE7000000
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    sw $v1, 0x8($a1)
    sll $v1, $a0, 2
    addu $v1, $v1, $a0
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 11
    lui $v1, %hi(framebuffers)
    addiu $v1, $v1, %lo(framebuffers)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a1)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $t2, 0x0($a1)
    sw $zero, 0x4($a1)
    sw $a2, 0x10($a1)
    sw $zero, 0x14($a1)
    sw $v0, 0x18($a1)
    lbu $v0, 0xB9($s2)
    lbu $v1, 0xBA($s2)
    lbu $a0, 0xBB($s2)
    lui $a2, 0xF0A                       # 0x0F0A4000
    ori $a2, $a2, 0x4000
    sw $t1, 0x20($a1)
    sw $t0, 0x24($a1)
    sw $a3, 0x28($a1)
    sw $a2, 0x2C($a1)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    ori $v0, $v0, 0xFF
    sw $v0, 0x1C($a1)
    lh $a0, 0xB4($s2)
    lh $v0, 0xB6($s2)
    lui $v1, 0xF600                      # 0xF6000000
    addiu $a0, $a0, 0x1
    andi $a0, $a0, 0x3FF
    sll $a0, $a0, 14
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x3FF
    sll $v0, $v0, 2
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    sw $a0, 0x30($a1)
    lhu $v1, 0xB0($s2)
    lhu $a0, 0xB2($s2)
    addu $s7, $zero, $zero
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x48
    sw $t2, 0x38($a1)
    sw $zero, 0x3C($a1)
    andi $v1, $v1, 0x3FF
    sll $v1, $v1, 14
    andi $a0, $a0, 0x3FF
    sll $a0, $a0, 2
    or $v1, $v1, $a0
    sw $v1, 0x34($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFE00                      # 0xFE000000
    sw $v0, 0x40($a1)
    lui $v0, %hi(depth_buffer)
    addiu $v0, $v0, %lo(depth_buffer)
    sw $v0, 0x44($a1)
21:
    beq $s7, $zero, 22f
     lui $v1, 0xFF10                      # 0xFF10013F
    addu $s7, $zero, $zero
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $a1, %hi(framebuffer_now)
    lw $a1, %lo(framebuffer_now)($a1)
    ori $v1, $v1, 0x13F
    addiu $v0, $a0, 0x8
    lui $t2, 0xE700                      # 0xE7000000
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    sw $v1, 0x8($a0)
    sll $v1, $a1, 2
    addu $v1, $v1, $a1
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 11
    lui $v1, %hi(framebuffers)
    addiu $v1, $v1, %lo(framebuffers)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFE00                      # 0xFE000000
    sw $v0, 0x10($a0)
    lui $v0, %hi(depth_buffer)
    addiu $v0, $v0, %lo(depth_buffer)
    sw $t2, 0x0($a0)
    sw $zero, 0x4($a0)
    sw $v0, 0x14($a0)
22:
    lhu $v0, 0xB0($s2)
    lui $at, %hi(clip_edges)
    sh $v0, %lo(clip_edges)($at)
    lhu $v0, 0xB2($s2)
    lui $at, %hi(clip_top)
    sh $v0, %lo(clip_top)($at)
    lhu $v0, 0xB4($s2)
    lui $at, %hi(clip_right)
    sh $v0, %lo(clip_right)($at)
    lhu $v0, 0xB6($s2)
    lui $at, %hi(clip_bottom)
    sh $v0, %lo(clip_bottom)($at)
    lhu $v0, 0xAC($s2)
    lui $at, %hi(clip_middle_x)
    sh $v0, %lo(clip_middle_x)($at)
    lhu $v0, 0xAE($s2)
    lui $at, %hi(clip_middle_y)
    sh $v0, %lo(clip_middle_y)($at)
    lbu $v1, 0x15($s2)
    li $v0, -0x1
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(view_now_kind)
    sh $v1, %lo(view_now_kind)($at)
    lbu $v0, 0x15($s2)
    bne $v0, $zero, 26f
     lui $a0, 0xE300                      # 0xE3001801
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a0, $a0, 0x1801
    addiu $s0, $s2, 0x18
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, 0xC0
    sw $a0, 0x0($v1)
    beq $s0, $zero, 25f
     sw $v0, 0x4($v1)
23:
    lw $v0, 0x4($s0)
    beq $v0, $zero, 24f
     nop
    jal DrawListFull
     nop
    bne $v0, $zero, 25f
     nop
    lbu $v0, 0xF($s0)
    lw $a0, 0x8($s0)
    lw $v1, 0x4($s0)
    lui $at, %hi(draw_layer)
    jalr $v1
     sh $v0, %lo(draw_layer)($at)
    lui $v0, %hi(draw_count)
    lw $v0, %lo(draw_count)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(draw_count)
    sw $v0, %lo(draw_count)($at)
24:
    lw $s0, 0x0($s0)
    bne $s0, $zero, 23b
     nop
25:
    lbu $v0, 0xBF($s2)
    beq $v0, $zero, 38f
     lui $a2, 0x400                       # 0x04000000
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    addiu $v0, $a1, 0x8
    lui $t2, 0xDE00                      # 0xDE000000
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, %hi(draw_list_fade)
    addiu $v0, $v0, %lo(draw_list_fade)
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $t2, 0x0($a1)
    sw $v0, 0x8($a1)
    lbu $v0, 0xBC($s2)
    lbu $v1, 0xBD($s2)
    lbu $a0, 0xBE($s2)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    lbu $v1, 0xBF($s2)
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    or $v0, $v0, $v1
    sw $v0, 0xC($a1)
    lh $a0, 0xB4($s2)
    lh $v0, 0xB6($s2)
    lui $v1, 0xE400                      # 0xE4000000
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    sll $a0, $a0, 12
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    sw $a0, 0x10($a1)
    lh $v1, 0xB0($s2)
    lh $a0, 0xB2($s2)
    ori $a2, $a2, 0x400
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x18($a1)
    lui $v0, 0xF100                      # 0xF1000000
    lui $t2, 0xE700                      # 0xE7000000
    sw $zero, 0x1C($a1)
    sw $v0, 0x20($a1)
    sw $a2, 0x24($a1)
    sw $t2, 0x28($a1)
    j 37f
     sw $zero, 0x2C($a1)
26:
    jal PictureAlloc
     li $a0, 0x10
    li $a0, 0x40
    jal PictureAlloc
     sw $v0, 0x34($sp)
    li $a0, 0xC0
    jal PictureAlloc
     sw $v0, 0x3C($sp)
    lhu $a0, 0x140($s2)
    beq $a0, $zero, 29f
     addu $s3, $v0, $zero
    addiu $a0, $a0, 0x1
    jal PictureAlloc
     sll $a0, $a0, 4
    addu $s4, $v0, $zero
    beq $s4, $zero, 36f
     nop
    lhu $v0, 0x140($s2)
    blez $v0, 28f
     addu $s1, $zero, $zero
    sll $a1, $s1, 4
27:
    addu $s0, $a1, $s4
    addu $a0, $s0, $zero
    addu $a1, $a1, $s2
    addiu $a1, $a1, 0x148
    jal memcpy
     li $a2, 0x10
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    addiu $a0, $s1, 0x1
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    addiu $v0, $v0, 0x3
    lw $t2, 0x4C($sp)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 8
    or $v0, $v0, $t2
    sw $v0, 0x0($v1)
    sw $s0, 0x4($v1)
    lhu $v0, 0x140($s2)
    addu $s1, $a0, $zero
    addiu $v1, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    slt $v0, $s1, $v0
    bne $v0, $zero, 27b
     sll $a1, $s1, 4
28:
    sll $a1, $s1, 4
    addu $s0, $a1, $s4
    addu $a0, $s0, $zero
    addu $a1, $a1, $s2
    addiu $a1, $a1, 0x148
    jal memcpy
     li $a2, 0x10
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v1, $s1, 0x1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addiu $v0, $v0, 0x3
    lw $t2, 0x4C($sp)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 8
    or $v0, $v0, $t2
    sw $v0, 0x0($a0)
    lui $v0, 0xDB02                      # 0xDB020000
    sw $s0, 0x4($a0)
    sw $v0, 0x8($a0)
    lhu $v1, 0x140($s2)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    sw $v0, 0xC($a0)
29:
    beq $s3, $zero, 36f
     addiu $a1, $s2, 0xC8
    lw $a0, 0x34($sp)
    jal memcpy
     li $a2, 0x10
    lw $a0, 0x3C($sp)
    addiu $a1, $s2, 0xE0
    jal memcpy
     li $a2, 0x40
    lh $v1, 0x120($s2)
    lhu $v0, 0x126($s2)
    sll $v1, $v1, 3
    and $v1, $v1, $s6
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x0($s3)
    lh $v0, 0x12C($s2)
    sll $v0, $v0, 3
    and $v0, $v0, $s6
    sw $v0, 0x4($s3)
    lh $v1, 0x122($s2)
    lhu $v0, 0x128($s2)
    sll $v1, $v1, 3
    and $v1, $v1, $s6
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x8($s3)
    lh $v0, 0x12E($s2)
    sll $v0, $v0, 3
    and $v0, $v0, $s6
    sw $v0, 0xC($s3)
    lh $v1, 0x124($s2)
    lhu $v0, 0x12A($s2)
    sll $v1, $v1, 3
    and $v1, $v1, $s6
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x10($s3)
    lh $v0, 0x130($s2)
    li $t2, 0x1
    sw $zero, 0x18($s3)
    sw $t2, 0x1C($s3)
    sll $v0, $v0, 3
    and $v0, $v0, $s6
    sw $v0, 0x14($s3)
    lh $v0, 0x120($s2)
    lh $v1, 0x126($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x20($s3)
    lh $v0, 0x12C($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sw $v0, 0x24($s3)
    lh $v0, 0x122($s2)
    lh $v1, 0x128($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x28($s3)
    lh $v0, 0x12E($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sw $v0, 0x2C($s3)
    lh $v0, 0x124($s2)
    lh $v1, 0x12A($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x30($s3)
    lh $v0, 0x130($s2)
    sw $zero, 0x38($s3)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sw $v0, 0x34($s3)
    lui $v0, 0x1                         # 0x00010000
    sw $zero, 0x3C($s3)
    sw $v0, 0x40($s3)
    sw $zero, 0x44($s3)
    sw $t2, 0x48($s3)
    sw $zero, 0x4C($s3)
    sw $zero, 0x50($s3)
    sw $v0, 0x54($s3)
    lw $v0, 0x134($s2)
    lw $v1, 0x138($s2)
    subu $v0, $zero, $v0
    and $v0, $v0, $s6
    subu $v1, $zero, $v1
    srl $v1, $v1, 16
    addu $v0, $v0, $v1
    sw $v0, 0x58($s3)
    lw $v0, 0x13C($s2)
    sw $zero, 0x60($s3)
    sw $zero, 0x64($s3)
    sw $zero, 0x68($s3)
    sw $zero, 0x6C($s3)
    sw $zero, 0x70($s3)
    sw $zero, 0x74($s3)
    subu $v0, $zero, $v0
    and $v0, $v0, $s6
    addiu $v0, $v0, 0x1
    sw $v0, 0x5C($s3)
    lw $v1, 0x134($s2)
    lw $v0, 0x138($s2)
    sll $v1, $v1, 16
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFFFF
    subu $v0, $v0, $v1
    sw $v0, 0x78($s3)
    lw $v0, 0x13C($s2)
    subu $v0, $zero, $v0
    sll $v0, $v0, 16
    sw $v0, 0x7C($s3)
    lh $v1, 0x120($s2)
    lhu $v0, 0x122($s2)
    sll $v1, $v1, 3
    and $v1, $v1, $s6
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x80($s3)
    lh $v0, 0x124($s2)
    sll $v0, $v0, 3
    and $v0, $v0, $s6
    sw $v0, 0x84($s3)
    lh $v1, 0x126($s2)
    lhu $v0, 0x128($s2)
    sll $v1, $v1, 3
    and $v1, $v1, $s6
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x88($s3)
    lh $v0, 0x12A($s2)
    sll $v0, $v0, 3
    and $v0, $v0, $s6
    sw $v0, 0x8C($s3)
    lh $v1, 0x12C($s2)
    lhu $v0, 0x12E($s2)
    sll $v1, $v1, 3
    and $v1, $v1, $s6
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x90($s3)
    lh $v0, 0x130($s2)
    sw $zero, 0x98($s3)
    sw $t2, 0x9C($s3)
    sll $v0, $v0, 3
    and $v0, $v0, $s6
    sw $v0, 0x94($s3)
    lh $v0, 0x120($s2)
    lh $v1, 0x122($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0xA0($s3)
    lh $v0, 0x124($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sw $v0, 0xA4($s3)
    lh $v0, 0x126($s2)
    lh $v1, 0x128($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0xA8($s3)
    lh $v0, 0x12A($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sw $v0, 0xAC($s3)
    lh $v0, 0x12C($s2)
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lh $v1, 0x12E($s2)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0xB0($s3)
    lh $v0, 0x130($s2)
    lui $a2, 0xDC08                      # 0xDC080008
    ori $a2, $a2, 0x8
    sw $zero, 0xB8($s3)
    sw $zero, 0xBC($s3)
    sll $v0, $v0, 19
    and $v0, $v0, $s6
    sw $v0, 0xB4($s3)
    sw $a2, 0x0($a1)
    lw $t2, 0x34($sp)
    lui $a3, 0xDA38                      # 0xDA380007
    lui $v0, 0xDB0E                      # 0xDB0E0000
    sw $t2, 0x4($a1)
    sw $v0, 0x8($a1)
    lhu $v1, 0xD8($s2)
    ori $a3, $a3, 0x7
    lui $a0, 0xDA38                      # 0xDA380005
    sw $a3, 0x10($a1)
    lw $t2, 0x3C($sp)
    ori $a0, $a0, 0x5
    addiu $v0, $s3, 0x80
    lui $at, %hi(view_turn_matrix)
    sw $v0, %lo(view_turn_matrix)($at)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    sw $t2, 0x14($a1)
    sw $v1, 0xC($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $s3, 0x40
    sw $v0, 0x24($a1)
    lui $v0, 0xDB08                      # 0xDB080000
    sw $a0, 0x18($a1)
    sw $s3, 0x1C($a1)
    sw $a0, 0x20($a1)
    sw $v0, 0x28($a1)
    lh $v0, 0x1CA($s2)
    lh $a2, 0x1C8($s2)
    lui $a0, 0x1                         # 0x0001F400
    ori $a0, $a0, 0xF400
    subu $v0, $v0, $a2
    div $zero, $a0, $v0
    bne $v0, $zero, 30f
     nop
    break 7
30:
    li $at, -0x1
    bne $v0, $at, 31f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 31f
     nop
    break 6
31:
    mflo $a0
    li $v1, 0x1F4
    subu $v1, $v1, $a2
    sll $v1, $v1, 8
    div $zero, $v1, $v0
    bne $v0, $zero, 32f
     nop
    break 7
32:
    li $at, -0x1
    bne $v0, $at, 33f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 33f
     nop
    break 6
33:
    mflo $v1
    addiu $s0, $s2, 0x18
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF800                      # 0xF8000000
    sw $v0, 0x30($a1)
    sll $a0, $a0, 16
    andi $v1, $v1, 0xFFFF
    or $a0, $a0, $v1
    sw $a0, 0x2C($a1)
    lbu $v0, 0x1CC($s2)
    lbu $a0, 0x1CD($s2)
    lbu $v1, 0x1CE($s2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    lbu $a0, 0x1CF($s2)
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    or $v0, $v0, $a0
    beq $s0, $zero, 36f
     sw $v0, 0x34($a1)
34:
    lw $v0, 0x4($s0)
    beq $v0, $zero, 35f
     nop
    jal DrawListFull
     nop
    bne $v0, $zero, 36f
     nop
    lbu $v0, 0xF($s0)
    lw $a0, 0x8($s0)
    lw $v1, 0x4($s0)
    lui $at, %hi(draw_layer)
    jalr $v1
     sh $v0, %lo(draw_layer)($at)
    lui $v0, %hi(draw_count)
    lw $v0, %lo(draw_count)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(draw_count)
    sw $v0, %lo(draw_count)($at)
35:
    lw $s0, 0x0($s0)
    bne $s0, $zero, 34b
     nop
36:
    lbu $v0, 0xBF($s2)
    beq $v0, $zero, 38f
     lui $a3, 0x400                       # 0x04000400
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    ori $a3, $a3, 0x400
    lui $a2, 0xE300                      # 0xE3000000
    addiu $v0, $a1, 0x8
    lui $t2, 0xDE00                      # 0xDE000000
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, %hi(draw_list_fade)
    addiu $v0, $v0, %lo(draw_list_fade)
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $t2, 0x0($a1)
    sw $v0, 0x8($a1)
    lbu $v0, 0xBC($s2)
    lbu $a0, 0xBD($s2)
    lbu $v1, 0xBE($s2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    lbu $a0, 0xBF($s2)
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    or $v0, $v0, $a0
    sw $v0, 0xC($a1)
    lh $a0, 0xB4($s2)
    lui $v1, 0xE400                      # 0xE4000000
    lh $v0, 0xB6($s2)
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    sll $a0, $a0, 12
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    sw $a0, 0x10($a1)
    lh $v1, 0xB0($s2)
    lh $a0, 0xB2($s2)
    ori $a2, $a2, 0x1801
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x18($a1)
    lui $v0, 0xF100                      # 0xF1000000
    lui $t2, 0xE700                      # 0xE7000000
    sw $zero, 0x1C($a1)
    sw $v0, 0x20($a1)
    sw $a3, 0x24($a1)
    sw $t2, 0x28($a1)
    sw $zero, 0x2C($a1)
    sw $a2, 0x30($a1)
    sw $zero, 0x34($a1)
37:
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x14($a1)
38:
    lw $v0, 0x9C($s2)
    beq $v0, $zero, 40f
     nop
    bnel $s7, $zero, 40f
     li $s7, 0x1
    lbu $v0, 0x0($fp)
    beq $v0, $zero, 39f
     nop
    lw $v0, 0x10($s2)
    bne $v0, $zero, 39f
     lui $t2, 0xDE00                      # 0xDE000000
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v0, %hi(draw_list_fade)
    addiu $v0, $v0, %lo(draw_list_fade)
    sw $t2, 0x0($a1)
    sw $v0, 0x4($a1)
    lh $v0, -0xF($fp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f20
    lh $v0, -0xD($fp)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f2, $f2, $f20
    trunc.w.s $f4, $f0
    mfc1 $v1, $f4
    nop
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    nop
    andi $v0, $v0, 0xFFF
    lui $a0, 0xED00                      # 0xED000000
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lh $v0, -0xB($fp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f20
    lh $v0, -0x9($fp)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f2, $f2, $f20
    lui $a2, 0x400                       # 0x04000000
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x10($a1)
    trunc.w.s $f4, $f0
    mfc1 $v1, $f4
    nop
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    nop
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0xC($a1)
    lbu $v0, -0x3($fp)
    lbu $v1, -0x2($fp)
    lbu $a0, -0x1($fp)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    lbu $v1, 0x0($fp)
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lh $a0, -0xB($fp)
    lh $v0, -0x9($fp)
    lui $v1, 0xE400                      # 0xE4000000
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    sll $a0, $a0, 12
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    sw $a0, 0x18($a1)
    lh $v1, -0xF($fp)
    lh $a0, -0xD($fp)
    ori $a2, $a2, 0x400
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x20($a1)
    lui $v0, 0xF100                      # 0xF1000000
    sw $zero, 0x24($a1)
    sw $v0, 0x28($a1)
    sw $a2, 0x2C($a1)
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x1C($a1)
39:
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $v1, 0xDF00                      # 0xDF000000
    sw $v1, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v1, 0x98($s2)
    addiu $v0, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $t2, 0xDE00                      # 0xDE000000
    sw $t2, 0x0($v1)
    sw $s5, 0x4($v1)
    li $s7, 0x1
40:
    jal ViewEmpty
     addu $a0, $s2, $zero
    lw $s2, 0x10($s2)
    bne $s2, $zero, 16b
     nop
41:
    lui $v0, %hi(draw_list_now)
    lw $v0, %lo(draw_list_now)($v0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    sll $v0, $v0, 2
    lui $at, %hi(draw_list_busy)
    addu $at, $at, $v0
    lw $v0, %lo(draw_list_busy)($at)
    beq $v0, $zero, 42f
     li $v0, 0x1
    lui $at, %hi(picture_waiting)
    j 43f
     sb $v0, %lo(picture_waiting)($at)
42:
    jal PictureSend
     nop
43:
    jal NodeMemoryEmpty
     nop
    lw $ra, 0x7C($sp)
    lw $fp, 0x78($sp)
    lw $s7, 0x74($sp)
    lw $s6, 0x70($sp)
    lw $s5, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    ldc1 $f20, 0x80($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8006F4F8 PictureRateSet
# WHAT IT DOES: Sets how many rounds are left out after each picture.
# HOW: 0 for a picture in every round.
# Entry: the number of rounds. Exit: picture_rate.
.section .text.PictureRateSet, "ax", @progbits
.globl PictureRateSet
PictureRateSet:
    lui $at, %hi(picture_rate)
    jr $ra
     sw $a0, %lo(picture_rate)($at)
