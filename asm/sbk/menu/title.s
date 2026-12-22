# The title screen, and the two menus it opens itself: one that starts one of
# two tasks, and one with three switches.

.set noreorder
.set noat
.set nomacro

# @routine 80001C30 TitleToDemo
# WHAT IT DOES: Leaves the title for the first of its two demos.
# HOW: Notes that the other demo is next, has the title start afresh when it
#   comes back and starts the demo's task.
# Entry: nothing. Exit: nothing; title_second_demo is 1.
.section .text.TitleToDemo, "ax", @progbits
.globl TitleToDemo
TitleToDemo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $at, %hi(title_second_demo)
    lui $a0, %hi(TitleSetup)
    sb $t6, %lo(title_second_demo)($at)
    addiu $a0, $a0, %lo(TitleSetup)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(DemoSceneInit)
    addiu $a1, $a1, %lo(DemoSceneInit)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80001C80 TitleSetup
# WHAT IT DOES: Sets the title screen up.
# HOW: Loads its pictures, makes its objects, puts five models in the
#   background and has all four pads looked over for a Rumble Pak. Without a
#   controller another object takes the menu's place.
# Entry: nothing. Exit: nothing; the next frame runs TitleRun.
.section .text.TitleSetup, "ax", @progbits
.globl TitleSetup
TitleSetup:
    lui $at, %hi(title_code_entered)
    addiu $sp, $sp, -0x28
    sb $zero, %lo(title_code_entered)($at)
    sw $ra, 0x24($sp)
    lui $at, %hi(title_code_step)
    jal ViewsReset
     sb $zero, %lo(title_code_step)($at)
    lui $at, %hi(D_800E08B0)
    lwc1 $f4, %lo(D_800E08B0)($at)       # 1.33333337f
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
    jal ViewOpenFar
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(draw_wait_length)
    lui $a0, 0x5E                        # 0x005E0000
    lui $a1, 0x5E                        # 0x005E0000
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a1, $a1, -0x3420
    addiu $a0, $a0, -0x4630
    jal FileLoadPacked
     li $a2, 0x21
    lui $a0, 0x5E                        # 0x005E0000
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, -0x230
    addiu $a0, $a0, -0x3420
    jal FileLoadPacked
     li $a2, 0x25
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x22
    lui $a0, 0x14                        # 0x00140000
    lui $a1, 0x14                        # 0x00140000
    addiu $a1, $a1, 0x7910
    addiu $a0, $a0, 0x67B0
    jal FileLoad
     li $a2, 0x8
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, 0xF70
    addiu $a0, $a0, -0x1CA0
    jal FileLoadPacked
     li $a2, 0x9
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    lw $t0, 0x0($v0)
    li $t9, 0xFF
    sw $t9, 0x18($t0)
    lw $t1, 0x0($v0)
    li $t2, 0x32
    sw $zero, 0x1C($t1)
    lw $t3, 0x0($v0)
    li $t4, 0x4B0
    sw $t2, 0x20($t3)
    lw $t5, 0x0($v0)
    move $a0, $zero
    jal ObjectListInit
     sw $t4, 0x24($t5)
    lui $t6, %hi(controller_count)
    lbu $t6, %lo(controller_count)($t6)
    nop
    beq $t6, $zero, 1f
     lui $a0, %hi(TitleMarkInit)
    addiu $a0, $a0, %lo(TitleMarkInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    b 2f
     nop
1:
    lui $a0, %hi(StartPromptUpdate)
    addiu $a0, $a0, %lo(StartPromptUpdate)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
2:
    lui $a0, %hi(TitleChoicesInit)
    addiu $a0, $a0, %lo(TitleChoicesInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(TitleBackdropInit)
    addiu $a0, $a0, %lo(TitleBackdropInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(TitleTwinkleInit)
    addiu $a0, $a0, %lo(TitleTwinkleInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(MenuSceneryInit)
    addiu $a0, $a0, %lo(MenuSceneryInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    li $a0, 0x20
    li $a1, 0x40
    jal FogSetThin
     li $a2, 0x50
    jal FigureLoadOtherMotions
     nop
    move $a0, $zero
    jal FigureInit
     move $a1, $zero
    move $a0, $zero
    jal FigureStartMotion
     move $a1, $zero
    lui $a1, 0x8                         # 0x00083000
    lui $a3, 0xFFD4                      # 0xFFD41000
    ori $a3, $a3, 0x1000
    ori $a1, $a1, 0x3000
    move $a0, $zero
    jal FigurePlace
     move $a2, $zero
    move $a0, $zero
    move $a1, $zero
    li $a2, 0x30
    jal FigureTurn
     move $a3, $zero
    li $a0, 0x1
    jal FigureInit
     li $a1, 0x1
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x4
    lui $a1, 0x56                        # 0x00564000
    lui $a3, 0x8                         # 0x0008C000
    ori $a3, $a3, 0xC000
    ori $a1, $a1, 0x4000
    li $a0, 0x1
    jal FigurePlace
     move $a2, $zero
    li $a0, 0x1
    move $a1, $zero
    li $a2, 0xDD0
    jal FigureTurn
     move $a3, $zero
    li $a0, 0x2
    jal FigureInit
     li $a1, 0x2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x3
    lui $a1, 0xFFA1                      # 0xFFA13000
    lui $a3, 0x3C                        # 0x003C8000
    ori $a3, $a3, 0x8000
    ori $a1, $a1, 0x3000
    li $a0, 0x2
    jal FigurePlace
     move $a2, $zero
    li $a0, 0x2
    move $a1, $zero
    li $a2, 0x2D0
    jal FigureTurn
     move $a3, $zero
    li $a0, 0x3
    jal FigureInit
     li $a1, 0x3
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x1
    lui $a3, 0xFFFB                      # 0xFFFB9000
    ori $a3, $a3, 0x9000
    li $a0, 0x3
    lui $a1, 0xFFB4                      # 0xFFB40000
    jal FigurePlace
     move $a2, $zero
    li $a0, 0x3
    move $a1, $zero
    li $a2, 0x1B0
    jal FigureTurn
     move $a3, $zero
    li $a0, 0x4
    jal FigureInit
     li $a1, 0x4
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x5
    lui $a1, 0x6D                        # 0x006DB000
    lui $a3, 0x4E                        # 0x004E9000
    ori $a3, $a3, 0x9000
    ori $a1, $a1, 0xB000
    li $a0, 0x4
    jal FigurePlace
     move $a2, $zero
    li $a0, 0x4
    move $a1, $zero
    li $a2, 0xDD0
    jal FigureTurn
     move $a3, $zero
    jal CameraResetAll
     nop
    move $a0, $zero
    jal CameraSetMode
     li $a1, 0x1F
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    lui $at, %hi(screen_dark)
    lw $t8, 0x18($t7)
    li $t9, 0x1
    sh $t8, %lo(screen_dark)($at)
    lui $at, %hi(screen_fades_white)
    sb $t9, %lo(screen_fades_white)($at)
    li $a0, 0x4A
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(TitleRun)
    addiu $a0, $a0, %lo(TitleRun)
    jal TaskSetStep
     move $a1, $zero
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80002024 TitleRun
# WHAT IT DOES: Runs the title screen: fades it in, then takes the choice of
#   one of its three lines.
# HOW: Music starts after 50 frames; after 1200 frames without a choice the
#   screen leaves for a demo. The code of TitleCodeListen is listened for all
#   the while. Two of the five models are drawn by FigureShowAgain but for the
#   first step of the fade.
# Entry: nothing. Exit: nothing.
.section .text.TitleRun, "ax", @progbits
.globl TitleRun
TitleRun:
    addiu $sp, $sp, -0x28
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    sw $ra, 0x14($sp)
    sw $zero, 0x1C($sp)
    lw $v1, 0x18($v0)
    nop
    beq $v1, $zero, 1f
     sll $a0, $v1, 16
    sra $t6, $a0, 16
    move $a0, $t6
    li $a1, 0x10
    jal ScreenDarkStep
     move $a2, $zero
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    lui $t8, %hi(current_task)
    sw $v0, 0x18($t7)
    lw $t8, %lo(current_task)($t8)
    lui $at, %hi(screen_fades_white)
    lw $t9, 0x18($t8)
    nop
    bne $t9, $zero, 9f
     nop
    b 9f
     sb $zero, %lo(screen_fades_white)($at)
1:
    lw $v1, 0x20($v0)
    lui $t1, %hi(current_task)
    beq $v1, $zero, 2f
     addiu $t0, $v1, -0x1
    sw $t0, 0x20($v0)
    lw $t1, %lo(current_task)($t1)
    nop
    lw $t2, 0x20($t1)
    nop
    bne $t2, $zero, 2f
     nop
    jal SongPlay
     move $a0, $zero
2:
    lui $a0, %hi(buttons_pressed)
    lw $a0, %lo(buttons_pressed)($a0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t3, $a0, $at
    beq $t3, $zero, 3f
     lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    li $a1, 0x32
    lw $v1, 0x1C($v0)
    nop
    beq $v1, $zero, 3f
     addiu $t4, $v1, -0x1
    sw $t4, 0x1C($v0)
    jal SoundPlay
     li $a0, 0x19
    lui $a0, %hi(buttons_pressed)
    lw $a0, %lo(buttons_pressed)($a0)
    nop
3:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t5, $a0, $at
    beq $t5, $zero, 4f
     lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    li $at, 0x2
    lw $v1, 0x1C($v0)
    li $a1, 0x32
    beq $v1, $at, 4f
     addiu $t6, $v1, 0x1
    sw $t6, 0x1C($v0)
    jal SoundPlay
     li $a0, 0x19
    lui $a0, %hi(buttons_pressed)
    lw $a0, %lo(buttons_pressed)($a0)
    nop
4:
    andi $t7, $a0, 0x1000
    bne $t7, $zero, 5f
     andi $t8, $a0, 0x8000
    beq $t8, $zero, 6f
5:
     li $t9, 0x1
    sw $t9, 0x1C($sp)
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
6:
    lw $t0, 0x1C($sp)
    lui $v0, %hi(current_task)
    bne $t0, $zero, 7f
     lui $a0, %hi(TitleLeave)
    lw $v0, %lo(current_task)($v0)
    lui $t3, %hi(current_task)
    lw $t1, 0x24($v0)
    li $t5, 0x1
    addiu $t2, $t1, -0x1
    sw $t2, 0x24($v0)
    lw $t3, %lo(current_task)($t3)
    nop
    lw $t4, 0x24($t3)
    nop
    bne $t4, $zero, 8f
     lw $t6, 0x1C($sp)
    sw $t5, 0x1C($sp)
7:
    lw $t6, 0x1C($sp)
8:
    addiu $a0, $a0, %lo(TitleLeave)
    beq $t6, $zero, 9f
     nop
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0xC
9:
    jal CameraRunOne
     move $a0, $zero
    jal TitleCodeListen
     nop
    beq $v0, $zero, 10f
     li $t7, 0x1
    lui $at, %hi(title_code_entered)
    sb $t7, %lo(title_code_entered)($at)
    li $a0, 0x26
    jal SoundPlay
     li $a1, 0x32
10:
    jal FigurePlayLoop
     move $a0, $zero
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigurePlayLoop
     li $a0, 0x3
    jal FigurePlayLoop
     li $a0, 0x4
    lui $t8, %hi(current_task)
    lw $t8, %lo(current_task)($t8)
    li $at, 0xEF
    lw $t9, 0x18($t8)
    nop
    bne $t9, $at, 11f
     nop
    jal FigureShow
     move $a0, $zero
    jal FigureShow
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x4
    b 12f
     nop
11:
    jal FigureShowAgain
     move $a0, $zero
    jal FigureShow
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x2
    jal FigureShowAgain
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x4
12:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 800022B8 TitleLeave
# WHAT IT DOES: Fades the title out and goes where the choice says.
# HOW: Once the last frame is off the screen: the game, one of the two
#   menus, or, when time ran out, the two demos in turn.
# Entry: nothing. Exit: nothing.
.section .text.TitleLeave, "ax", @progbits
.globl TitleLeave
TitleLeave:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    li $at, 0xFF
    beq $v0, $at, 2f
     lui $t2, %hi(frames_free)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x28
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    nop
    lw $t0, 0x18($t9)
    nop
    bne $t0, $at, 1f
     li $t1, 0x1
    lui $at, %hi(drawing_off)
    b 7f
     sb $t1, %lo(drawing_off)($at)
1:
    jal CameraRunOne
     move $a0, $zero
    jal FigurePlayLoop
     move $a0, $zero
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigurePlayLoop
     li $a0, 0x3
    jal FigurePlayLoop
     li $a0, 0x4
    jal FigureShow
     move $a0, $zero
    jal FigureShow
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x4
    jal ObjectsRun
     nop
    b 8f
     lw $ra, 0x14($sp)
2:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 8f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $v1, %hi(current_task)
    lui $at, %hi(draw_wait_length)
    addiu $v1, $v1, %lo(current_task)
    sb $zero, %lo(draw_wait_length)($at)
    lw $v0, 0x0($v1)
    nop
    lw $t3, 0x24($v0)
    nop
    beq $t3, $zero, 5f
     nop
    lw $v1, 0x1C($v0)
    li $a0, 0x2
    bne $v1, $zero, 3f
     li $at, 0x1
    lui $a1, %hi(MenuFlowNewGame)
    addiu $a1, $a1, %lo(MenuFlowNewGame)
    jal TaskStart
     li $a2, 0x64
    jal TaskEnd
     li $a0, 0x3
    b 8f
     lw $ra, 0x14($sp)
3:
    bne $v1, $at, 4f
     lui $a0, %hi(OptionsSetup)
    lui $a0, %hi(TitleSecondMenuSetup)
    addiu $a0, $a0, %lo(TitleSecondMenuSetup)
    jal TaskSetStep
     move $a1, $zero
    b 8f
     lw $ra, 0x14($sp)
4:
    addiu $a0, $a0, %lo(OptionsSetup)
    jal TaskSetStep
     move $a1, $zero
    b 8f
     lw $ra, 0x14($sp)
5:
    lui $v0, %hi(title_second_demo)
    addiu $v0, $v0, %lo(title_second_demo)
    lbu $t4, 0x0($v0)
    lui $a0, %hi(TitleSetup)
    bne $t4, $zero, 6f
     addiu $a0, $a0, %lo(TitleSetup)
    lui $a0, %hi(TitleToDemo)
    addiu $a0, $a0, %lo(TitleToDemo)
    jal TaskSetStep
     move $a1, $zero
    b 8f
     lw $ra, 0x14($sp)
6:
    sb $zero, 0x0($v0)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(DemoRaceInit)
    addiu $a1, $a1, %lo(DemoRaceInit)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x3
7:
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800024A8 TitleSecondMenuSetup
# WHAT IT DOES: Sets up the menu behind the title's second line.
# HOW: Its pictures, the text and backdrop objects and one model.
# Entry: nothing. Exit: nothing; the next frame runs TitleSecondMenuRun.
.section .text.TitleSecondMenuSetup, "ax", @progbits
.globl TitleSecondMenuSetup
TitleSecondMenuSetup:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal ViewsReset
     nop
    li $t6, 0x80
    lui $at, %hi(first_view_fade)
    sh $t6, %lo(first_view_fade)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(D_800E08B4)
    lwc1 $f4, %lo(D_800E08B4)($at)       # 1.33333337f
    li $t7, 0xD0
    li $t8, 0x140
    li $t9, 0xF0
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpenFar
     swc1 $f4, 0x1C($sp)
    lui $a0, 0x14                        # 0x00140000
    lui $a1, 0x14                        # 0x00140000
    addiu $a1, $a1, 0x7910
    addiu $a0, $a0, 0x67B0
    jal FileLoad
     li $a2, 0x8
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, 0xF70
    addiu $a0, $a0, -0x1CA0
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x2220
    addiu $a0, $a0, 0x1A90
    jal FileLoadPacked
     li $a2, 0x28
    jal CameraResetAll
     nop
    move $a0, $zero
    jal CameraSetMode
     li $a1, 0x1F
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(MenuSceneryInit)
    addiu $a0, $a0, %lo(MenuSceneryInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(menu_answer)
    lui $a0, %hi(ThreeChoiceInit)
    sb $zero, %lo(menu_answer)($at)
    addiu $a0, $a0, %lo(ThreeChoiceInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    li $a0, 0x20
    li $a1, 0x40
    jal FogSetThin
     li $a2, 0x50
    jal FigureLoadOtherMotions
     nop
    li $a0, 0x4
    jal FigureInit
     li $a1, 0x4
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x5
    lui $a3, 0x50                        # 0x00509000
    ori $a3, $a3, 0x9000
    li $a0, 0x4
    lui $a1, 0xFFE0                      # 0xFFE00000
    jal FigurePlace
     move $a2, $zero
    li $a0, 0x4
    move $a1, $zero
    li $a2, 0x100
    jal FigureTurn
     move $a3, $zero
    lui $a0, %hi(TitleSecondMenuRun)
    addiu $a0, $a0, %lo(TitleSecondMenuRun)
    jal TaskSetStep
     move $a1, $zero
    jal SongPlay
     li $a0, 0x7
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8000262C TitleSecondMenuRun
# WHAT IT DOES: Runs that menu: three lines, the last of them the way back.
# HOW: Fades in first. B chooses the last line.
# Entry: nothing. Exit: nothing; scene_signal the line chosen.
.section .text.TitleSecondMenuRun, "ax", @progbits
.globl TitleSecondMenuRun
TitleSecondMenuRun:
    lui $v1, %hi(screen_dark)
    addiu $v1, $v1, %lo(screen_dark)
    lh $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x10
    sh $t7, 0x0($v1)
    lh $t8, 0x0($v1)
    sw $ra, 0x14($sp)
    bgez $t8, 6f
     lui $v0, %hi(buttons_pressed)
    sh $zero, 0x0($v1)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t9, $v0, $at
    beq $t9, $zero, 1f
     lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t0, 0x0($v1)
    li $a0, 0x19
    beq $t0, $zero, 2f
     lui $at, 0x2                         # 0x00020000
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t1, 0x0($v1)
    lui $v0, %hi(buttons_pressed)
    addiu $t2, $t1, -0x1
    sw $t2, 0x0($v1)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
1:
    lui $at, 0x2                         # 0x00020400
2:
    ori $at, $at, 0x400
    lui $v1, %hi(scene_signal)
    and $t3, $v0, $at
    beq $t3, $zero, 3f
     addiu $v1, $v1, %lo(scene_signal)
    lw $t4, 0x0($v1)
    li $at, 0x2
    beq $t4, $at, 3f
     li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t5, 0x0($v1)
    lui $v0, %hi(buttons_pressed)
    addiu $t6, $t5, 0x1
    sw $t6, 0x0($v1)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
3:
    andi $t7, $v0, 0xD000
    beq $t7, $zero, 6f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $t8, %hi(buttons_pressed)
    lw $t8, %lo(buttons_pressed)($t8)
    lui $v1, %hi(scene_signal)
    andi $t9, $t8, 0x4000
    beq $t9, $zero, 4f
     addiu $v1, $v1, %lo(scene_signal)
    li $t0, 0x2
    sw $t0, 0x0($v1)
4:
    li $t1, 0x1
    lui $at, %hi(menu_answer)
    sb $t1, %lo(menu_answer)($at)
    lw $t2, 0x0($v1)
    li $at, 0x2
    bne $t2, $at, 5f
     nop
    jal SongStop
     li $a0, 0x3C
5:
    lui $a0, %hi(TitleSecondMenuFade)
    addiu $a0, $a0, %lo(TitleSecondMenuFade)
    jal TaskSetStep
     move $a1, $zero
6:
    jal CameraRunOne
     move $a0, $zero
    jal FigurePlayLoop
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80002794 TitleSecondMenuFade
# WHAT IT DOES: Fades that menu out.
# HOW: 16 steps, then asks for the screen to stop.
# Entry: nothing. Exit: nothing.
.section .text.TitleSecondMenuFade, "ax", @progbits
.globl TitleSecondMenuFade
TitleSecondMenuFade:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, 0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t9, 0xFF
    sh $t9, 0x0($v0)
    li $t0, 0x1
    lui $at, %hi(drawing_off)
    lui $a0, %hi(TitleSecondMenuLeave)
    sb $t0, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(TitleSecondMenuLeave)
    jal TaskSetStep
     move $a1, $zero
1:
    jal CameraRunOne
     move $a0, $zero
    jal FigurePlayLoop
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80002810 TitleSecondMenuLeave
# WHAT IT DOES: Goes where that menu's choice says.
# HOW: The title is next in any case; the first two lines put a task of their
#   own on top of it.
# Entry: nothing. Exit: nothing.
.section .text.TitleSecondMenuLeave, "ax", @progbits
.globl TitleSecondMenuLeave
TitleSecondMenuLeave:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 2f
     sw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    lui $a0, %hi(TitleSetup)
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a0, $a0, %lo(TitleSetup)
    jal TaskSetStep
     move $a1, $zero
    lui $v0, %hi(scene_signal)
    lw $v0, %lo(scene_signal)($v0)
    li $a0, 0x4
    bne $v0, $zero, 1f
     li $at, 0x1
    lui $a1, %hi(LessonTryStart)
    addiu $a1, $a1, %lo(LessonTryStart)
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x3
    b 3f
     lw $ra, 0x14($sp)
1:
    bne $v0, $at, 2f
     li $a0, 0x4
    lui $a1, %hi(LessonMenuStart)
    addiu $a1, $a1, %lo(LessonMenuStart)
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x3
2:
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800028B4 OptionsSetup
# WHAT IT DOES: Sets up the menu behind the title's third line, three switches.
# HOW: Its pictures and the text and backdrop objects.
# Entry: nothing. Exit: nothing; the next frame runs OptionsRun.
.section .text.OptionsSetup, "ax", @progbits
.globl OptionsSetup
OptionsSetup:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal ViewsReset
     nop
    lui $at, %hi(D_800E08B8)
    lwc1 $f4, %lo(D_800E08B8)($at)       # 1.33333337f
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
    jal ViewOpenFar
     swc1 $f4, 0x1C($sp)
    li $t9, 0x80
    lui $at, %hi(first_view_fade)
    sh $t9, %lo(first_view_fade)($at)
    lui $at, %hi(draw_wait_length)
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x29
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x2220
    addiu $a0, $a0, 0x1A90
    jal FileLoadPacked
     li $a2, 0x28
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x2A
    lui $a0, 0x14                        # 0x00140000
    lui $a1, 0x14                        # 0x00140000
    addiu $a1, $a1, 0x7910
    addiu $a0, $a0, 0x67B0
    jal FileLoad
     li $a2, 0x8
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, 0xF70
    addiu $a0, $a0, -0x1CA0
    jal FileLoadPacked
     li $a2, 0x9
    jal CameraResetAll
     nop
    move $a0, $zero
    jal CameraSetMode
     li $a1, 0x1F
    jal ObjectListInit
     move $a0, $zero
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(menu_answer)
    lui $a0, %hi(VersusSettingsInit)
    sb $zero, %lo(menu_answer)($at)
    addiu $a0, $a0, %lo(VersusSettingsInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(MenuSceneryInit)
    addiu $a0, $a0, %lo(MenuSceneryInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    li $a0, 0x20
    li $a1, 0x40
    jal FogSetThin
     li $a2, 0x50
    lui $a0, %hi(OptionsRun)
    addiu $a0, $a0, %lo(OptionsRun)
    jal TaskSetStep
     move $a1, $zero
    jal SongPlay
     li $a0, 0x7
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80002A1C OptionsRun
# WHAT IT DOES: Runs the menu of switches: three of them and the way back.
# HOW: Up and down choose a line, right and left turn its switch; B goes to
#   the last line, which any button then takes. The first switch counts the
#   other way from the two below it.
# Entry: nothing. Exit: nothing; laps_choosable, course_boxes_off and course_coins_off.
.section .text.OptionsRun, "ax", @progbits
.globl OptionsRun
OptionsRun:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    bgez $t8, 14f
     lui $v1, %hi(buttons_pressed)
    sh $zero, 0x0($v0)
    lw $v1, %lo(buttons_pressed)($v1)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t9, $v1, $at
    beq $t9, $zero, 1f
     lui $v0, %hi(scene_signal)
    lw $v0, %lo(scene_signal)($v0)
    lui $at, %hi(scene_signal)
    beq $v0, $zero, 1f
     addiu $t0, $v0, -0x1
    sw $t0, %lo(scene_signal)($at)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
1:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t1, $v1, $at
    beq $t1, $zero, 2f
     lui $v0, %hi(scene_signal)
    lw $v0, %lo(scene_signal)($v0)
    li $at, 0x3
    beq $v0, $at, 2f
     addiu $t2, $v0, 0x1
    lui $at, %hi(scene_signal)
    sw $t2, %lo(scene_signal)($at)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
2:
    andi $t3, $v1, 0x4000
    beq $t3, $zero, 3f
     li $t4, 0x3
    lui $at, %hi(scene_signal)
    sw $t4, %lo(scene_signal)($at)
3:
    lui $at, 0x4                         # 0x00040100
    ori $at, $at, 0x100
    and $t5, $v1, $at
    beq $t5, $zero, 7f
     lui $v0, %hi(scene_signal)
    lw $v0, %lo(scene_signal)($v0)
    li $a2, 0x1
    beq $v0, $zero, 4f
     nop
    beq $v0, $a2, 5f
     li $at, 0x2
    beq $v0, $at, 6f
     nop
    b 8f
     lui $at, 0x8                         # 0x00080000
4:
    lui $v0, %hi(laps_choosable)
    lbu $v0, %lo(laps_choosable)($v0)
    lui $at, %hi(laps_choosable)
    beq $v0, $zero, 7f
     addiu $t6, $v0, -0x1
    sb $t6, %lo(laps_choosable)($at)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    b 8f
     lui $at, 0x8                         # 0x00080000
5:
    lui $v0, %hi(course_boxes_off)
    lbu $v0, %lo(course_boxes_off)($v0)
    lui $at, %hi(course_boxes_off)
    beq $a2, $v0, 7f
     addiu $t7, $v0, 0x1
    sb $t7, %lo(course_boxes_off)($at)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    b 8f
     lui $at, 0x8                         # 0x00080000
6:
    lui $v0, %hi(course_coins_off)
    lbu $v0, %lo(course_coins_off)($v0)
    lui $at, %hi(course_coins_off)
    beq $a2, $v0, 7f
     addiu $t8, $v0, 0x1
    sb $t8, %lo(course_coins_off)($at)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
7:
    lui $at, 0x8                         # 0x00080200
8:
    ori $at, $at, 0x200
    and $t9, $v1, $at
    beq $t9, $zero, 12f
     li $a2, 0x1
    lui $v0, %hi(scene_signal)
    lw $v0, %lo(scene_signal)($v0)
    lui $a3, %hi(laps_choosable)
    beq $v0, $zero, 9f
     addiu $a3, $a3, %lo(laps_choosable)
    beq $v0, $a2, 10f
     li $at, 0x2
    beq $v0, $at, 11f
     lui $a2, %hi(course_coins_off)
    b 13f
     andi $t3, $v1, 0xD000
9:
    lbu $v0, 0x0($a3)
    li $a0, 0x19
    beq $a2, $v0, 12f
     addiu $t0, $v0, 0x1
    sb $t0, 0x0($a3)
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    b 13f
     andi $t3, $v1, 0xD000
10:
    lui $a2, %hi(course_boxes_off)
    addiu $a2, $a2, %lo(course_boxes_off)
    lbu $v0, 0x0($a2)
    li $a0, 0x19
    beq $v0, $zero, 12f
     addiu $t1, $v0, -0x1
    sb $t1, 0x0($a2)
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    b 13f
     andi $t3, $v1, 0xD000
11:
    addiu $a2, $a2, %lo(course_coins_off)
    lbu $v0, 0x0($a2)
    li $a0, 0x19
    beq $v0, $zero, 12f
     addiu $t2, $v0, -0x1
    sb $t2, 0x0($a2)
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
12:
    andi $t3, $v1, 0xD000
13:
    beq $t3, $zero, 14f
     lui $t4, %hi(scene_signal)
    lw $t4, %lo(scene_signal)($t4)
    li $at, 0x3
    bne $t4, $at, 14f
     nop
    jal SongStop
     li $a0, 0x3C
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(OptionsFade)
    addiu $a0, $a0, %lo(OptionsFade)
    jal TaskSetStep
     move $a1, $zero
14:
    jal CameraRunOne
     move $a0, $zero
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80002CE4 OptionsFade
# WHAT IT DOES: Fades the menu of switches out.
# HOW: 16 steps, then asks for the screen to stop.
# Entry: nothing. Exit: nothing.
.section .text.OptionsFade, "ax", @progbits
.globl OptionsFade
OptionsFade:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, 0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t9, 0xFF
    sh $t9, 0x0($v0)
    li $t0, 0x1
    lui $at, %hi(drawing_off)
    lui $a0, %hi(OptionsLeave)
    sb $t0, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(OptionsLeave)
    jal TaskSetStep
     move $a1, $zero
1:
    jal CameraRunOne
     move $a0, $zero
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80002D50 OptionsLeave
# WHAT IT DOES: Goes from the switches back to the title.
# HOW: Once the last frame is off the screen.
# Entry: nothing. Exit: nothing.
.section .text.OptionsLeave, "ax", @progbits
.globl OptionsLeave
OptionsLeave:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    lui $a0, %hi(TitleSetup)
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a0, $a0, %lo(TitleSetup)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80002DA0 TitleCodeListen
# WHAT IT DOES: Listens for the secret code at the title: stick down, stick up,
#   cross down, cross up, C down, C up, L, R, Z, cross left, C right, stick up,
#   B, cross right, C left, START.
# HOW: Steps on when the next button is held; letting go or still holding the
#   last one is fine, anything else loses the code until the title is set up
#   again.
# Entry: nothing. Exit: 1 in the frame the code is complete, else 0.
# @table 800E08BC TitleCodeListen_table
.section .text.TitleCodeListen, "ax", @progbits
.globl TitleCodeListen
TitleCodeListen:
    lui $a0, %hi(title_code_step)
    addiu $a0, $a0, %lo(title_code_step)
    lbu $v0, 0x0($a0)
    nop
    sltiu $at, $v0, 0x10
    beq $at, $zero, 32f
     sll $t6, $v0, 2
    lui $at, %hi(TitleCodeListen_table)
    addu $at, $at, $t6
    lw $t6, %lo(TitleCodeListen_table)($at)
    nop
    jr $t6
     nop
1:
    lui $t7, %hi(buttons_held)
    lw $t7, %lo(buttons_held)($t7)
    lui $at, 0x2                         # 0x00020000
    bne $t7, $at, 32f
     addiu $t8, $v0, 0x1
    b 32f
     sb $t8, 0x0($a0)
2:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    lui $at, 0x2                         # 0x00020000
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     lui $at, 0x1                         # 0x00010000
    bne $v1, $at, 3f
     li $t0, 0xFF
    addiu $t9, $v0, 0x1
    b 32f
     sb $t9, 0x0($a0)
3:
    b 32f
     sb $t0, 0x0($a0)
4:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    lui $at, 0x1                         # 0x00010000
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x400
    bne $v1, $at, 5f
     li $t2, 0xFF
    addiu $t1, $v0, 0x1
    b 32f
     sb $t1, 0x0($a0)
5:
    b 32f
     sb $t2, 0x0($a0)
6:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x400
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x800
    bne $v1, $at, 7f
     li $t4, 0xFF
    addiu $t3, $v0, 0x1
    b 32f
     sb $t3, 0x0($a0)
7:
    b 32f
     sb $t4, 0x0($a0)
8:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x800
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x4
    bne $v1, $at, 9f
     li $t6, 0xFF
    addiu $t5, $v0, 0x1
    b 32f
     sb $t5, 0x0($a0)
9:
    b 32f
     sb $t6, 0x0($a0)
10:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x4
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x8
    bne $v1, $at, 11f
     li $t8, 0xFF
    addiu $t7, $v0, 0x1
    b 32f
     sb $t7, 0x0($a0)
11:
    b 32f
     sb $t8, 0x0($a0)
12:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x8
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x20
    bne $v1, $at, 13f
     li $t0, 0xFF
    addiu $t9, $v0, 0x1
    b 32f
     sb $t9, 0x0($a0)
13:
    b 32f
     sb $t0, 0x0($a0)
14:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x20
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x10
    bne $v1, $at, 15f
     li $t2, 0xFF
    addiu $t1, $v0, 0x1
    b 32f
     sb $t1, 0x0($a0)
15:
    b 32f
     sb $t2, 0x0($a0)
16:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x10
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x2000
    bne $v1, $at, 17f
     li $t4, 0xFF
    addiu $t3, $v0, 0x1
    b 32f
     sb $t3, 0x0($a0)
17:
    b 32f
     sb $t4, 0x0($a0)
18:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x2000
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x200
    bne $v1, $at, 19f
     li $t6, 0xFF
    addiu $t5, $v0, 0x1
    b 32f
     sb $t5, 0x0($a0)
19:
    b 32f
     sb $t6, 0x0($a0)
20:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x200
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x1
    bne $v1, $at, 21f
     li $t8, 0xFF
    addiu $t7, $v0, 0x1
    b 32f
     sb $t7, 0x0($a0)
21:
    b 32f
     sb $t8, 0x0($a0)
22:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x1
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     lui $at, 0x1                         # 0x00010000
    bne $v1, $at, 23f
     li $t0, 0xFF
    addiu $t9, $v0, 0x1
    b 32f
     sb $t9, 0x0($a0)
23:
    b 32f
     sb $t0, 0x0($a0)
24:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    lui $at, 0x1                         # 0x00010000
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x4000
    bne $v1, $at, 25f
     li $t2, 0xFF
    addiu $t1, $v0, 0x1
    b 32f
     sb $t1, 0x0($a0)
25:
    b 32f
     sb $t2, 0x0($a0)
26:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x4000
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x100
    bne $v1, $at, 27f
     li $t4, 0xFF
    addiu $t3, $v0, 0x1
    b 32f
     sb $t3, 0x0($a0)
27:
    b 32f
     sb $t4, 0x0($a0)
28:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x100
    beq $v1, $at, 32f
     nop
    beq $v1, $zero, 32f
     li $at, 0x2
    bne $v1, $at, 29f
     li $t6, 0xFF
    addiu $t5, $v0, 0x1
    b 32f
     sb $t5, 0x0($a0)
29:
    b 32f
     sb $t6, 0x0($a0)
30:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    li $at, 0x2
    beq $v1, $at, 33f
     move $v0, $zero
    beq $v1, $zero, 32f
     li $at, 0x1000
    bne $v1, $at, 31f
     li $t7, 0xFF
    jr $ra
     li $v0, 0x1
31:
    sb $t7, 0x0($a0)
32:
    move $v0, $zero
33:
    jr $ra
     nop
.section .rodata.TitleCodeListen_table, "a", @progbits
TitleCodeListen_table:
    .word 1b
    .word 2b
    .word 4b
    .word 6b
    .word 8b
    .word 10b
    .word 12b
    .word 14b
    .word 16b
    .word 18b
    .word 20b
    .word 22b
    .word 24b
    .word 26b
    .word 28b
    .word 30b
