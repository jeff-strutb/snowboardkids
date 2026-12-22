# A cutscene's commands for the music.

.set noreorder
.set noat
.set nomacro

# @routine 860B0810 CutsceneBgmPlaySetup
# WHAT IT DOES: Readies a new BGM PLAY event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneBgmPlaySetup, "ax", @progbits
.globl CutsceneBgmPlaySetup
CutsceneBgmPlaySetup:
    jr $ra
     nop

# @routine 860B0818 CutsceneBgmPlayEdit
# WHAT IT DOES: Would let a cutscene's editor change a BGM PLAY event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneBgmPlayEdit, "ax", @progbits
.globl CutsceneBgmPlayEdit
CutsceneBgmPlayEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0820 CutsceneBgmPlayStart
# WHAT IT DOES: Starts a song in a cutscene.
# HOW: Hands the settings on in another order.
# Entry: the event. Exit: nothing.
.section .text.CutsceneBgmPlayStart, "ax", @progbits
.globl CutsceneBgmPlayStart
CutsceneBgmPlayStart:
    addiu $sp, $sp, -0x18
    addu $v0, $a0, $zero
    sw $ra, 0x10($sp)
    lh $a0, 0x0($v0)
    lhu $a1, 0x4($v0)
    jal SongPlaySwelling
     lhu $a2, 0x2($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0848 CutsceneBgmFadeOutSetup
# WHAT IT DOES: Readies a new BGM FADE OUT event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneBgmFadeOutSetup, "ax", @progbits
.globl CutsceneBgmFadeOutSetup
CutsceneBgmFadeOutSetup:
    jr $ra
     nop

# @routine 860B0850 CutsceneBgmFadeOutEdit
# WHAT IT DOES: Would let a cutscene's editor change a BGM FADE OUT event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneBgmFadeOutEdit, "ax", @progbits
.globl CutsceneBgmFadeOutEdit
CutsceneBgmFadeOutEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0858 CutsceneBgmFadeOutStart
# WHAT IT DOES: Fades the song out in a cutscene.
# HOW: Takes at least four frames for it.
# Entry: the event. Exit: nothing.
.section .text.CutsceneBgmFadeOutStart, "ax", @progbits
.globl CutsceneBgmFadeOutStart
CutsceneBgmFadeOutStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $a0, 0x0($a0)
    slti $v0, $a0, 0x4
    bnel $v0, $zero, 1f
     li $a0, 0x4
1:
    jal SongFadeOut
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0884 CutsceneBgmVolumeSetup
# WHAT IT DOES: Readies a new BGM VOLUME event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneBgmVolumeSetup, "ax", @progbits
.globl CutsceneBgmVolumeSetup
CutsceneBgmVolumeSetup:
    jr $ra
     nop

# @routine 860B088C CutsceneBgmVolumeEdit
# WHAT IT DOES: Would let a cutscene's editor change a BGM VOLUME event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneBgmVolumeEdit, "ax", @progbits
.globl CutsceneBgmVolumeEdit
CutsceneBgmVolumeEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0894 CutsceneBgmVolumeStart
# WHAT IT DOES: Changes the song's volume in a cutscene.
# HOW: Hands the two settings on, the second first.
# Entry: the event. Exit: nothing.
.section .text.CutsceneBgmVolumeStart, "ax", @progbits
.globl CutsceneBgmVolumeStart
CutsceneBgmVolumeStart:
    addiu $sp, $sp, -0x18
    addu $v0, $a0, $zero
    sw $ra, 0x10($sp)
    lhu $a0, 0x2($v0)
    jal SongSetVolume
     lhu $a1, 0x0($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
