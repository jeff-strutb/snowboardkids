# Sounds for cutscenes, by the numbers the scripts use.

.set noreorder
.set noat
.set nomacro

# @routine 860B4AF0 CutsceneSoundCount
# WHAT IT DOES: Tells how many sounds the scripts can use. Nothing is known to reach it.
# HOW: Reads the global.
# Entry: nothing. Exit: how many.
.section .text.CutsceneSoundCount, "ax", @progbits
.globl CutsceneSoundCount
CutsceneSoundCount:
    lui $v0, %hi(cutscene_sound_count)
    jr $ra
     lh $v0, %lo(cutscene_sound_count)($v0)

# @routine 860B4AFC CutsceneSoundNumber
# WHAT IT DOES: Finds the game's number for a sound of the scripts.
# HOW: Looks it up; a number past the end becomes the first one.
# Entry: the script's number. Exit: the game's number.
.section .text.CutsceneSoundNumber, "ax", @progbits
.globl CutsceneSoundNumber
CutsceneSoundNumber:
    lui $v1, %hi(cutscene_sound_count)
    lh $v1, %lo(cutscene_sound_count)($v1)
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    subu $v0, $zero, $v0
    and $a0, $a0, $v0
    sll $a0, $a0, 16
    sra $a0, $a0, 15
    lui $v0, %hi(cutscene_sounds)
    addu $v0, $v0, $a0
    jr $ra
     lh $v0, %lo(cutscene_sounds)($v0)

# @routine 860B4B30 CutsceneSoundPlay
# WHAT IT DOES: Plays a sound of the scripts.
# HOW: With a number of frames, another routine gets them.
# Entry: the sound, its volume, its side with 0 in the middle, the frames or 0. Exit: nothing.
.section .text.CutsceneSoundPlay, "ax", @progbits
.globl CutsceneSoundPlay
CutsceneSoundPlay:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a2, $zero
    sll $a3, $a3, 16
    sw $s0, 0x18($sp)
    sra $s0, $a3, 16
    bgtz $s0, 1f
     sw $ra, 0x24($sp)
    sll $a0, $a0, 16
    jal CutsceneSoundNumber
     sra $a0, $a0, 16
    sll $v0, $v0, 16
    sra $a0, $v0, 16
    sll $a1, $s1, 16
    sra $a1, $a1, 16
    sll $a2, $s2, 16
    sra $a2, $a2, 16
    addiu $a2, $a2, 0x80
    jal SoundOnceEcho
     addu $a3, $zero, $zero
    j 2f
     nop
1:
    sll $a0, $a0, 16
    jal CutsceneSoundNumber
     sra $a0, $a0, 16
    sw $s0, 0x10($sp)
    sll $v0, $v0, 16
    sra $a0, $v0, 16
    sll $a1, $s1, 16
    sra $a1, $a1, 16
    sll $a2, $s2, 16
    sra $a2, $a2, 16
    addiu $a2, $a2, 0x80
    jal ChannelPlayEcho
     addu $a3, $zero, $zero
2:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B4BDC CutsceneSoundPlayAt
# WHAT IT DOES: Plays a sound where a figure stands.
# HOW: Without a figure it is in the middle of the scene. The volume is not used.
# Entry: the sound, its volume, the frames or 0, the figure or NULL. Exit: nothing.
.section .text.CutsceneSoundPlayAt, "ax", @progbits
.globl CutsceneSoundPlayAt
CutsceneSoundPlayAt:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x20($sp)
    addu $s0, $a2, $zero
    beq $a3, $zero, 1f
     sw $ra, 0x28($sp)
    addiu $a0, $sp, 0x10
    addiu $a1, $a3, 0x2C
    jal memcpy
     li $a2, 0xC
    j 2f
     sll $v0, $s0, 16
1:
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    sll $v0, $s0, 16
2:
    sra $s0, $v0, 16
    bgtz $s0, 3f
     sll $a0, $s1, 16
    jal CutsceneSoundNumber
     sra $a0, $a0, 16
    addiu $a0, $sp, 0x10
    sll $v0, $v0, 16
    jal SoundAt
     sra $a1, $v0, 16
    j 4f
     nop
3:
    jal CutsceneSoundNumber
     sra $a0, $a0, 16
    addiu $a0, $sp, 0x10
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    addu $a2, $zero, $zero
    jal SoundAtWithPriority
     addu $a3, $s0, $zero
4:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B4C80 CutsceneSoundPreview
# WHAT IT DOES: Plays a sound on its own, to hear what it is.
# HOW: Hands its number on with 0.
# Entry: the sound. Exit: nothing.
.section .text.CutsceneSoundPreview, "ax", @progbits
.globl CutsceneSoundPreview
CutsceneSoundPreview:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sll $a0, $a0, 16
    jal CutsceneSoundNumber
     sra $a0, $a0, 16
    sll $v0, $v0, 16
    sra $a0, $v0, 16
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B4CB0 CutsceneSoundStop
# WHAT IT DOES: Stops the sound at once.
# HOW: Hands two zeros on.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneSoundStop, "ax", @progbits
.globl CutsceneSoundStop
CutsceneSoundStop:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a0, $zero, $zero
    jal MusicStopChannel
     addu $a1, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
