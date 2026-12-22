# The song. The game says which it wants and how loud; a task of the sound's
# scene loads it, starts it, moves its volume and lets it fade before the next.

.set noreorder
.set noat
.set nomacro

# @routine 800570E0 SongTaskIdle
# WHAT IT DOES: The song's task, with no song: waits for one to be asked for.
# HOW: Asks to be called again itself when the task is ended.
# Entry: nothing. Exit: nothing.
.section .text.SongTaskIdle, "ax", @progbits
.globl SongTaskIdle
SongTaskIdle:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(SongTaskIdle)
    addiu $a0, $a0, %lo(SongTaskIdle)
    sw $ra, 0x10($sp)
    jal TaskSetEnd
     nop
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lbu $v0, 0x1D($v0)
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(SongTaskLoad)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SongTaskLoad)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80057124 SongTaskLoad
# WHAT IT DOES: Loads the song that is wanted and the bank of its waves.
# HOW: Both go to the room kept for them.
# Entry: nothing. Exit: nothing.
.section .text.SongTaskLoad, "ax", @progbits
.globl SongTaskLoad
SongTaskLoad:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lhu $v1, 0x10($v0)
    lw $a3, 0x8($v0)
    sh $v1, 0x12($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(song_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(song_files)($a0)
    lui $a1, %hi(song_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(song_files+0x4)($a1)
    lui $a2, %hi(song_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPackedInto
     lw $a2, %lo(song_files+0x8)($a2)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lhu $v1, 0x12($v0)
    lw $a3, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(song_bank_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(song_bank_files)($a0)
    lui $a1, %hi(song_bank_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(song_bank_files+0x4)($a1)
    lui $a2, %hi(song_bank_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPackedInto
     lw $a2, %lo(song_bank_files+0x8)($a2)
    lui $a0, %hi(SongTaskSetBank)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SongTaskSetBank)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800571D0 SongTaskSetBank
# WHAT IT DOES: Tells the player about the loaded bank.
# HOW: Gives it where the waves lie in the cartridge too.
# Entry: nothing. Exit: nothing.
.section .text.SongTaskSetBank, "ax", @progbits
.globl SongTaskSetBank
SongTaskSetBank:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lhu $v0, 0x12($v1)
    lw $a0, 0x4($v1)
    sll $v0, $v0, 2
    lui $a1, %hi(song_waves)
    addu $a1, $a1, $v0
    jal MusicSetBank
     lw $a1, %lo(song_waves)($a1)
    lui $a0, %hi(SongTaskStart)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SongTaskStart)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80057214 SongTaskStart
# WHAT IT DOES: Starts the loaded song.
# HOW: Goes back to the beginning when another is wanted by now. Until the player gives a handle it is tried again.
# Entry: nothing. Exit: nothing.
.section .text.SongTaskStart, "ax", @progbits
.globl SongTaskStart
SongTaskStart:
    lui $a2, %hi(sound_state)
    lw $a2, %lo(sound_state)($a2)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lhu $v1, 0x10($a2)
    lhu $v0, 0x12($a2)
    beq $v1, $v0, 1f
     li $v0, 0x2
    lui $a0, %hi(SongTaskIdle)
    j 3f
     addiu $a0, $a0, %lo(SongTaskIdle)
1:
    lbu $v1, 0x1D($a2)
    bne $v1, $v0, 4f
     nop
    lw $a0, 0x4($a2)
    lw $a1, 0x8($a2)
    jal MusicStartSong
     lbu $a2, 0x1C($a2)
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    addu $a0, $v0, $zero
    beq $a0, $zero, 4f
     sw $a0, 0xC($a1)
    lh $a1, 0x16($a1)
    li $v0, 0x80
    beq $a1, $v0, 2f
     nop
    jal MusicSetVolume
     nop
2:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lui $a0, %hi(SongTaskPlaying)
    addiu $a0, $a0, %lo(SongTaskPlaying)
    sb $zero, 0x1E($v0)
3:
    jal TaskRunStep
     nop
4:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800572B0 SongTaskPlaying
# WHAT IT DOES: Looks after the song while it plays.
# HOW: Moves its volume by one of the steps that are left. Fades it out when another is wanted (quickly) or none (as asked); goes on when it has ended by itself.
# Entry: nothing. Exit: nothing.
.section .text.SongTaskPlaying, "ax", @progbits
.globl SongTaskPlaying
SongTaskPlaying:
    lui $a2, %hi(sound_state)
    lw $a2, %lo(sound_state)($a2)
    addiu $sp, $sp, -0x28
    sw $ra, 0x20($sp)
    lh $a0, 0x16($a2)
    lh $a1, 0x18($a2)
    addu $a3, $a0, $zero
    beq $a0, $a1, 4f
     addu $v0, $a1, $zero
    lhu $v1, 0x1A($a2)
    beq $v1, $zero, 3f
     nop
    subu $v0, $a1, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mflo $v0
    lw $a0, 0xC($a2)
    addu $v0, $a3, $v0
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal MusicSetVolume
     sh $v0, 0x16($a2)
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lhu $v0, 0x1A($v1)
    addiu $v0, $v0, -0x1
    j 4f
     sh $v0, 0x1A($v1)
3:
    lw $a0, 0xC($a2)
    jal MusicSetVolume
     sh $v0, 0x16($a2)
4:
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lhu $v1, 0x10($a0)
    lhu $v0, 0x12($a0)
    beq $v1, $v0, 5f
     li $v0, 0x1
    sb $v0, 0x1E($a0)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lw $a0, 0xC($v0)
    jal MusicStop
     li $a1, 0x8
    lui $a0, %hi(SongTaskFading)
    j 7f
     addiu $a0, $a0, %lo(SongTaskFading)
5:
    lbu $v0, 0x1D($a0)
    bne $v0, $zero, 6f
     li $v0, 0x1
    sb $v0, 0x1E($a0)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lw $a0, 0xC($v0)
    jal MusicStop
     lhu $a1, 0x14($v0)
    lui $a0, %hi(SongTaskFading)
    jal TaskRunStep
     addiu $a0, $a0, %lo(SongTaskFading)
6:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    jal MusicIsPlaying
     lw $a0, 0xC($v0)
    bne $v0, $zero, 8f
     nop
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lui $a0, %hi(SongTaskStopped)
    addiu $a0, $a0, %lo(SongTaskStopped)
    sb $zero, 0x1D($v0)
7:
    jal TaskRunStep
     nop
8:
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800573F8 SongTaskFading
# WHAT IT DOES: Waits until the song has faded.
# HOW: When a new one is asked for meanwhile, the fade is made quick, once.
# Entry: nothing. Exit: nothing.
.section .text.SongTaskFading, "ax", @progbits
.globl SongTaskFading
SongTaskFading:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal MusicIsPlaying
     lw $a0, 0xC($v0)
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(SongTaskStopped)
    jal TaskRunStep
     addiu $a0, $a0, %lo(SongTaskStopped)
    j 2f
     nop
1:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lbu $v0, 0x1D($v1)
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0x1E($v1)
    bne $v0, $zero, 2f
     li $v0, 0x1
    sb $v0, 0x1E($v1)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lw $a0, 0xC($v0)
    jal MusicStop
     li $a1, 0x8
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80057470 SongTaskStopped
# WHAT IT DOES: Waits until the player has no song left, then waits for the next.
# HOW: Asks it.
# Entry: nothing. Exit: nothing.
.section .text.SongTaskStopped, "ax", @progbits
.globl SongTaskStopped
SongTaskStopped:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal MusicCountSongs
     nop
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(SongTaskIdle)
    jal TaskRunStep
     addiu $a0, $a0, %lo(SongTaskIdle)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800574A0 SongPlay
# WHAT IT DOES: Asks for a song.
# HOW: At full volume and with the song's own echo.
# Entry: the song. Exit: nothing.
.section .text.SongPlay, "ax", @progbits
.globl SongPlay
SongPlay:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    li $v0, 0x2
    sb $v0, 0x1D($v1)
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    li $v0, 0x80
    sh $a0, 0x10($v1)
    sh $v0, 0x16($v1)
    sh $v0, 0x18($v1)
    sh $zero, 0x1A($v1)
    lui $v0, %hi(song_echoes)
    addu $v0, $v0, $a0
    lbu $v0, %lo(song_echoes)($v0)
    jr $ra
     sb $v0, 0x1C($v1)

# @routine 800574E0 SongPlayWithEcho
# WHAT IT DOES: Asks for a song with an echo that is given. Nothing is known to call it.
# HOW: At full volume.
# Entry: the song, its echo. Exit: nothing.
.section .text.SongPlayWithEcho, "ax", @progbits
.globl SongPlayWithEcho
SongPlayWithEcho:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    li $v0, 0x2
    sb $v0, 0x1D($v1)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    li $v1, 0x80
    sh $a0, 0x10($v0)
    sh $v1, 0x16($v0)
    sh $v1, 0x18($v0)
    sh $zero, 0x1A($v0)
    jr $ra
     sb $a1, 0x1C($v0)

# @routine 80057514 SongPlaySwelling
# WHAT IT DOES: Asks for a song that swells up from silence.
# HOW: Its volume starts at 0 and has some frames to get where it should.
# Entry: the song, the volume it gets to, in how many frames. Exit: nothing.
.section .text.SongPlaySwelling, "ax", @progbits
.globl SongPlaySwelling
SongPlaySwelling:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    li $v0, 0x2
    sb $v0, 0x1D($v1)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sh $a0, 0x10($v0)
    sh $zero, 0x16($v0)
    sh $a1, 0x18($v0)
    sh $a2, 0x1A($v0)
    lui $v1, %hi(song_echoes)
    addu $v1, $v1, $a0
    lbu $v1, %lo(song_echoes)($v1)
    jr $ra
     sb $v1, 0x1C($v0)

# @routine 80057550 SongSetVolume
# WHAT IT DOES: Moves the song's volume.
# HOW: Leaves word for the task.
# Entry: the volume it gets to, in how many frames. Exit: nothing.
.section .text.SongSetVolume, "ax", @progbits
.globl SongSetVolume
SongSetVolume:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sh $a0, 0x18($v0)
    jr $ra
     sh $a1, 0x1A($v0)

# @routine 80057564 SongFadeOut
# WHAT IT DOES: Asks for the song to fade out.
# HOW: Never quicker than 8.
# Entry: how slowly. Exit: nothing.
.section .text.SongFadeOut, "ax", @progbits
.globl SongFadeOut
SongFadeOut:
    slti $v0, $a0, 0x8
    bnel $v0, $zero, 1f
     li $a0, 0x8
1:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sb $zero, 0x1D($v0)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    jr $ra
     sh $a0, 0x14($v0)
