# The staged opening race: four riders on the first course, put back at set
# frames into states kept in the ROM, seen by one camera shot after another.

.set noreorder
.set noat
.set nomacro

# @routine 8003ED00 DemoSceneInit
# WHAT IT DOES: Sets the opening scene up.
# HOW: Course 0 with riders 0 to 3 on recorded inputs, one view, everything a
#   race needs loaded; then DemoSceneWait.
# Entry: nothing. Exit: the race's globals are set, the screen is dark.
.section .text.DemoSceneInit, "ax", @progbits
.globl DemoSceneInit
DemoSceneInit:
    lui $at, %hi(course)
    sh $zero, %lo(course)($at)
    lui $at, %hi(race_paused)
    sb $zero, %lo(race_paused)($at)
    lui $at, %hi(replay_on)
    sb $zero, %lo(replay_on)($at)
    lui $at, %hi(result_kind)
    sb $zero, %lo(result_kind)($at)
    li $a1, 0x1
    lui $at, %hi(opening_scene_on)
    sb $a1, %lo(opening_scene_on)($at)
    li $a2, 0x4
    lui $at, %hi(player_count)
    sb $a2, %lo(player_count)($at)
    lui $at, %hi(menu_mode)
    sb $zero, %lo(menu_mode)($at)
    lui $at, %hi(lesson_tried)
    sb $zero, %lo(lesson_tried)($at)
    lui $at, %hi(lesson_shown)
    lui $v0, %hi(riders)
    sb $zero, %lo(lesson_shown)($at)
    addiu $v0, $v0, %lo(riders)
    li $v1, 0x6
    li $a0, 0x1
    li $a3, 0x2
    li $t0, 0x3
    sb $zero, 0x4($v0)
    sb $zero, 0x610($v0)
    sb $zero, 0xC1C($v0)
    sb $zero, 0x1228($v0)
    sb $zero, 0x10($v0)
    sb $a1, 0x61C($v0)
    sb $a3, 0xC28($v0)
    sb $t0, 0x1234($v0)
    sb $v1, 0x11($v0)
    sb $v1, 0x61D($v0)
    sb $v1, 0xC29($v0)
    sb $v1, 0x1235($v0)
    sb $a1, 0x12($v0)
    sb $a3, 0x61E($v0)
    sb $t0, 0xC2A($v0)
    sb $a2, 0x1236($v0)
    sb $a0, 0x13($v0)
    sb $a0, 0x61F($v0)
    sb $a0, 0xC2B($v0)
    sb $a0, 0x1237($v0)
    lui $at, %hi(rider_count)
    li $t6, 0x4
    sb $t6, %lo(rider_count)($at)
    lui $at, %hi(lap_count)
    li $t7, 0x2
    addiu $sp, $sp, -0x28
    sh $t7, %lo(lap_count)($at)
    sw $ra, 0x24($sp)
    lui $at, %hi(lift_turn_next)
    li $t8, 0x64
    jal ObjectListInit
     sh $t8, %lo(lift_turn_next)($at)
    lui $at, %hi(riders+0x15)
    sb $zero, %lo(riders+0x15)($at)
    lui $at, %hi(riders+0x14)
    sb $zero, %lo(riders+0x14)($at)
    lui $at, %hi(riders+0x16)
    li $t9, 0x5
    sb $t9, %lo(riders+0x16)($at)
    lui $at, %hi(riders+0x621)
    sb $zero, %lo(riders+0x621)($at)
    lui $at, %hi(riders+0x620)
    sb $zero, %lo(riders+0x620)($at)
    lui $at, %hi(riders+0x622)
    li $t2, 0x5
    sb $t2, %lo(riders+0x622)($at)
    lui $at, %hi(riders+0xC2D)
    sb $zero, %lo(riders+0xC2D)($at)
    lui $at, %hi(riders+0xC2C)
    sb $zero, %lo(riders+0xC2C)($at)
    lui $at, %hi(riders+0xC2E)
    li $t3, 0x5
    sb $t3, %lo(riders+0xC2E)($at)
    lui $at, %hi(riders+0x1239)
    sb $zero, %lo(riders+0x1239)($at)
    lui $at, %hi(riders+0x1238)
    sb $zero, %lo(riders+0x1238)($at)
    lui $v0, %hi(riders)
    lui $at, %hi(riders+0x123A)
    li $t4, 0x5
    addiu $v0, $v0, %lo(riders)
    sb $t4, %lo(riders+0x123A)($at)
    lb $t5, 0x16($v0)
    li $at, 0x5
    bne $t5, $at, 1f
     lui $a0, 0x25                        # 0x00250000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x2420
    addiu $a0, $a0, -0x3720
    jal FileLoadPacked
     li $a2, 0x2B
1:
    jal CourseLoadFiles
     nop
    jal CourseLoadRiders
     nop
    lui $at, %hi(scene_signal)
    jal CameraResetAll
     sw $zero, %lo(scene_signal)($at)
    jal ViewsReset
     nop
    lui $at, %hi(D_800E10C0)
    lwc1 $f4, %lo(D_800E10C0)($at)       # 1.33333337f
    li $t6, 0xB0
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
    li $t9, 0x1
    lui $at, %hi(camera_shown)
    sb $t9, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    jal RidersSetUp
     sb $zero, %lo(draw_wait_length)($at)
    jal PanelInit
     nop
    jal CourseMakeObjects
     nop
    lui $a0, %hi(DemoSceneWait)
    addiu $a0, $a0, %lo(DemoSceneWait)
    jal TaskSetStep
     move $a1, $zero
    li $t2, 0xFF
    lui $at, %hi(screen_dark)
    sh $t2, %lo(screen_dark)($at)
    lui $v0, %hi(current_task)
    lui $at, %hi(rumble_on)
    addiu $v0, $v0, %lo(current_task)
    sb $zero, %lo(rumble_on)($at)
    lw $t4, 0x0($v0)
    li $t3, 0x4A1
    sw $t3, 0x18($t4)
    lw $t5, 0x0($v0)
    li $t7, 0x14
    sw $zero, 0x1C($t5)
    lw $t6, 0x0($v0)
    lui $at, %hi(scene_fade_step)
    sw $zero, 0x20($t6)
    lw $t8, 0x0($v0)
    nop
    sw $t7, 0x24($t8)
    lw $ra, 0x24($sp)
    sb $zero, %lo(scene_fade_step)($at)
    lui $at, %hi(scene_view_height)
    sb $zero, %lo(scene_view_height)($at)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003EF7C DemoSceneWait
# WHAT IT DOES: Waits 20 frames, then starts the opening scene and its music.
# HOW: Counts the task's last word down, which leaves it at 0 for the shots;
#   closes the view to no height, clears the fade and starts tune 0.
# Entry: nothing. Exit: nothing.
.section .text.DemoSceneWait, "ax", @progbits
.globl DemoSceneWait
DemoSceneWait:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    lw $t6, 0x24($v0)
    move $a0, $zero
    addiu $t7, $t6, -0x1
    sw $t7, 0x24($v0)
    lw $t8, 0x0($v1)
    li $a1, 0xA0
    lw $t9, 0x24($t8)
    li $a2, 0x78
    bne $t9, $zero, 1f
     li $a3, 0x120
    lui $at, %hi(D_800E10C4)
    lwc1 $f4, %lo(D_800E10C4)($at)       # 1.33333337f
    li $t0, 0x140
    li $t1, 0xF0
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $zero, 0x10($sp)
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(screen_dark)
    sh $zero, %lo(screen_dark)($at)
    jal SongPlay
     move $a0, $zero
    lui $a0, %hi(DemoSceneRun)
    addiu $a0, $a0, %lo(DemoSceneRun)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003F00C DemoSceneRun
# WHAT IT DOES: One frame of the opening scene.
# HOW: Opens the view by 16 lines a frame up to OPEN_HEIGHT. When a frame of
#   scene_snapshot_frames comes, copies the four riders' whole records out of the ROM, so
#   the scene never drifts; when one of scene_shot_frames comes, cuts to the next shot
#   and holds the riders for that frame. Fades out on START or for the last 64
#   frames; once dark it goes on to DemoSceneEnd.
# Entry: nothing. Exit: screen_dark is the fade, 255 dark.
.section .text.DemoSceneRun, "ax", @progbits
.globl DemoSceneRun
DemoSceneRun:
    addiu $sp, $sp, -0x38
    lui $v1, %hi(scene_view_height)
    addiu $v1, $v1, %lo(scene_view_height)
    lui $t6, %hi(race_paused)
    lui $at, %hi(D_800E10C8)
    lbu $t6, %lo(race_paused)($t6)
    lwc1 $f4, %lo(D_800E10C8)($at)       # 1.33333337f
    lbu $t7, 0x0($v1)
    sw $ra, 0x24($sp)
    li $t8, 0x140
    li $t9, 0xF0
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    sw $t6, 0x28($sp)
    swc1 $f4, 0x1C($sp)
    jal ViewOpen
     sw $t7, 0x10($sp)
    lui $v1, %hi(scene_view_height)
    addiu $v1, $v1, %lo(scene_view_height)
    lbu $v0, 0x0($v1)
    li $a0, 0xB0
    beq $a0, $v0, 1f
     addiu $t1, $v0, 0x10
    andi $t2, $t1, 0xFF
    bne $a0, $t2, 1f
     sb $t1, 0x0($v1)
    lui $a0, %hi(StartPromptUpdate)
    addiu $a0, $a0, %lo(StartPromptUpdate)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
1:
    lui $t0, %hi(current_task)
    addiu $t0, $t0, %lo(current_task)
    lw $v0, 0x0($t0)
    lui $t5, %hi(scene_snapshot_frames)
    lw $t3, 0x20($v0)
    lw $v1, 0x1C($v0)
    sll $t4, $t3, 1
    addu $t5, $t5, $t4
    lh $t5, %lo(scene_snapshot_frames)($t5)
    nop
    bne $v1, $t5, 6f
     lui $a1, %hi(scene_snapshots)
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    addiu $a1, $a1, %lo(scene_snapshots)
    move $v0, $zero
2:
    lw $t6, 0x0($t0)
    addu $t3, $v1, $v0
    lw $t7, 0x20($t6)
    nop
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t9, $a1, $t8
    addu $t1, $t9, $v0
    lbu $t2, 0x0($t1)
    addiu $v0, $v0, 0x1
    sltiu $at, $v0, 0x60C
    bne $at, $zero, 2b
     sb $t2, 0x0($t3)
    lui $v1, %hi(riders+0x60C)
    addiu $v1, $v1, %lo(riders+0x60C)
    move $v0, $zero
3:
    lw $t4, 0x0($t0)
    addu $t1, $v1, $v0
    lw $t5, 0x20($t4)
    nop
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t7, $a1, $t6
    addu $t8, $t7, $v0
    lbu $t9, 0x60C0($t8)
    addiu $v0, $v0, 0x1
    sltiu $at, $v0, 0x60C
    bne $at, $zero, 3b
     sb $t9, 0x0($t1)
    lui $v1, %hi(riders+0xC18)
    addiu $v1, $v1, %lo(riders+0xC18)
    move $v0, $zero
    ori $a0, $zero, 0x8000
4:
    lw $t2, 0x0($t0)
    addu $t9, $v1, $v0
    lw $t3, 0x20($t2)
    nop
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addu $t5, $a1, $t4
    addu $t6, $t5, $v0
    addu $t7, $t6, $a0
    lbu $t8, 0x4180($t7)
    addiu $v0, $v0, 0x1
    sltiu $at, $v0, 0x60C
    bne $at, $zero, 4b
     sb $t8, 0x0($t9)
    lui $a2, %hi(riders+0x1224)
    addiu $a2, $a2, %lo(riders+0x1224)
    move $v0, $zero
    li $a3, 0x60C
    lui $a0, 0x1                         # 0x00010000
5:
    lw $t1, 0x0($t0)
    lw $t8, 0x0($t0)
    lw $t2, 0x20($t1)
    addu $v1, $a2, $v0
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addu $t4, $a1, $t3
    addu $t5, $t4, $v0
    addu $t6, $t5, $a0
    lbu $t7, 0x2240($t6)
    lw $t6, 0x0($t0)
    sb $t7, 0x0($v1)
    lw $t9, 0x20($t8)
    nop
    sll $t1, $t9, 2
    subu $t1, $t1, $t9
    sll $t1, $t1, 5
    addu $t1, $t1, $t9
    sll $t1, $t1, 2
    subu $t1, $t1, $t9
    sll $t1, $t1, 2
    addu $t2, $a1, $t1
    addu $t3, $t2, $v0
    addu $t4, $t3, $a0
    lbu $t5, 0x2241($t4)
    lw $t4, 0x0($t0)
    sb $t5, 0x1($v1)
    lw $t7, 0x20($t6)
    nop
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t9, $a1, $t8
    addu $t1, $t9, $v0
    addu $t2, $t1, $a0
    lbu $t3, 0x2242($t2)
    nop
    sb $t3, 0x2($v1)
    lw $t5, 0x20($t4)
    nop
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t7, $a1, $t6
    addu $t8, $t7, $v0
    addu $t9, $t8, $a0
    lbu $t1, 0x2243($t9)
    addiu $v0, $v0, 0x4
    bne $v0, $a3, 5b
     sb $t1, 0x3($v1)
    lw $v0, 0x0($t0)
    nop
    lw $t2, 0x20($v0)
    nop
    addiu $t3, $t2, 0x1
    sw $t3, 0x20($v0)
    lw $v0, 0x0($t0)
    nop
    lw $v1, 0x1C($v0)
    nop
6:
    lw $a2, 0x24($v0)
    lui $t5, %hi(scene_shot_frames)
    sll $t4, $a2, 1
    addu $t5, $t5, $t4
    lh $t5, %lo(scene_shot_frames)($t5)
    nop
    bne $v1, $t5, 7f
     lui $a1, %hi(scene_shots)
    addu $a1, $a1, $a2
    lbu $a1, %lo(scene_shots)($a1)
    jal CameraSetMode
     move $a0, $zero
    lui $t0, %hi(current_task)
    addiu $t0, $t0, %lo(current_task)
    lw $v0, 0x0($t0)
    li $t8, 0x1
    lw $t6, 0x24($v0)
    lui $at, %hi(race_paused)
    addiu $t7, $t6, 0x1
    sw $t7, 0x24($v0)
    sb $t8, %lo(race_paused)($at)
7:
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    lw $t9, 0x28($sp)
    lui $at, %hi(race_paused)
    jal CameraRunAll
     sb $t9, %lo(race_paused)($at)
    lui $t0, %hi(current_task)
    addiu $t0, $t0, %lo(current_task)
    lw $v0, 0x0($t0)
    lui $t4, %hi(buttons_pressed)
    lw $t1, 0x1C($v0)
    nop
    addiu $t2, $t1, 0x1
    sw $t2, 0x1C($v0)
    lw $v0, 0x0($t0)
    nop
    lw $v1, 0x18($v0)
    nop
    beq $v1, $zero, 8f
     addiu $t3, $v1, -0x1
    sw $t3, 0x18($v0)
8:
    lw $t4, %lo(buttons_pressed)($t4)
    lui $v1, %hi(scene_fade_step)
    andi $t5, $t4, 0x1000
    beq $t5, $zero, 10f
     addiu $v1, $v1, %lo(scene_fade_step)
    lbu $t6, 0x0($v1)
    li $t7, 0x10
    bne $t6, $zero, 9f
     nop
    sb $t7, 0x0($v1)
9:
    jal SongStop
     li $a0, 0x20
    lui $t0, %hi(current_task)
    addiu $t0, $t0, %lo(current_task)
10:
    lw $t8, 0x0($t0)
    lui $v1, %hi(scene_fade_step)
    lw $t9, 0x18($t8)
    addiu $v1, $v1, %lo(scene_fade_step)
    slti $at, $t9, 0x41
    beq $at, $zero, 12f
     nop
    lbu $t1, 0x0($v1)
    li $t2, 0x4
    bne $t1, $zero, 11f
     nop
    sb $t2, 0x0($v1)
11:
    jal SongStop
     li $a0, 0x82
    lui $v1, %hi(scene_fade_step)
    addiu $v1, $v1, %lo(scene_fade_step)
12:
    lbu $v0, 0x0($v1)
    lui $v1, %hi(screen_dark)
    beq $v0, $zero, 13f
     addiu $v1, $v1, %lo(screen_dark)
    li $t3, 0x1
    lui $at, %hi(screen_fades_white)
    sb $t3, %lo(screen_fades_white)($at)
    lh $t4, 0x0($v1)
    nop
    addu $t5, $t4, $v0
    sh $t5, 0x0($v1)
13:
    lui $v1, %hi(screen_dark)
    addiu $v1, $v1, %lo(screen_dark)
    lh $t6, 0x0($v1)
    li $t7, 0xFF
    slti $at, $t6, 0xFF
    bne $at, $zero, 14f
     li $t8, 0x1
    sh $t7, 0x0($v1)
    lui $at, %hi(drawing_off)
    lui $a0, %hi(DemoSceneEnd)
    sb $t8, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(DemoSceneEnd)
    jal TaskSetStep
     move $a1, $zero
14:
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @routine 8003F4B4 DemoSceneEnd
# WHAT IT DOES: Ends the opening scene.
# HOW: Waits until frames_free is 2, gives the loaded files back, wakes the task
#   that waits for this one and ends.
# Entry: nothing. Exit: scene_signal is 0.
.section .text.DemoSceneEnd, "ax", @progbits
.globl DemoSceneEnd
DemoSceneEnd:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(replay_on)
    jal DataSlotsFreeScene
     sb $zero, %lo(replay_on)($at)
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    jal SoundsSilence
     sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    jal TaskResume
     li $a0, 0x3
    jal TaskEnd
     li $a0, 0x4
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
