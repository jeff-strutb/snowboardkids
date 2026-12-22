# The screen that asks "CONTINUE?" with its two answers.

.set noreorder
.set noat
.set nomacro

# @routine 8000C280 ContinueScreenOpen
# WHAT IT DOES: Opens the screen that asks whether to continue.
# HOW: Sets the view, loads the letters and the window's pieces and starts the
#   window, which stays still until the screen has faded in.
# Entry: nothing. Exit: the screen runs from the next frame on.
.section .text.ContinueScreenOpen, "ax", @progbits
.globl ContinueScreenOpen
ContinueScreenOpen:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal SongPlay
     li $a0, 0x3
    jal ViewsReset
     nop
    lui $at, %hi(D_800E0A40)
    lwc1 $f4, %lo(D_800E0A40)($at)       # 1.33333337f
    li $t6, 0xD0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $v1, %hi(current_task)
    lui $at, %hi(draw_wait_length)
    addiu $v1, $v1, %lo(current_task)
    sb $zero, %lo(draw_wait_length)($at)
    lw $t0, 0x0($v1)
    li $t9, 0xFF
    sw $t9, 0x18($t0)
    lw $t1, 0x0($v1)
    lui $v0, %hi(continue_order)
    lui $at, %hi(scene_signal)
    sw $zero, 0x1C($t1)
    addiu $v0, $v0, %lo(continue_order)
    sw $zero, %lo(scene_signal)($at)
    li $t2, 0x100
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    sb $zero, 0x2($v0)
    sh $t2, 0x0($v0)
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x22
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x5560
    addiu $a0, $a0, -0x7590
    jal FileLoadPacked
     li $a2, 0x23
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    jal FileLoadPacked
     li $a2, 0x24
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x29
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(ContinueWindowInit)
    addiu $a0, $a0, %lo(ContinueWindowInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $t3, %hi(current_task)
    lw $t3, %lo(current_task)($t3)
    lui $at, %hi(screen_dark)
    lw $t4, 0x18($t3)
    lui $a0, %hi(ContinueScreenRun)
    addiu $a0, $a0, %lo(ContinueScreenRun)
    move $a1, $zero
    jal TaskSetStep
     sh $t4, %lo(screen_dark)($at)
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8000C3C8 ContinueScreenRun
# WHAT IT DOES: The question's frame: fades in, moves between the two answers,
#   and takes one.
# HOW: Up and down move, A or start answers. B does nothing here.
# Entry: nothing. Exit: scene_signal is the answer, 0 or 1.
.section .text.ContinueScreenRun, "ax", @progbits
.globl ContinueScreenRun
ContinueScreenRun:
    lui $a0, %hi(current_task)
    lw $a0, %lo(current_task)($a0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($a0)
    lui $v1, %hi(buttons_pressed)
    beq $v0, $zero, 1f
     lui $at, 0x1                         # 0x00010000
    sll $a0, $v0, 16
    sra $t6, $a0, 16
    move $a0, $t6
    li $a1, 0x24
    jal ScreenDarkStep
     move $a2, $zero
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    lui $t8, %hi(current_task)
    sw $v0, 0x18($t7)
    lw $t8, %lo(current_task)($t8)
    lui $v1, %hi(continue_order)
    lw $t9, 0x18($t8)
    addiu $v1, $v1, %lo(continue_order)
    bne $t9, $zero, 6f
     li $t0, 0x1
    b 6f
     sb $t0, 0x2($v1)
1:
    lw $v1, %lo(buttons_pressed)($v1)
    lw $v0, 0x1C($a0)
    ori $at, $at, 0x800
    and $t1, $v1, $at
    beq $t1, $zero, 2f
     move $a1, $v0
    beq $v0, $zero, 2f
     addiu $t2, $v0, -0x1
    sw $t2, 0x1C($a0)
    lui $t3, %hi(current_task)
    lw $t3, %lo(current_task)($t3)
    nop
    lw $v0, 0x1C($t3)
    b 3f
     nop
2:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t4, $v1, $at
    beq $t4, $zero, 3f
     li $at, 0x1
    beq $v0, $at, 3f
     addiu $t5, $v0, 0x1
    sw $t5, 0x1C($a0)
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    nop
    lw $v0, 0x1C($t6)
    nop
3:
    beq $a1, $v0, 4f
     li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
4:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    li $a0, 0x18
    andi $t7, $v1, 0x8000
    bne $t7, $zero, 5f
     andi $t8, $v1, 0x1000
    beq $t8, $zero, 6f
     nop
5:
    jal SoundPlay
     li $a1, 0x32
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    lui $v1, %hi(continue_order)
    lw $t0, 0x1C($t9)
    lui $at, %hi(scene_signal)
    addiu $v1, $v1, %lo(continue_order)
    li $t1, 0x2
    li $t2, 0x100
    lui $a0, %hi(ContinueScreenFadeOut)
    sw $t0, %lo(scene_signal)($at)
    sb $t1, 0x2($v1)
    sh $t2, 0x0($v1)
    addiu $a0, $a0, %lo(ContinueScreenFadeOut)
    jal TaskSetStep
     move $a1, $zero
6:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000C52C ContinueScreenFadeOut
# WHAT IT DOES: Fades the question out and ends the screen.
# HOW: When the screen is black it closes the window and asks for the drawing
#   to stop, waits until it has and frees what was loaded.
# Entry: nothing. Exit: nothing.
.section .text.ContinueScreenFadeOut, "ax", @progbits
.globl ContinueScreenFadeOut
ContinueScreenFadeOut:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    li $at, 0xFF
    beq $v0, $at, 2f
     lui $t3, %hi(frames_free)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    li $t1, 0x1
    lw $t0, 0x18($t9)
    li $t2, 0x3
    bne $t0, $at, 1f
     lui $at, %hi(drawing_off)
    sb $t1, %lo(drawing_off)($at)
    lui $at, %hi(continue_order+0x2)
    b 3f
     sb $t2, %lo(continue_order+0x2)($at)
1:
    jal ObjectsRun
     nop
    b 4f
     lw $ra, 0x14($sp)
2:
    lbu $t3, %lo(frames_free)($t3)
    li $at, 0x2
    bne $t3, $at, 4f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
