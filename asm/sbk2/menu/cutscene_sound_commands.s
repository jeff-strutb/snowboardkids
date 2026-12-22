# A cutscene's commands for sounds.

.set noreorder
.set noat
.set nomacro

# @routine 860B20D0 CutsceneSoundTry
# WHAT IT DOES: Plays a sound with A on the fourth controller and stops it with B, for whoever made the scenes. Nothing is known to reach it.
# HOW: Looks at the buttons just pressed.
# Entry: the sound. Exit: nothing.
.section .text.CutsceneSoundTry, "ax", @progbits
.globl CutsceneSoundTry
CutsceneSoundTry:
    lui $v1, %hi(pads_pressed+0xC)
    lw $v1, %lo(pads_pressed+0xC)($v1)
    addiu $sp, $sp, -0x18
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    jal CutsceneSoundPreview
     nop
    j 2f
     nop
1:
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 2f
     nop
    jal CutsceneSoundStop
     nop
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B2118 CutsceneSePlaySetup
# WHAT IT DOES: Readies a new SE PLAY event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSePlaySetup, "ax", @progbits
.globl CutsceneSePlaySetup
CutsceneSePlaySetup:
    jr $ra
     nop

# @routine 860B2120 CutsceneSePlayEdit
# WHAT IT DOES: Would let a cutscene's editor change a SE PLAY event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSePlayEdit, "ax", @progbits
.globl CutsceneSePlayEdit
CutsceneSePlayEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2128 CutsceneSePlayStart
# WHAT IT DOES: Plays a sound, once or several times.
# HOW: Once at once; for more a task repeats it.
# Entry: the event. Exit: nothing.
.section .text.CutsceneSePlayStart, "ax", @progbits
.globl CutsceneSePlayStart
CutsceneSePlayStart:
    addiu $sp, $sp, -0x20
    addu $v1, $a0, $zero
    sw $ra, 0x18($sp)
    lh $a3, 0x4($v1)
    li $v0, 0x1
    bne $a3, $v0, 1f
     nop
    lh $a0, 0x0($v1)
    lh $a1, 0x2($v1)
    lh $a2, 0xA($v1)
    jal CutsceneSoundPlay
     lh $a3, 0x8($v1)
    j 2f
     nop
1:
    lh $v0, 0x8($v1)
    lh $a0, 0x0($v1)
    lh $a1, 0x2($v1)
    lh $a2, 0xA($v1)
    sw $v0, 0x10($sp)
    lh $v0, 0x6($v1)
    jal RepeatedSoundMake
     sw $v0, 0x14($sp)
2:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B218C CutsceneSe3dPlaySetup
# WHAT IT DOES: Readies a new SE3D PLAY event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSe3dPlaySetup, "ax", @progbits
.globl CutsceneSe3dPlaySetup
CutsceneSe3dPlaySetup:
    jr $ra
     nop

# @routine 860B2194 CutsceneSe3dPlayEdit
# WHAT IT DOES: Would let a cutscene's editor change a SE3D PLAY event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSe3dPlayEdit, "ax", @progbits
.globl CutsceneSe3dPlayEdit
CutsceneSe3dPlayEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B219C CutsceneSe3dPlayStart
# WHAT IT DOES: Plays a sound where an actor stands, once or several times.
# HOW: As SE PLAY, with the actor's figure to tell the place.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneSe3dPlayStart, "ax", @progbits
.globl CutsceneSe3dPlayStart
CutsceneSe3dPlayStart:
    addiu $sp, $sp, -0x20
    addu $v1, $a0, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $a1, $a1, $v0
    sw $ra, 0x18($sp)
    lh $a2, 0x4($v1)
    lw $t0, 0xF0($a1)
    li $v0, 0x1
    bne $a2, $v0, 1f
     nop
    lh $a0, 0x0($v1)
    lh $a1, 0x2($v1)
    lh $a2, 0x8($v1)
    jal CutsceneSoundPlayAt
     addu $a3, $t0, $zero
    j 2f
     nop
1:
    lh $a0, 0x0($v1)
    lh $a1, 0x2($v1)
    lh $a3, 0x8($v1)
    lh $v0, 0x6($v1)
    sw $t0, 0x14($sp)
    jal RepeatedSoundMakeAt
     sw $v0, 0x10($sp)
2:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2220 CutsceneSeStopSetup
# WHAT IT DOES: Readies a new SE STOP event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSeStopSetup, "ax", @progbits
.globl CutsceneSeStopSetup
CutsceneSeStopSetup:
    jr $ra
     nop

# @routine 860B2228 CutsceneSeStopEdit
# WHAT IT DOES: Would let a cutscene's editor change a SE STOP event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSeStopEdit, "ax", @progbits
.globl CutsceneSeStopEdit
CutsceneSeStopEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2230 CutsceneSeStopStart
# WHAT IT DOES: Stops a sound in a cutscene.
# HOW: Hands the two settings on, the second first.
# Entry: the event. Exit: nothing.
.section .text.CutsceneSeStopStart, "ax", @progbits
.globl CutsceneSeStopStart
CutsceneSeStopStart:
    addiu $sp, $sp, -0x18
    addu $v0, $a0, $zero
    sw $ra, 0x10($sp)
    lh $a0, 0x2($v0)
    jal MusicStopChannel
     lh $a1, 0x0($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
