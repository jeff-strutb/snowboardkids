# Where a race ends and what every frame of one does.

.set noreorder
.set noat
.set nomacro

# @routine 80077B34 RaceEnd
# WHAT IT DOES: Ends a race once the last picture is drawn, and goes on: the
#   same race again, or the screen that follows.
# HOW: Asks for the drawing to stop and does nothing until it has. Then it
#   frees the race's memory, silences the sounds and stops the motors.
# Entry: nothing. Exit: nothing.
.section .text.RaceEnd, "ax", @progbits
.globl RaceEnd
RaceEnd:
    li $t6, 0x1
    lui $at, %hi(drawing_off)
    lui $t7, %hi(frames_free)
    lbu $t7, %lo(frames_free)($t7)
    sb $t6, %lo(drawing_off)($at)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t7, $at, 5f
     sw $ra, 0x14($sp)
    lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(replay_on)
    jal MemoryNothing
     sb $zero, %lo(replay_on)($at)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    jal SoundsSilence
     sb $zero, %lo(draw_wait_length)($at)
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    lui $at, %hi(scene_signal)
    lui $t8, %hi(pause_choice)
    lbu $t8, %lo(pause_choice)($t8)
    sw $zero, %lo(scene_signal)($at)
    li $at, 0x2
    bne $t8, $at, 1f
     lui $t9, %hi(player_count)
    lui $a0, %hi(RaceInit)
    addiu $a0, $a0, %lo(RaceInit)
    jal TaskSetStep
     move $a1, $zero
    b 4f
     nop
1:
    lbu $t9, %lo(player_count)($t9)
    li $v0, 0x1
    bne $v0, $t9, 3f
     lui $a0, %hi(MenuFlowAfterGroupRace)
    lui $t0, %hi(menu_mode)
    lbu $t0, %lo(menu_mode)($t0)
    lui $a0, %hi(MenuFlowAfterOwnRace)
    bne $v0, $t0, 2f
     addiu $a0, $a0, %lo(MenuFlowAfterOwnRace)
    lui $a0, %hi(MenuFlowSkill)
    addiu $a0, $a0, %lo(MenuFlowSkill)
    jal TaskSetStep
     move $a1, $zero
    b 4f
     nop
2:
    jal TaskSetStep
     move $a1, $zero
    b 4f
     nop
3:
    addiu $a0, $a0, %lo(MenuFlowAfterGroupRace)
    jal TaskSetStep
     move $a1, $zero
4:
    jal SongStop
     move $a0, $zero
5:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80077C4C RaceFrame
# WHAT IT DOES: Runs one frame of a race.
# HOW: The objects of priority 99 and up go before the riders, the rest after;
#   then the cameras, and last PanelStep.
# Entry: nothing. Exit: nothing.
.section .text.RaceFrame, "ax", @progbits
.globl RaceFrame
RaceFrame:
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
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80077C94 RaceFrameOutside
# WHAT IT DOES: Runs one frame around a race, before its start or after its
#   goal.
# HOW: As RaceFrame without PanelStep.
# Entry: nothing. Exit: nothing.
.section .text.RaceFrameOutside, "ax", @progbits
.globl RaceFrameOutside
RaceFrameOutside:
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
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80077CD4 ReplayFrame
# WHAT IT DOES: Runs one frame of the replay.
# HOW: The same again.
# Entry: nothing. Exit: nothing.
.section .text.ReplayFrame, "ax", @progbits
.globl ReplayFrame
ReplayFrame:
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
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80077D14 RaceIsOver
# WHAT IT DOES: Whether the race is over for the players.
# HOW: All of them must have the goal's bit; in a skill game only the first one
#   is looked at.
# Entry: nothing. Exit: 1 and bit 1 of scene_signal set, or 0.
.section .text.RaceIsOver, "ax", @progbits
.globl RaceIsOver
RaceIsOver:
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $v1, %hi(player_count)
    lui $t7, %hi(riders+0x2FC)
    lw $t7, %lo(riders+0x2FC)($t7)
    nop
    andi $t8, $t7, 0x40
    bne $t8, $zero, 4f
     nop
    jr $ra
     move $v0, $zero
1:
    lbu $v1, %lo(player_count)($v1)
    move $v0, $zero
    blez $v1, 4f
     lui $a0, %hi(riders)
    addiu $a0, $a0, %lo(riders)
2:
    lw $t9, 0x2FC($a0)
    addiu $v0, $v0, 0x1
    andi $t0, $t9, 0x40
    bne $t0, $zero, 3f
     slt $at, $v0, $v1
    jr $ra
     move $v0, $zero
3:
    bne $at, $zero, 2b
     addiu $a0, $a0, 0x60C
4:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t1, 0x0($v1)
    li $v0, 0x1
    ori $t2, $t1, 0x2
    sw $t2, 0x0($v1)
    jr $ra
     nop
