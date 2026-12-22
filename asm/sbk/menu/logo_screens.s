# The two logos shown one after the other when the game starts.

.set noreorder
.set noat
.set nomacro

# @routine 8000CF70 LogoOpen
# WHAT IT DOES: Opens the first logo.
# HOW: Sets the view, loads the logo's sheet and starts the picture, from black.
# Entry: nothing. Exit: the logo runs from the next frame on.
.section .text.LogoOpen, "ax", @progbits
.globl LogoOpen
LogoOpen:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal ViewsReset
     nop
    lui $at, %hi(D_800E0A60)
    lwc1 $f4, %lo(D_800E0A60)($at)       # 1.33333337f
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
    lui $v0, %hi(current_task)
    lui $at, %hi(draw_wait_length)
    addiu $v0, $v0, %lo(current_task)
    sb $zero, %lo(draw_wait_length)($at)
    lw $t0, 0x0($v0)
    li $t9, 0xFF
    sw $t9, 0x18($t0)
    lw $t1, 0x0($v0)
    lui $at, %hi(screen_dark)
    sw $zero, 0x1C($t1)
    lw $t2, 0x0($v0)
    lui $a0, 0x5E                        # 0x005E0000
    lw $t3, 0x18($t2)
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, 0x34A0
    addiu $a0, $a0, 0x26E0
    li $a2, 0x26
    jal FileLoadPacked
     sh $t3, %lo(screen_dark)($at)
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(LonePictureInit)
    addiu $a0, $a0, %lo(LonePictureInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5E
    lui $a0, %hi(LogoFirstShow)
    addiu $a0, $a0, %lo(LogoFirstShow)
    jal TaskSetStep
     move $a1, $zero
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8000D048 LogoFirstShow
# WHAT IT DOES: Fades the first logo in and shows it for 80 frames.
# HOW: The count starts when the fade is through.
# Entry: nothing. Exit: nothing.
.section .text.LogoFirstShow, "ax", @progbits
.globl LogoFirstShow
LogoFirstShow:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $a0, 0x18($v0)
    li $a1, 0xF
    beq $a0, $zero, 1f
     nop
    jal ScreenDarkStep
     move $a2, $zero
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    b 2f
     sw $v0, 0x18($t6)
1:
    lw $t7, 0x1C($v0)
    nop
    addiu $t8, $t7, 0x1
    sw $t8, 0x1C($v0)
2:
    lw $v0, 0x0($v1)
    lui $a0, %hi(LogoFirstFadeOut)
    lw $t9, 0x1C($v0)
    addiu $a0, $a0, %lo(LogoFirstFadeOut)
    slti $at, $t9, 0x50
    bne $at, $zero, 3f
     move $a1, $zero
    jal TaskSetStep
     sw $zero, 0x1C($v0)
3:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000D0D4 LogoFirstFadeOut
# WHAT IT DOES: Fades the first logo out and puts the second in its place.
# HOW: When the screen is black it frees the first sheet and loads the second at
#   the same number, so the same object goes on to draw it.
# Entry: nothing. Exit: nothing.
.section .text.LogoFirstFadeOut, "ax", @progbits
.globl LogoFirstFadeOut
LogoFirstFadeOut:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $a0, 0x18($t6)
    li $at, 0xFF
    beq $a0, $at, 1f
     move $a1, $zero
    li $a1, 0xF
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t7, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t7)
    lw $t8, 0x0($v1)
    nop
    lw $t9, 0x18($t8)
    nop
    bne $t9, $at, 2f
     nop
    jal DataSlotsFreeScene
     nop
    lui $a0, 0x5E                        # 0x005E0000
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, 0x26E0
    addiu $a0, $a0, 0xE40
    jal FileLoadPacked
     li $a2, 0x26
    b 2f
     nop
1:
    lui $a0, %hi(LogoPause)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LogoPause)
2:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000D17C LogoPause
# WHAT IT DOES: Keeps the screen black for 20 frames between the logos.
# HOW: Counts, then starts the second fade.
# Entry: nothing. Exit: nothing.
.section .text.LogoPause, "ax", @progbits
.globl LogoPause
LogoPause:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $t6, 0x1C($v0)
    lui $a0, %hi(LogoSecondShow)
    addiu $t7, $t6, 0x1
    sw $t7, 0x1C($v0)
    lw $v0, 0x0($v1)
    li $t9, 0xFF
    lw $t8, 0x1C($v0)
    addiu $a0, $a0, %lo(LogoSecondShow)
    slti $at, $t8, 0x14
    bne $at, $zero, 1f
     nop
    sw $t9, 0x18($v0)
    lw $v0, 0x0($v1)
    lui $at, %hi(screen_dark)
    lw $t0, 0x18($v0)
    move $a1, $zero
    sh $t0, %lo(screen_dark)($at)
    jal TaskSetStep
     sw $zero, 0x1C($v0)
1:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000D1F4 LogoSecondShow
# WHAT IT DOES: Fades the second logo in and shows it for 80 frames.
# HOW: As LogoFirstShow.
# Entry: nothing. Exit: nothing.
.section .text.LogoSecondShow, "ax", @progbits
.globl LogoSecondShow
LogoSecondShow:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $a0, 0x18($v0)
    li $a1, 0xF
    beq $a0, $zero, 1f
     nop
    jal ScreenDarkStep
     move $a2, $zero
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    b 2f
     sw $v0, 0x18($t6)
1:
    lw $t7, 0x1C($v0)
    nop
    addiu $t8, $t7, 0x1
    sw $t8, 0x1C($v0)
2:
    lw $t9, 0x0($v1)
    lui $a0, %hi(LogoSecondFadeOut)
    lw $t0, 0x1C($t9)
    addiu $a0, $a0, %lo(LogoSecondFadeOut)
    slti $at, $t0, 0x50
    bne $at, $zero, 3f
     nop
    jal TaskSetStep
     move $a1, $zero
3:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000D280 LogoSecondFadeOut
# WHAT IT DOES: Fades the second logo out and ends the logos.
# HOW: When the screen is black it asks for the drawing to stop, waits until it
#   has and frees what was loaded.
# Entry: nothing. Exit: nothing.
.section .text.LogoSecondFadeOut, "ax", @progbits
.globl LogoSecondFadeOut
LogoSecondFadeOut:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $a0, 0x18($t6)
    li $at, 0xFF
    beq $a0, $at, 2f
     lui $t1, %hi(frames_free)
    li $a1, 0xF
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t7, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t7)
    lw $t8, 0x0($v1)
    li $t0, 0x1
    lw $t9, 0x18($t8)
    nop
    bne $t9, $at, 1f
     lui $at, %hi(drawing_off)
    b 3f
     sb $t0, %lo(drawing_off)($at)
1:
    jal ObjectsRun
     nop
    b 4f
     lw $ra, 0x14($sp)
2:
    lbu $t1, %lo(frames_free)($t1)
    li $at, 0x2
    bne $t1, $at, 4f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    jal TaskResume
     move $a0, $zero
    jal TaskEnd
     li $a0, 0x4
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
