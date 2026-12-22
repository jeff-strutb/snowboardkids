# The scene that shows a new level has been opened, after a race that brought
# the last first place needed for it. Without one it is passed over.

.set noreorder
.set noat
.set nomacro

# @routine 8003DFD0 LevelSceneStart
# WHAT IT DOES: Opens the next level when its first places are won, and sets up
#   the scene that shows it.
# HOW: Only for one player in the battle mode. Level 1 takes a first place on
#   courses 0 to 4 and 9, level 2 on course 5, level 3 on course 6. When no
#   level opens the task that waits is let go on and this one ends at once.
#   Otherwise the scene's files are loaded, three views are set up, and the
#   objects made: the rider played and the four who stand by.
# Entry: nothing. Exit: the level, last_course_won when it is the last; the screen is
#   dark.
.section .text.LevelSceneStart, "ax", @progbits
.globl LevelSceneStart
LevelSceneStart:
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    addiu $sp, $sp, -0x38
    sw $ra, 0x24($sp)
    bne $t6, $zero, 8f
     move $a3, $zero
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    li $a0, 0x1
    bne $a0, $t7, 8f
     lui $a2, %hi(save_records)
    addiu $a2, $a2, %lo(save_records)
    lbu $v0, 0x4C($a2)
    li $at, 0x2
    bne $v0, $at, 1f
     nop
    lbu $t8, 0x3A($a2)
    li $t9, 0x3
    bne $a0, $t8, 1f
     li $t0, 0x1
    sb $t9, 0x4C($a2)
    lui $at, %hi(last_course_won)
    sb $t0, %lo(last_course_won)($at)
    lbu $v0, 0x4C($a2)
    li $a3, 0x3
1:
    bne $a0, $v0, 2f
     nop
    lbu $t1, 0x39($a2)
    li $t2, 0x2
    bne $a0, $t1, 2f
     nop
    li $a3, 0x2
    sb $t2, 0x4C($a2)
    andi $v0, $t2, 0xFF
2:
    bne $v0, $zero, 8f
     nop
    lbu $t3, 0x3D($a2)
    lui $t4, %hi(best_places)
    bne $a0, $t3, 8f
     addu $v0, $a2, $a0
    lbu $t4, %lo(best_places)($t4)
    move $v1, $a0
    beq $a0, $t4, 3f
     li $t9, 0x1
    move $v1, $zero
3:
    lbu $t5, 0x34($v0)
    nop
    beq $a0, $t5, 4f
     nop
    move $v1, $zero
4:
    lbu $t6, 0x35($v0)
    nop
    beq $a0, $t6, 5f
     nop
    move $v1, $zero
5:
    lbu $t7, 0x36($v0)
    nop
    beq $a0, $t7, 6f
     nop
    move $v1, $zero
6:
    lbu $t8, 0x37($v0)
    nop
    beq $a0, $t8, 7f
     nop
    move $v1, $zero
7:
    beq $v1, $zero, 8f
     nop
    li $a3, 0x1
    sb $t9, 0x4C($a2)
8:
    bne $a3, $zero, 9f
     nop
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
    b 10f
     lw $ra, 0x24($sp)
9:
    jal FigureLoadOtherMotions
     sw $a3, 0x2C($sp)
    lui $a0, 0x5E                        # 0x005E0000
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, -0x4630
    addiu $a0, $a0, -0x50D0
    jal FileLoadPacked
     li $a2, 0x2A
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, 0x19C0
    addiu $a0, $a0, 0xF70
    jal FileLoadPacked
     li $a2, 0x22
    lui $a0, 0x14                        # 0x00140000
    lui $a1, 0x14                        # 0x00140000
    addiu $a1, $a1, 0x67B0
    addiu $a0, $a0, 0x5380
    jal FileLoad
     li $a2, 0x8
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x1CA0
    addiu $a0, $a0, -0x3130
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x14                        # 0x00140000
    lui $a1, 0x14                        # 0x00140000
    addiu $a1, $a1, 0x5380
    addiu $a0, $a0, -0xC50
    jal FileLoad
     li $a2, 0xE
    lui $a0, 0x1D                        # 0x001D0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x7D50
    addiu $a0, $a0, 0x3070
    jal FileLoadPacked
     li $a2, 0x12
    jal ObjectListInit
     li $a0, 0x2
    jal CameraResetAll
     nop
    move $a0, $zero
    jal CameraForceMode
     li $a1, 0x1D
    li $a0, 0x1
    jal CameraForceMode
     li $a1, 0x1D
    li $a0, 0x2
    jal CameraForceMode
     li $a1, 0x1D
    jal ViewsReset
     nop
    lui $at, %hi(D_800E1090)
    lwc1 $f4, %lo(D_800E1090)($at)       # 1.33333337f
    li $t0, 0xC0
    li $t1, 0x140
    li $t2, 0xF0
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(D_800E1094)
    lwc1 $f6, %lo(D_800E1094)($at)       # 1.33333337f
    li $t3, 0xC0
    li $t4, 0x140
    li $t5, 0xF0
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    li $a0, 0x1
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f6, 0x1C($sp)
    lui $at, %hi(D_800E1098)
    lwc1 $f8, %lo(D_800E1098)($at)       # 1.33333337f
    li $t6, 0xC0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f8, 0x1C($sp)
    jal ViewMark
     li $a0, 0x2
    lui $t1, %hi(current_task)
    lw $t1, %lo(current_task)($t1)
    li $t9, 0xFF
    lui $at, %hi(screen_dark)
    sh $t9, %lo(screen_dark)($at)
    li $t0, 0x5
    sw $t0, 0x18($t1)
    lw $a3, 0x2C($sp)
    lui $a0, %hi(RewardSceneryInit)
    addiu $a3, $a3, -0x1
    sw $a3, 0x28($sp)
    addiu $a0, $a0, %lo(RewardSceneryInit)
    move $a1, $zero
    jal ObjectMakeWithArg
     li $a2, 0x64
    lui $a0, %hi(RewardTitleInit)
    addiu $a0, $a0, %lo(RewardTitleInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(RewardLineInit)
    lw $a3, 0x28($sp)
    addiu $a0, $a0, %lo(RewardLineInit)
    move $a1, $zero
    jal ObjectMakeWithArg
     li $a2, 0x64
    lui $a3, %hi(riders+0x10)
    lbu $a3, %lo(riders+0x10)($a3)
    lui $a0, %hi(RewardFrontRiderInit)
    addiu $a0, $a0, %lo(RewardFrontRiderInit)
    move $a1, $zero
    jal ObjectMakeWithArg
     li $a2, 0x64
    lui $t2, %hi(riders+0x10)
    lbu $t2, %lo(riders+0x10)($t2)
    lui $a1, %hi(level_scene_company)
    sll $t3, $t2, 2
    addu $a1, $a1, $t3
    lbu $a1, %lo(level_scene_company)($a1)
    jal RewardRowRiderMake
     li $a0, 0x1
    lui $t4, %hi(riders+0x10)
    lbu $t4, %lo(riders+0x10)($t4)
    lui $a1, %hi(level_scene_company+0x1)
    sll $t5, $t4, 2
    addu $a1, $a1, $t5
    lbu $a1, %lo(level_scene_company+0x1)($a1)
    jal RewardRowRiderMake
     li $a0, 0x2
    lui $t6, %hi(riders+0x10)
    lbu $t6, %lo(riders+0x10)($t6)
    lui $a1, %hi(level_scene_company+0x2)
    sll $t7, $t6, 2
    addu $a1, $a1, $t7
    lbu $a1, %lo(level_scene_company+0x2)($a1)
    jal RewardRowRiderMake
     li $a0, 0x3
    lui $t8, %hi(riders+0x10)
    lbu $t8, %lo(riders+0x10)($t8)
    lui $a1, %hi(level_scene_company+0x3)
    sll $t9, $t8, 2
    addu $a1, $a1, $t9
    lbu $a1, %lo(level_scene_company+0x3)($a1)
    jal RewardRowRiderMake
     li $a0, 0x4
    lui $a0, %hi(LevelSceneDark)
    addiu $a0, $a0, %lo(LevelSceneDark)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x24($sp)
10:
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @routine 8003E3AC LevelSceneDark
# WHAT IT DOES: The first frames of the scene, still dark, up to the start of
#   its tune.
# HOW: Counts the timer down, then sets it to 300 for the next routine. The
#   objects are run and all three views drawn.
# Entry: nothing. Exit: nothing.
.section .text.LevelSceneDark, "ax", @progbits
.globl LevelSceneDark
LevelSceneDark:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $t6, 0x18($v0)
    nop
    addiu $t7, $t6, -0x1
    sw $t7, 0x18($v0)
    lw $t8, 0x0($v1)
    nop
    lw $t9, 0x18($t8)
    nop
    bne $t9, $zero, 1f
     nop
    jal SongPlay
     li $a0, 0x4
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t1, 0x0($v1)
    li $t0, 0x12C
    lui $a0, %hi(LevelSceneShow)
    addiu $a0, $a0, %lo(LevelSceneShow)
    move $a1, $zero
    jal TaskSetStep
     sw $t0, 0x18($t1)
1:
    lui $a0, %hi(MenuSnowInit)
    addiu $a0, $a0, %lo(MenuSnowInit)
    li $a1, 0x5
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    jal CameraRunOne
     move $a0, $zero
    jal CameraRunOne
     li $a0, 0x1
    jal CameraRunOne
     li $a0, 0x2
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003E45C LevelSceneShow
# WHAT IT DOES: Shows the scene.
# HOW: Brightens by 8 a frame. After 300 frames the tune is faded out. Only two
#   of the views are drawn.
# Entry: nothing. Exit: screen_dark is how dark the screen is.
.section .text.LevelSceneShow, "ax", @progbits
.globl LevelSceneShow
LevelSceneShow:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x8
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    bgez $t8, 1f
     lui $v1, %hi(current_task)
    sh $zero, 0x0($v0)
1:
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    nop
    lw $t9, 0x18($v0)
    nop
    addiu $t0, $t9, -0x1
    sw $t0, 0x18($v0)
    lw $t1, 0x0($v1)
    nop
    lw $t2, 0x18($t1)
    nop
    bne $t2, $zero, 2f
     nop
    jal SongStop
     li $a0, 0x7E
    lui $a0, %hi(LevelSceneDarken)
    addiu $a0, $a0, %lo(LevelSceneDarken)
    jal TaskSetStep
     move $a1, $zero
2:
    lui $a0, %hi(MenuSnowInit)
    addiu $a0, $a0, %lo(MenuSnowInit)
    li $a1, 0x5
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    jal CameraRunOne
     move $a0, $zero
    jal CameraRunOne
     li $a0, 0x1
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003E514 LevelSceneDarken
# WHAT IT DOES: Darkens the scene at its end.
# HOW: By 4 a frame; once dark, drawing is stopped. The largest darkness is
#   then put in the task's timer, not in the darkness, which goes a point past
#   it: a slip of the original.
# Entry: nothing. Exit: screen_dark is how dark the screen is, drawing_off is 1
#   at the end.
.section .text.LevelSceneDarken, "ax", @progbits
.globl LevelSceneDarken
LevelSceneDarken:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, 0x4
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    slti $at, $t8, 0xFF
    bne $at, $zero, 1f
     li $t9, 0xFF
    lui $t0, %hi(current_task)
    lw $t0, %lo(current_task)($t0)
    li $t1, 0x1
    lui $at, %hi(drawing_off)
    lui $a0, %hi(LevelSceneEnd)
    sw $t9, 0x18($t0)
    sb $t1, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(LevelSceneEnd)
    jal TaskSetStep
     move $a1, $zero
1:
    lui $a0, %hi(MenuSnowInit)
    addiu $a0, $a0, %lo(MenuSnowInit)
    li $a1, 0x5
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    jal CameraRunOne
     move $a0, $zero
    jal CameraRunOne
     li $a0, 0x1
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003E5A8 LevelSceneEnd
# WHAT IT DOES: Clears the scene away and goes back.
# HOW: Waits until both frames are free, so that nothing drawn is still in use;
#   then the task that waits is let go on and this one ends.
# Entry: nothing. Exit: drawing is allowed again.
.section .text.LevelSceneEnd, "ax", @progbits
.globl LevelSceneEnd
LevelSceneEnd:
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
    sb $zero, %lo(draw_wait_length)($at)
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
