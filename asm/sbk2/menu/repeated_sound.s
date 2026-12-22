# Sounds a cutscene plays several times, one task for each.

.set noreorder
.set noat
.set nomacro

# @routine 860B57E0 RepeatedSoundStopAll
# WHAT IT DOES: Stops all repeated sounds. Nothing is known to reach it.
# HOW: Sets a mark their tasks look at.
# Entry: nothing. Exit: nothing.
.section .text.RepeatedSoundStopAll, "ax", @progbits
.globl RepeatedSoundStopAll
RepeatedSoundStopAll:
    li $v0, 0x1
    lui $at, %hi(repeated_sounds_stop)
    jr $ra
     sb $v0, %lo(repeated_sounds_stop)($at)

# @routine 860B57F0 RepeatedSoundMake
# WHAT IT DOES: Plays a sound several times.
# HOW: Makes a task for it.
# Entry: the sound, its volume, its side, how many times, its length or 0, the frames from one to the next. Exit: nothing.
.section .text.RepeatedSoundMake, "ax", @progbits
.globl RepeatedSoundMake
RepeatedSoundMake:
    addiu $sp, $sp, -0x30
    lw $v0, 0x44($sp)
    sw $s5, 0x24($sp)
    lhu $s5, 0x42($sp)
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    sw $s4, 0x20($sp)
    sw $ra, 0x28($sp)
    sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    sll $v0, $v0, 16
    bgtz $v0, 1f
     addu $s4, $a3, $zero
    li $s0, 0x1
1:
    lui $a0, %hi(RepeatedSoundInit)
    addiu $a0, $a0, %lo(RepeatedSoundInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    beq $v0, $zero, 2f
     nop
    sh $s1, 0x0($v0)
    sh $s2, 0x2($v0)
    sh $s3, 0x4($v0)
    sh $s4, 0x6($v0)
    sh $s5, 0x8($v0)
    sh $s0, 0xA($v0)
    sh $zero, 0xC($v0)
2:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B5898 RepeatedSoundInit
# WHAT IT DOES: Starts a repeated sound's task.
# HOW: Takes the mark to stop back.
# Entry: nothing it uses. Exit: nothing.
.section .text.RepeatedSoundInit, "ax", @progbits
.globl RepeatedSoundInit
RepeatedSoundInit:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(RepeatedSoundFree)
    addiu $a0, $a0, %lo(RepeatedSoundFree)
    sw $ra, 0x10($sp)
    jal TaskSetEnd
     nop
    lui $a0, %hi(RepeatedSoundUpdate)
    addiu $a0, $a0, %lo(RepeatedSoundUpdate)
    lui $at, %hi(repeated_sounds_stop)
    jal TaskSetStep
     sb $zero, %lo(repeated_sounds_stop)($at)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B58D0 RepeatedSoundUpdate
# WHAT IT DOES: Plays a repeated sound when it is due.
# HOW: Counts frames and plays when the interval goes into them; ends after the last time or when all are to stop.
# Entry: the repeated sound. Exit: nothing.
.section .text.RepeatedSoundUpdate, "ax", @progbits
.globl RepeatedSoundUpdate
RepeatedSoundUpdate:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lh $v0, 0x6($s0)
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(repeated_sounds_stop)
    lb $v0, %lo(repeated_sounds_stop)($v0)
    beq $v0, $zero, 2f
     nop
1:
    jal TaskEnd
     nop
    j 6f
     nop
2:
    lh $v0, 0xC($s0)
    lh $v1, 0xA($s0)
    div $zero, $v0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 4f
     nop
    break 6
4:
    mfhi $v1
    bne $v1, $zero, 5f
     nop
    lh $a0, 0x0($s0)
    lh $a1, 0x2($s0)
    lh $a2, 0x4($s0)
    jal CutsceneSoundPlay
     lh $a3, 0x8($s0)
    lhu $v0, 0x6($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x6($s0)
5:
    lhu $v0, 0xC($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0xC($s0)
6:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B5984 RepeatedSoundFree
# WHAT IT DOES: What a repeated sound does when its task ends: nothing.
# HOW: Empty.
# Entry: nothing it uses. Exit: nothing.
.section .text.RepeatedSoundFree, "ax", @progbits
.globl RepeatedSoundFree
RepeatedSoundFree:
    jr $ra
     nop

# @routine 860B598C RepeatedSoundMakeAt
# WHAT IT DOES: Plays a sound several times where a figure stands.
# HOW: Makes a task for it.
# Entry: the sound, its volume, how many times, its length or 0, the frames from one to the next, the figure. Exit: nothing.
.section .text.RepeatedSoundMakeAt, "ax", @progbits
.globl RepeatedSoundMakeAt
RepeatedSoundMakeAt:
    addiu $sp, $sp, -0x30
    lw $v0, 0x40($sp)
    sw $s5, 0x24($sp)
    lw $s5, 0x44($sp)
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    sw $s4, 0x20($sp)
    sw $ra, 0x28($sp)
    sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    sll $v0, $v0, 16
    bgtz $v0, 1f
     addu $s4, $a3, $zero
    li $s0, 0x1
1:
    lui $a0, %hi(RepeatedSoundInitAt)
    addiu $a0, $a0, %lo(RepeatedSoundInitAt)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    beq $v0, $zero, 2f
     nop
    sh $s1, 0x0($v0)
    sh $s2, 0x2($v0)
    sh $s3, 0x4($v0)
    sh $s4, 0x6($v0)
    sh $s0, 0x8($v0)
    sh $zero, 0xA($v0)
    sw $s5, 0xC($v0)
2:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B5A34 RepeatedSoundInitAt
# WHAT IT DOES: Starts the task of a repeated sound at a figure.
# HOW: Takes the mark to stop back.
# Entry: nothing it uses. Exit: nothing.
.section .text.RepeatedSoundInitAt, "ax", @progbits
.globl RepeatedSoundInitAt
RepeatedSoundInitAt:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(RepeatedSoundFreeAt)
    addiu $a0, $a0, %lo(RepeatedSoundFreeAt)
    sw $ra, 0x10($sp)
    jal TaskSetEnd
     nop
    lui $a0, %hi(RepeatedSoundUpdateAt)
    addiu $a0, $a0, %lo(RepeatedSoundUpdateAt)
    lui $at, %hi(repeated_sounds_stop)
    jal TaskSetStep
     sb $zero, %lo(repeated_sounds_stop)($at)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B5A6C RepeatedSoundUpdateAt
# WHAT IT DOES: Plays a repeated sound at a figure when it is due.
# HOW: As RepeatedSoundUpdate.
# Entry: the repeated sound. Exit: nothing.
.section .text.RepeatedSoundUpdateAt, "ax", @progbits
.globl RepeatedSoundUpdateAt
RepeatedSoundUpdateAt:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lh $v0, 0x4($s0)
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(repeated_sounds_stop)
    lb $v0, %lo(repeated_sounds_stop)($v0)
    beq $v0, $zero, 2f
     nop
1:
    jal TaskEnd
     nop
    j 6f
     nop
2:
    lh $v0, 0xA($s0)
    lh $v1, 0x8($s0)
    div $zero, $v0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 4f
     nop
    break 6
4:
    mfhi $v1
    bne $v1, $zero, 5f
     nop
    lh $a0, 0x0($s0)
    lh $a1, 0x2($s0)
    lh $a2, 0x6($s0)
    jal CutsceneSoundPlayAt
     lw $a3, 0xC($s0)
    lhu $v0, 0x4($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x4($s0)
5:
    lhu $v0, 0xA($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0xA($s0)
6:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B5B20 RepeatedSoundFreeAt
# WHAT IT DOES: What a repeated sound at a figure does when its task ends: nothing.
# HOW: Empty.
# Entry: nothing it uses. Exit: nothing.
.section .text.RepeatedSoundFreeAt, "ax", @progbits
.globl RepeatedSoundFreeAt
RepeatedSoundFreeAt:
    jr $ra
     nop
