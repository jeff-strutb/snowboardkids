# The lessons that are shown: a menu to pick one from, then a recorded run that
# shows it, first in a small window, then full screen. The menu picks 1 to 11
# in lesson_shown, or 12 to leave.

.set noreorder
.set noat
.set nomacro

# @routine 8003F520 LessonMenuStart
# WHAT IT DOES: Starts the shown lessons with the first one picked.
# HOW: Sets lesson_shown and goes on to LessonMenuInit.
# Entry: nothing. Exit: lesson_shown is 1.
.section .text.LessonMenuStart, "ax", @progbits
.globl LessonMenuStart
LessonMenuStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $at, %hi(lesson_shown)
    lui $a0, %hi(LessonMenuInit)
    sb $t6, %lo(lesson_shown)($at)
    addiu $a0, $a0, %lo(LessonMenuInit)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003F554 LessonMenuInit
# WHAT IT DOES: Sets the menu of the shown lessons up.
# HOW: Loads its pictures, empties the object list, sets the one view and the shot the
#   camera takes, makes the two objects of the menu and starts tune 7.
# Entry: nothing. Exit: menu_answer is 0, no choice yet; the screen is dark.
.section .text.LessonMenuInit, "ax", @progbits
.globl LessonMenuInit
LessonMenuInit:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x2220
    addiu $a0, $a0, 0x1A90
    jal FileLoadPacked
     li $a2, 0x28
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x29
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x2A
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x3720
    addiu $a0, $a0, 0x5A80
    jal FileLoadPacked
     li $a2, 0x1F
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
    lui $at, %hi(menu_answer)
    sb $zero, %lo(menu_answer)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(screen_dark)
    li $t6, 0xFF
    jal ViewsReset
     sh $t6, %lo(screen_dark)($at)
    li $t7, 0x80
    lui $at, %hi(first_view_fade)
    sh $t7, %lo(first_view_fade)($at)
    jal ObjectListInit
     move $a0, $zero
    lui $at, %hi(D_800E10D0)
    lwc1 $f4, %lo(D_800E10D0)($at)       # 1.33333337f
    li $t8, 0xD0
    li $t9, 0x140
    li $t0, 0xF0
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpenFar
     swc1 $f4, 0x1C($sp)
    jal CameraResetAll
     nop
    move $a0, $zero
    jal CameraSetMode
     li $a1, 0x1F
    lui $a0, %hi(MenuSceneryInit)
    addiu $a0, $a0, %lo(MenuSceneryInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(ItemGuideInit)
    addiu $a0, $a0, %lo(ItemGuideInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(LessonMenuFadeIn)
    addiu $a0, $a0, %lo(LessonMenuFadeIn)
    jal TaskSetStep
     move $a1, $zero
    jal SongPlay
     li $a0, 0x7
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003F6C0 LessonMenuFadeIn
# WHAT IT DOES: Fades the menu of the shown lessons in.
# HOW: Takes 16 off the fade each frame; at 0 goes on to LessonMenuRun. The camera and
#   the objects run meanwhile.
# Entry: nothing. Exit: nothing.
.section .text.LessonMenuFadeIn, "ax", @progbits
.globl LessonMenuFadeIn
LessonMenuFadeIn:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    bgtz $t8, 1f
     lui $a0, %hi(LessonMenuRun)
    sh $zero, 0x0($v0)
    addiu $a0, $a0, %lo(LessonMenuRun)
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

# @routine 8003F718 LessonMenuRun
# WHAT IT DOES: Runs the menu of the shown lessons until a choice is made.
# HOW: The menu's object sets menu_answer. The music fades only when the choice is to
#   leave.
# Entry: nothing. Exit: nothing.
.section .text.LessonMenuRun, "ax", @progbits
.globl LessonMenuRun
LessonMenuRun:
    lui $t6, %hi(menu_answer)
    lbu $t6, %lo(menu_answer)($t6)
    addiu $sp, $sp, -0x18
    beq $t6, $zero, 2f
     sw $ra, 0x14($sp)
    lui $t7, %hi(lesson_shown)
    lbu $t7, %lo(lesson_shown)($t7)
    li $at, 0xC
    bne $t7, $at, 1f
     nop
    jal SongStop
     li $a0, 0x3C
1:
    lui $a0, %hi(LessonMenuFadeOut)
    addiu $a0, $a0, %lo(LessonMenuFadeOut)
    jal TaskSetStep
     move $a1, $zero
2:
    jal CameraRunOne
     move $a0, $zero
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003F778 LessonMenuFadeOut
# WHAT IT DOES: Fades the menu of the shown lessons out.
# HOW: Adds 16 to the fade each frame; once dark asks for the screen to be given up and
#   goes on to LessonMenuEnd.
# Entry: nothing. Exit: nothing.
.section .text.LessonMenuFadeOut, "ax", @progbits
.globl LessonMenuFadeOut
LessonMenuFadeOut:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, 0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    slti $at, $t8, 0xFF
    bne $at, $zero, 1f
     li $t9, 0xFF
    sh $t9, 0x0($v0)
    li $t0, 0x1
    lui $at, %hi(drawing_off)
    lui $a0, %hi(LessonMenuEnd)
    sb $t0, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(LessonMenuEnd)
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

# @routine 8003F7E4 LessonMenuEnd
# WHAT IT DOES: Leaves the menu of the shown lessons, for the run picked or for good.
# HOW: Waits until frames_free is 2 and gives the loaded files back. A lesson goes on to
#   LessonShowInit; LEAVE wakes the task that waits for this one and ends.
# Entry: nothing. Exit: nothing.
.section .text.LessonMenuEnd, "ax", @progbits
.globl LessonMenuEnd
LessonMenuEnd:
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
    lui $t7, %hi(lesson_shown)
    lbu $t7, %lo(lesson_shown)($t7)
    sb $zero, %lo(draw_wait_length)($at)
    li $at, 0xC
    beq $t7, $at, 1f
     li $a0, 0x3
    lui $a0, %hi(LessonShowInit)
    addiu $a0, $a0, %lo(LessonShowInit)
    jal TaskSetStep
     move $a1, $zero
    b 3f
     lw $ra, 0x14($sp)
1:
    lui $at, %hi(scene_signal)
    jal TaskResume
     sw $zero, %lo(scene_signal)($at)
    jal TaskEnd
     li $a0, 0x4
2:
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003F864 LessonShowInit
# WHAT IT DOES: Sets the picked lesson's recorded run up in a small window, its text
#   under it.
# HOW: A race of four riders on recorded inputs (run_playing is 5), its course and inputs from
#   lesson_runs. The display is made for one view, player_count being 1 only for that call.
# Entry: nothing. Exit: the race's globals are set, scene_signal is 1, the screen is dark.
.section .text.LessonShowInit, "ax", @progbits
.globl LessonShowInit
LessonShowInit:
    lui $t6, %hi(lesson_shown)
    lbu $t6, %lo(lesson_shown)($t6)
    lui $t8, %hi(lesson_runs)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addu $t8, $t8, $t7
    lbu $t8, %lo(lesson_runs)($t8)
    lui $at, %hi(course)
    sh $t8, %lo(course)($at)
    lui $at, %hi(race_paused)
    sb $zero, %lo(race_paused)($at)
    lui $at, %hi(replay_on)
    sb $zero, %lo(replay_on)($at)
    lui $at, %hi(result_kind)
    sb $zero, %lo(result_kind)($at)
    lui $at, %hi(opening_scene_on)
    sb $zero, %lo(opening_scene_on)($at)
    lui $at, %hi(lesson_tried)
    sb $zero, %lo(lesson_tried)($at)
    lui $at, %hi(menu_mode)
    addiu $sp, $sp, -0x30
    sb $zero, %lo(menu_mode)($at)
    sw $ra, 0x2C($sp)
    lui $at, %hi(skill_game)
    sw $s0, 0x28($sp)
    jal RandomRestart
     sb $zero, %lo(skill_game)($at)
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $v1, 0x3
    li $s0, 0x1
    li $t9, 0x1
    li $t0, 0x2
    li $t1, 0x5
    li $t2, 0x6
    li $t3, 0x7
    li $t4, 0x2
    li $t5, 0x3
    sb $zero, 0x4($v0)
    sb $zero, 0x610($v0)
    sb $zero, 0xC1C($v0)
    sb $zero, 0x1228($v0)
    sb $zero, 0x10($v0)
    sb $t9, 0x61C($v0)
    sb $t0, 0xC28($v0)
    sb $v1, 0x1234($v0)
    sb $zero, 0x11($v0)
    sb $zero, 0x61D($v0)
    sb $zero, 0xC29($v0)
    sb $zero, 0x1235($v0)
    sb $v1, 0x12($v0)
    sb $t1, 0x61E($v0)
    sb $t2, 0xC2A($v0)
    sb $t3, 0x1236($v0)
    sb $zero, 0x17($v0)
    sb $s0, 0x623($v0)
    sb $t4, 0xC2F($v0)
    sb $t5, 0x123B($v0)
    li $t6, 0x4
    lui $at, %hi(player_count)
    sb $t6, %lo(player_count)($at)
    sb $s0, 0x13($v0)
    sb $s0, 0x61F($v0)
    sb $s0, 0xC2B($v0)
    sb $s0, 0x1237($v0)
    lui $at, %hi(rider_count)
    li $t7, 0x4
    sb $t7, %lo(rider_count)($at)
    lui $at, %hi(lap_count)
    li $t8, 0x5
    sh $t8, %lo(lap_count)($at)
    lui $at, %hi(lift_turn_next)
    li $t9, 0x64
    sh $t9, %lo(lift_turn_next)($at)
    jal ObjectListInit
     move $a0, $s0
    lui $at, %hi(riders+0x15)
    sb $zero, %lo(riders+0x15)($at)
    lui $at, %hi(riders+0x14)
    sb $zero, %lo(riders+0x14)($at)
    lui $at, %hi(riders+0x16)
    li $t0, 0x5
    sb $t0, %lo(riders+0x16)($at)
    lui $at, %hi(riders+0x621)
    sb $zero, %lo(riders+0x621)($at)
    lui $at, %hi(riders+0x620)
    sb $zero, %lo(riders+0x620)($at)
    lui $at, %hi(riders+0x622)
    li $t1, 0x5
    sb $t1, %lo(riders+0x622)($at)
    lui $at, %hi(riders+0xC2D)
    sb $zero, %lo(riders+0xC2D)($at)
    lui $at, %hi(riders+0xC2C)
    sb $zero, %lo(riders+0xC2C)($at)
    lui $at, %hi(riders+0xC2E)
    li $t2, 0x5
    sb $t2, %lo(riders+0xC2E)($at)
    lui $t4, %hi(lesson_shown)
    lbu $t4, %lo(lesson_shown)($t4)
    lui $at, %hi(riders+0x1239)
    sb $zero, %lo(riders+0x1239)($at)
    lui $at, %hi(riders+0x1238)
    sll $t5, $t4, 2
    sb $zero, %lo(riders+0x1238)($at)
    lui $t6, %hi(lesson_runs)
    subu $t5, $t5, $t4
    lui $at, %hi(riders+0x123A)
    li $t3, 0x5
    sll $t5, $t5, 2
    addiu $t6, $t6, %lo(lesson_runs)
    sb $t3, %lo(riders+0x123A)($at)
    addu $v0, $t5, $t6
    lw $a0, 0x4($v0)
    lw $a1, 0x8($v0)
    jal FileLoadPacked
     li $a2, 0x2B
    jal CourseLoadFiles
     nop
    jal CourseLoadRiders
     nop
    jal CameraResetAll
     nop
    jal ViewsReset
     nop
    lui $at, %hi(draw_wait_length)
    jal RidersSetUp
     sb $zero, %lo(draw_wait_length)($at)
    li $t7, 0x1
    lui $at, %hi(player_count)
    jal PanelInit
     sb $t7, %lo(player_count)($at)
    li $t8, 0x4
    lui $at, %hi(player_count)
    sb $t8, %lo(player_count)($at)
    lui $at, %hi(D_800E10D4)
    lwc1 $f4, %lo(D_800E10D4)($at)       # 2.28571439f
    li $t9, 0x78
    li $t0, 0x140
    li $t1, 0x8C
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x50
    li $a3, 0x108
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(camera_shown)
    sb $s0, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    jal CourseMakeObjects
     sb $zero, %lo(draw_wait_length)($at)
    li $t2, 0xFF
    lui $at, %hi(screen_dark)
    sh $t2, %lo(screen_dark)($at)
    lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(scene_signal)
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    sw $s0, %lo(scene_signal)($at)
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x29
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x2A
    lui $at, %hi(menu_answer)
    lui $a0, %hi(ItemPageInit)
    sb $zero, %lo(menu_answer)($at)
    addiu $a0, $a0, %lo(ItemPageInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(CornerMarksInit)
    addiu $a0, $a0, %lo(CornerMarksInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(LessonShowFadeIn)
    addiu $a0, $a0, %lo(LessonShowFadeIn)
    jal TaskSetStep
     move $a1, $zero
    jal SongPlay
     li $a0, 0x7
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8003FB70 LessonShowFadeIn
# WHAT IT DOES: Fades the lesson's window in.
# HOW: Takes 16 off the fade each frame, goes on to LessonShowText when it falls below 0.
#   The race runs meanwhile.
# Entry: nothing. Exit: nothing.
.section .text.LessonShowFadeIn, "ax", @progbits
.globl LessonShowFadeIn
LessonShowFadeIn:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    bgez $t8, 1f
     lui $a0, %hi(LessonShowText)
    sh $zero, 0x0($v0)
    addiu $a0, $a0, %lo(LessonShowText)
    jal TaskSetStep
     move $a1, $zero
1:
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    lw $ra, 0x14($sp)
    li $t9, 0x80
    lui $at, %hi(first_view_fade)
    sh $t9, %lo(first_view_fade)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FBE8 LessonShowText
# WHAT IT DOES: Runs the lesson in its window until its text has been read.
# HOW: The text's object sets menu_answer; then the music fades and LessonShowOpen opens
#   the window.
# Entry: nothing. Exit: nothing.
.section .text.LessonShowText, "ax", @progbits
.globl LessonShowText
LessonShowText:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    lui $t6, %hi(menu_answer)
    lbu $t6, %lo(menu_answer)($t6)
    lui $t7, %hi(current_task)
    beq $t6, $zero, 1f
     li $a0, 0x20
    lw $t7, %lo(current_task)($t7)
    jal SongStop
     sw $zero, 0x18($t7)
    lui $a0, %hi(LessonShowOpen)
    addiu $a0, $a0, %lo(LessonShowOpen)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    li $t8, 0x80
    lui $at, %hi(first_view_fade)
    sh $t8, %lo(first_view_fade)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FC60 LessonShowOpen
# WHAT IT DOES: Opens the lesson's window to the full screen in 16 frames.
# HOW: Moves the view's middle, size and aspect in a straight line from the window's to
#   the screen's; at the end sets the screen's own, starts tune 15 and goes on to
#   LessonShowRun.
# Entry: nothing. Exit: nothing.
.section .text.LessonShowOpen, "ax", @progbits
.globl LessonShowOpen
LessonShowOpen:
    lui $t3, %hi(current_task)
    addiu $t3, $t3, %lo(current_task)
    lw $v1, 0x0($t3)
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    lw $t6, 0x18($v1)
    mtc1 $zero, $f16
    addiu $t7, $t6, 0x1
    sw $t7, 0x18($v1)
    lw $t8, 0x0($t3)
    move $a0, $zero
    lw $v0, 0x18($t8)
    li $a1, 0xA0
    sll $t0, $v0, 2
    subu $t0, $t0, $v0
    sll $t0, $t0, 3
    sll $a2, $v0, 2
    bgez $t0, 1f
     sra $t9, $t0, 4
    addiu $at, $t0, 0xF
    sra $t9, $at, 4
1:
    addu $a2, $a2, $v0
    sll $a2, $a2, 3
    sll $t1, $v0, 2
    subu $t1, $t1, $v0
    sll $t1, $t1, 2
    sll $t2, $v0, 2
    subu $t1, $t1, $v0
    subu $t2, $t2, $v0
    addiu $t0, $t9, 0x108
    sll $t1, $t1, 3
    sll $t2, $t2, 3
    addu $t2, $t2, $v0
    sll $t2, $t2, 2
    mtc1 $v0, $f4
    sll $t4, $t0, 16
    cvt.d.w $f6, $f4
    sra $t5, $t4, 16
    move $t0, $t5
    bgez $a2, 2f
     sra $t6, $a2, 4
    addiu $at, $a2, 0xF
    sra $t6, $at, 4
2:
    addiu $a2, $t6, 0x50
    sll $t7, $a2, 16
    sra $t8, $t7, 16
    move $a2, $t8
    bgez $t1, 3f
     sra $t9, $t1, 4
    addiu $at, $t1, 0xF
    sra $t9, $at, 4
3:
    addiu $t1, $t9, 0x78
    sll $t4, $t1, 16
    sra $t5, $t4, 16
    move $t1, $t5
    bgez $t2, 4f
     sra $t6, $t2, 4
    addiu $at, $t2, 0xF
    sra $t6, $at, 4
4:
    lui $at, %hi(D_800E10DC)
    lwc1 $f9, %lo(D_800E10D8)($at)       # -1.86309516f
    lwc1 $f8, %lo(D_800E10DC)($at)       # -1.32298476e-20f
    lui $at, 0x4030                      # 2.75f
    mul.d $f10, $f6, $f8
    mtc1 $at, $f17
    lui $at, %hi(D_800E10E4)
    lwc1 $f5, %lo(D_800E10E0)($at)       # 2.03571415f
    lwc1 $f4, %lo(D_800E10E4)($at)       # -6.34694932e-28f
    div.d $f18, $f10, $f16
    addiu $t2, $t6, 0x8C
    sll $t7, $t2, 16
    sra $t8, $t7, 16
    li $t9, 0x140
    sw $t9, 0x14($sp)
    sw $t8, 0x18($sp)
    sw $t1, 0x10($sp)
    andi $a3, $t0, 0xFFFF
    add.d $f6, $f18, $f4
    cvt.s.d $f0, $f6
    jal ViewOpen
     swc1 $f0, 0x1C($sp)
    lui $t4, %hi(current_task)
    lw $t4, %lo(current_task)($t4)
    li $at, 0x10
    lw $t5, 0x18($t4)
    nop
    bne $t5, $at, 5f
     nop
    jal SongPlay
     li $a0, 0xF
    lui $at, %hi(D_800E10E8)
    lwc1 $f8, %lo(D_800E10E8)($at)       # 1.33333337f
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
     swc1 $f8, 0x1C($sp)
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    lui $a0, %hi(LessonShowRun)
    addiu $a0, $a0, %lo(LessonShowRun)
    move $a1, $zero
    jal TaskSetStep
     sw $zero, 0x18($t9)
5:
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003FE54 LessonShowRun
# WHAT IT DOES: Shows the lesson's run full screen for its time.
# HOW: Counts frames up to the lesson's number in lesson_lengths, then fades the music and
#   goes on to LessonShowFadeOut.
# Entry: nothing. Exit: scene_signal is 0.
.section .text.LessonShowRun, "ax", @progbits
.globl LessonShowRun
LessonShowRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $at, %hi(scene_signal)
    jal RidersStep
     sw $zero, %lo(scene_signal)($at)
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    jal PanelStep
     nop
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    lui $t0, %hi(lesson_shown)
    lw $t6, 0x18($v0)
    lui $t2, %hi(lesson_lengths)
    addiu $t7, $t6, 0x1
    sw $t7, 0x18($v0)
    lbu $t0, %lo(lesson_shown)($t0)
    lw $t8, 0x0($v1)
    sll $t1, $t0, 1
    addu $t2, $t2, $t1
    lh $t2, %lo(lesson_lengths)($t2)
    lw $t9, 0x18($t8)
    lui $a0, %hi(LessonShowFadeOut)
    bne $t9, $t2, 1f
     addiu $a0, $a0, %lo(LessonShowFadeOut)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x40
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003FEF4 LessonShowFadeOut
# WHAT IT DOES: Fades the lesson's run out while it goes on.
# HOW: Adds 16 to the fade each frame; from 255 on asks for the screen to be given up
#   and goes on to LessonShowEnd. The fade is left above 255.
# Entry: nothing. Exit: nothing.
.section .text.LessonShowFadeOut, "ax", @progbits
.globl LessonShowFadeOut
LessonShowFadeOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    jal PanelStep
     nop
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    lui $a0, %hi(LessonShowEnd)
    addiu $t7, $t6, 0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    li $t9, 0x1
    slti $at, $t8, 0xFF
    bne $at, $zero, 1f
     addiu $a0, $a0, %lo(LessonShowEnd)
    lui $at, %hi(drawing_off)
    sb $t9, %lo(drawing_off)($at)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003FF78 LessonShowEnd
# WHAT IT DOES: Goes from a lesson's run back to the menu.
# HOW: Waits until frames_free is 2, gives the loaded files back and sets the menu up
#   again.
# Entry: nothing. Exit: nothing.
.section .text.LessonShowEnd, "ax", @progbits
.globl LessonShowEnd
LessonShowEnd:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    jal SoundsSilence
     nop
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    lui $a0, %hi(LessonMenuInit)
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a0, $a0, %lo(LessonMenuInit)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
