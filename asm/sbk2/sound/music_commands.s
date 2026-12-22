# The commands of the music player. A track is a stream of bytes: below 0x80 a
# note, from 0x80 up a command, which reads what follows it and hands back
# where the stream goes on. The commands are called through a table
# (track_commands), in the order they have here but for two.

.set noreorder
.set noat
.set nomacro

# @routine 80071620 MusicTrackEnd
# WHAT IT DOES: Command 0x80: ends the track and frees the channel.
# HOW: The player itself calls it too when a channel has faded out.
# Entry: the channel, the stream (not used). Exit: NULL.
.section .text.MusicTrackEnd, "ax", @progbits
.globl MusicTrackEnd
MusicTrackEnd:
    addu $v0, $zero, $zero
    sw $zero, 0x38($a0)
    sw $zero, 0x34($a0)
    sw $zero, 0x74($a0)
    sh $zero, 0xA2($a0)
    sw $zero, 0x44($a0)
    jr $ra
     sw $zero, 0x8($a0)

# @routine 80071640 MusicWaveSet
# WHAT IT DOES: Command 0x81: chooses the wave the next notes play.
# HOW: One byte, or two for a number of 0x80 and up.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicWaveSet, "ax", @progbits
.globl MusicWaveSet
MusicWaveSet:
    lbu $a2, 0x0($a1)
    andi $v0, $a2, 0x80
    beq $v0, $zero, 1f
     addiu $a1, $a1, 0x1
    lbu $v1, 0x0($a1)
    addiu $a1, $a1, 0x1
    andi $v0, $a2, 0x7F
    sll $v0, $v0, 8
    or $a2, $v1, $v0
1:
    sh $a2, 0xAA($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071670 MusicSlideStart
# WHAT IT DOES: Command 0x82: makes each note slide up or down from the one
#   before.
# HOW: Takes how many ticks a slide lasts. The first one starts from the last
#   note.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicSlideStart, "ax", @progbits
.globl MusicSlideStart
MusicSlideStart:
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    beq $v0, $zero, 1f
     sb $v0, 0xB4($a0)
    lwc1 $f0, 0x2C($a0)
    swc1 $f0, 0x50($a0)
1:
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071690 MusicSlideStop
# WHAT IT DOES: Command 0x83: no more slides.
# HOW: A slide of no ticks.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicSlideStop, "ax", @progbits
.globl MusicSlideStop
MusicSlideStop:
    sb $zero, 0xB4($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 8007169C MusicEnvelopeSet
# WHAT IT DOES: Command 0x84: sets the envelope, how loud a note is as it
#   goes on. Also used for a song's stored envelopes.
# HOW: Seven bytes: speed, first level, attack, peak, decay, sustain,
#   release. A speed of 0 is taken as 1; a time of 0 is not looked for and
#   gives a step without end. What each part moves in one step is worked out
#   here.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicEnvelopeSet, "ax", @progbits
.globl MusicEnvelopeSet
MusicEnvelopeSet:
    lbu $a2, 0x0($a1)
    bne $a2, $zero, 1f
     addiu $a1, $a1, 0x1
    li $a2, 0x1
1:
    li $v0, 0x400
    div $zero, $v0, $a2
    bne $a2, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a2, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $v0
    sb $a2, 0xBB($a0)
    sw $v0, 0x64($a0)
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sb $v0, 0xBC($a0)
    lbu $a2, 0x0($a1)
    lui $at, %hi(D_8009EA70)
    ldc1 $f4, %lo(D_8009EA70)($at)       # 1.0
    mtc1 $a2, $f2
    nop
    cvt.s.w $f2, $f2
    cvt.d.s $f2, $f2
    div.d $f2, $f4, $f2
    lbu $v0, 0xBC($a0)
    addiu $a1, $a1, 0x1
    sb $a2, 0xC2($a0)
    lbu $v1, 0x0($a1)
    subu $v0, $v1, $v0
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    mul.d $f2, $f2, $f0
    addiu $a1, $a1, 0x1
    sb $v1, 0xBD($a0)
    cvt.s.d $f2, $f2
    swc1 $f2, 0x58($a0)
    lbu $a2, 0x0($a1)
    mtc1 $a2, $f2
    nop
    cvt.s.w $f2, $f2
    cvt.d.s $f2, $f2
    div.d $f2, $f4, $f2
    lbu $v0, 0xBD($a0)
    addiu $a1, $a1, 0x1
    sb $a2, 0xC3($a0)
    lbu $v1, 0x0($a1)
    subu $v0, $v1, $v0
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    mul.d $f2, $f2, $f0
    addiu $a1, $a1, 0x1
    sb $v1, 0xBE($a0)
    cvt.s.d $f2, $f2
    swc1 $f2, 0x5C($a0)
    lbu $a2, 0x0($a1)
    mtc1 $a2, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    div.d $f4, $f4, $f0
    addiu $v0, $a1, 0x1
    sb $a2, 0xC4($a0)
    cvt.s.d $f4, $f4
    jr $ra
     swc1 $f4, 0x60($a0)

# @routine 800717C4 MusicTempoSet
# WHAT IT DOES: Command 0x85: sets the tempo, in beats a minute.
# HOW: For a song all its channels change together, each scaled by what was
#   asked for this one from outside. A sound effect changes alone, and there
#   the scaling is left out, a slip of the original.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicTempoSet, "ax", @progbits
.globl MusicTempoSet
MusicTempoSet:
    addu $t0, $a0, $zero
    lbu $v1, 0x0($a1)
    lui $a0, 0x8888                      # 0x88888889
    ori $a0, $a0, 0x8889
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 13
    mult $v0, $a0
    lui $a0, %hi(player_rate)
    lw $a0, %lo(player_rate)($a0)
    mfhi $t3
    addu $v1, $t3, $v0
    sra $v1, $v1, 6
    sra $v0, $v0, 31
    subu $v1, $v1, $v0
    div $zero, $v1, $a0
    bne $a0, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a0, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 2f
     nop
    break 6
2:
    mflo $a3
    lh $v0, 0x94($t0)
    nop
    mult $a3, $v0
    mflo $v0
    addiu $sp, $sp, -0x8
    lhu $v1, 0xA2($t0)
    addiu $a1, $a1, 0x1
    beq $v1, $zero, 3f
     sra $t2, $v0, 7
    j 6f
     sh $a3, 0x98($t0)
3:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 6f
     addu $a2, $zero, $zero
    addu $t1, $v0, $zero
    addiu $a0, $v1, 0x98
4:
    lw $v1, -0x24($a0)
    lw $v0, 0x74($t0)
    bne $v1, $v0, 5f
     addiu $a2, $a2, 0x1
    sh $a3, 0xC($a0)
    sh $t2, 0x0($a0)
5:
    slt $v0, $a2, $t1
    bne $v0, $zero, 4b
     addiu $a0, $a0, 0x134
6:
    addu $v0, $a1, $zero
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 800718A8 MusicEarlyEndSet
# WHAT IT DOES: Command 0x87: lets notes go a number of ticks before they
#   end.
# HOW: Takes the place of command 0x86.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicEarlyEndSet, "ax", @progbits
.globl MusicEarlyEndSet
MusicEarlyEndSet:
    lbu $v0, 0x0($a1)
    sh $zero, 0xAE($a0)
    sh $v0, 0xB0($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 800718BC MusicCutoffSet
# WHAT IT DOES: Command 0x86: lets notes go a number of ticks after they
#   start.
# HOW: Two bytes, high first. Takes the place of command 0x87.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCutoffSet, "ax", @progbits
.globl MusicCutoffSet
MusicCutoffSet:
    lbu $v1, 0x0($a1)
    addiu $a1, $a1, 0x1
    lbu $v0, 0x0($a1)
    sh $zero, 0xB0($a0)
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    sh $v0, 0xAE($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 800718E0 MusicVibratoUp
# WHAT IT DOES: Command 0x88: vibrato that starts upward.
# HOW: Three bytes: the ticks before it sets in, the ticks a full wave takes,
#   its depth in 50ths of a semitone.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicVibratoUp, "ax", @progbits
.globl MusicVibratoUp
MusicVibratoUp:
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sb $v0, 0xB2($a0)
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sb $v0, 0xD1($a0)
    lbu $v0, 0x0($a1)
    lui $at, %hi(D_8009EA78)
    ldc1 $f0, %lo(D_8009EA78)($at)       # 50.0
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    cvt.d.s $f2, $f2
    div.d $f2, $f2, $f0
    lbu $v0, 0xD1($a0)
    lui $at, %hi(D_8009EA80)
    ldc1 $f4, %lo(D_8009EA80)($at)       # 6.2831852
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    div.d $f4, $f4, $f0
    addiu $v0, $a1, 0x1
    cvt.s.d $f2, $f2
    swc1 $f2, 0x20($a0)
    cvt.s.d $f4, $f4
    jr $ra
     swc1 $f4, 0xD8($a0)

# @routine 80071950 MusicVibratoDown
# WHAT IT DOES: Command 0x89: vibrato that starts downward.
# HOW: As command 0x88 with the depth turned round.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicVibratoDown, "ax", @progbits
.globl MusicVibratoDown
MusicVibratoDown:
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sb $v0, 0xB2($a0)
    lbu $v0, 0x0($a1)
    sb $v0, 0xD1($a0)
    lbu $v0, 0xD1($a0)
    lui $at, %hi(D_8009EA88)
    ldc1 $f2, %lo(D_8009EA88)($at)       # 6.2831852
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    div.d $f2, $f2, $f0
    addiu $a1, $a1, 0x1
    lbu $v0, 0x0($a1)
    lui $at, %hi(D_8009EA90)
    ldc1 $f4, %lo(D_8009EA90)($at)       # 50.0
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    neg.s $f0, $f0
    cvt.d.s $f0, $f0
    div.d $f0, $f0, $f4
    addiu $v0, $a1, 0x1
    cvt.s.d $f2, $f2
    swc1 $f2, 0xD8($a0)
    cvt.s.d $f0, $f0
    jr $ra
     swc1 $f0, 0x20($a0)

# @routine 800719C4 MusicVibratoStop
# WHAT IT DOES: Command 0x8A: no more vibrato.
# HOW: A speed of 0 is off; the pitch goes back.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicVibratoStop, "ax", @progbits
.globl MusicVibratoStop
MusicVibratoStop:
    addu $v0, $a1, $zero
    sb $zero, 0xD1($a0)
    jr $ra
     sw $zero, 0x68($a0)

# @routine 800719D4 MusicFixedLengthSet
# WHAT IT DOES: Command 0x8B: gives all notes the same length, so that none
#   is written with them.
# HOW: One byte, or two. A length of 0 turns it off.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicFixedLengthSet, "ax", @progbits
.globl MusicFixedLengthSet
MusicFixedLengthSet:
    lbu $v1, 0x0($a1)
    andi $v0, $v1, 0xFF
    sltiu $v0, $v0, 0x80
    beq $v0, $zero, 1f
     addiu $a1, $a1, 0x1
    j 2f
     sh $v1, 0xA8($a0)
1:
    andi $v0, $v1, 0x7F
    sll $v0, $v0, 8
    sh $v0, 0xA8($a0)
    lbu $v1, 0x0($a1)
    addiu $a1, $a1, 0x1
    addu $v0, $v0, $v1
    sh $v0, 0xA8($a0)
2:
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071A14 MusicFixedLengthSkip
# WHAT IT DOES: Command 0x8C: the next note brings its own length.
# HOW: A mark the note reader takes away again.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicFixedLengthSkip, "ax", @progbits
.globl MusicFixedLengthSkip
MusicFixedLengthSkip:
    li $v0, 0x1
    sb $v0, 0xB3($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071A24 MusicTransposeSet
# WHAT IT DOES: Command 0x8D: moves all notes up or down by semitones.
# HOW: One byte, taken as signed when a note is read.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicTransposeSet, "ax", @progbits
.globl MusicTransposeSet
MusicTransposeSet:
    lbu $v0, 0x0($a1)
    sb $v0, 0xB5($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071A34 MusicTransposeStop
# WHAT IT DOES: Command 0x8E: notes are no longer moved by command 0x8D.
# HOW: A mark. In this game nothing takes it away again before the channel is
#   used anew.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicTransposeStop, "ax", @progbits
.globl MusicTransposeStop
MusicTransposeStop:
    li $v0, 0x1
    sb $v0, 0xB6($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071A44 MusicDetuneSet
# WHAT IT DOES: Command 0x8F: detunes the channel.
# HOW: One signed byte, in 100ths of a semitone. It takes the place of the
#   last one in the pitch offset, which also holds what is set from outside.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicDetuneSet, "ax", @progbits
.globl MusicDetuneSet
MusicDetuneSet:
    lbu $v1, 0x0($a1)
    andi $v0, $v1, 0x80
    beq $v0, $zero, 1f
     addiu $a1, $a1, 0x1
    li $v0, -0x100
    or $v1, $v1, $v0
1:
    lui $at, %hi(D_8009EA98)
    ldc1 $f2, %lo(D_8009EA98)($at)       # 100.0
    mtc1 $v1, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    div.d $f0, $f0, $f2
    lwc1 $f4, 0x8C($a0)
    lwc1 $f2, 0x30($a0)
    sub.s $f2, $f2, $f4
    cvt.s.d $f0, $f0
    add.s $f2, $f2, $f0
    addu $v0, $a1, $zero
    swc1 $f0, 0x8C($a0)
    jr $ra
     swc1 $f2, 0x30($a0)

# @routine 80071A9C MusicEnvelopeStored
# WHAT IT DOES: Command 0x90: takes one of the song's stored envelopes.
# HOW: A number of one byte or two; each envelope is 7 bytes, as command 0x84
#   reads them.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicEnvelopeStored, "ax", @progbits
.globl MusicEnvelopeStored
MusicEnvelopeStored:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0x0($s0)
    andi $v0, $v1, 0x80
    beq $v0, $zero, 1f
     addiu $s0, $s0, 0x1
    andi $v1, $v1, 0x7F
    lbu $v0, 0x0($s0)
    sll $v1, $v1, 8
    addiu $s0, $s0, 0x1
    or $v1, $v1, $v0
1:
    lw $v0, 0x74($a0)
    lw $v0, 0x10($v0)
    sll $a1, $v1, 3
    subu $a1, $a1, $v1
    jal MusicEnvelopeSet
     addu $a1, $v0, $a1
    addu $v0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80071AFC MusicEnvelopeKeep
# WHAT IT DOES: Command 0x91: new notes go on with the envelope where it is.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicEnvelopeKeep, "ax", @progbits
.globl MusicEnvelopeKeep
MusicEnvelopeKeep:
    li $v0, 0x1
    sb $v0, 0xD2($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071B0C MusicEnvelopeRestart
# WHAT IT DOES: Command 0x92: each note starts the envelope again.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicEnvelopeRestart, "ax", @progbits
.globl MusicEnvelopeRestart
MusicEnvelopeRestart:
    sb $zero, 0xD2($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071B18 MusicWaveKeep
# WHAT IT DOES: Command 0x93: new notes do not start the wave again, only its
#   pitch changes.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicWaveKeep, "ax", @progbits
.globl MusicWaveKeep
MusicWaveKeep:
    li $v0, 0x1
    sb $v0, 0xD3($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071B28 MusicWaveRestart
# WHAT IT DOES: Command 0x94: each note starts the wave.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicWaveRestart, "ax", @progbits
.globl MusicWaveRestart
MusicWaveRestart:
    sb $zero, 0xD3($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071B34 MusicLoopStart
# WHAT IT DOES: Command 0x95: starts a loop.
# HOW: One byte, how many times it plays, 0xFF for ever. The places in all
#   three streams are kept, four loops deep; a fifth is not checked for.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicLoopStart, "ax", @progbits
.globl MusicLoopStart
MusicLoopStart:
    addu $a2, $a0, $zero
    lbu $a3, 0xD7($a2)
    lbu $v0, 0x0($a1)
    lui $at, 0x4F00                      # 2.14748365e+09f
    mtc1 $at, $f0
    addiu $a1, $a1, 0x1
    addu $a0, $a2, $a3
    sb $v0, 0x11C($a0)
    sll $v0, $a3, 2
    addu $v0, $v0, $a2
    sw $a1, 0xDC($v0)
    lw $v1, 0x38($a2)
    sw $v1, 0xEC($v0)
    lw $v1, 0x34($a2)
    sw $v1, 0xFC($v0)
    lbu $v0, 0xB8($a2)
    sb $v0, 0x120($a0)
    lwc1 $f2, 0x70($a2)
    c.le.s $f0, $f2
    nop
    nop
    bc1t 1f
     addiu $a0, $a0, 0x124
    trunc.w.s $f0, $f2
    mfc1 $v1, $f0
    nop
    j 2f
     sb $v1, 0x0($a0)
1:
    sub.s $f0, $f2, $f0
    trunc.w.s $f2, $f0
    mfc1 $v1, $f2
    lui $v0, 0x8000                      # 0x80000000
    or $v1, $v1, $v0
    sb $v1, 0x0($a0)
2:
    lhu $v1, 0x9E($a2)
    sll $v0, $a3, 1
    addu $v0, $v0, $a2
    sh $v1, 0x10C($v0)
    lhu $v1, 0xA0($a2)
    sh $v1, 0x114($v0)
    lbu $v0, 0xD7($a2)
    addiu $v0, $v0, 0x1
    sb $v0, 0xD7($a2)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071BE8 MusicLoopEnd
# WHAT IT DOES: Command 0x96: the end of a loop.
# HOW: Goes back to the loop's start with everything as it was there, or on
#   when it has played often enough. The bend is kept as a byte without a
#   sign, so a downward bend does not come back as it was, a slip of the
#   original.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicLoopEnd, "ax", @progbits
.globl MusicLoopEnd
MusicLoopEnd:
    lbu $v0, 0xD7($a0)
    addiu $a2, $v0, -0x1
    addu $t0, $a0, $a2
    lbu $a3, 0x11C($t0)
    li $v0, 0xFF
    andi $v1, $a3, 0xFF
    beq $v1, $v0, 1f
     addiu $v0, $a3, -0x1
    sb $v0, 0x11C($t0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 1f
     nop
    sb $a2, 0xD7($a0)
    li $a2, -0x1
1:
    bltz $a2, 2f
     nop
    sll $v0, $a2, 2
    addu $v0, $v0, $a0
    lw $v1, 0xEC($v0)
    lw $a1, 0xDC($v0)
    sw $v1, 0x38($a0)
    lw $v0, 0xFC($v0)
    addu $v1, $a0, $a2
    sw $v0, 0x34($a0)
    lbu $v0, 0x120($v1)
    sb $v0, 0xB8($a0)
    lbu $v0, 0x124($v1)
    lwc1 $f2, 0x6C($a0)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    sll $v0, $a2, 1
    swc1 $f0, 0x70($a0)
    lwc1 $f0, 0x70($a0)
    addu $v0, $v0, $a0
    lhu $v1, 0x10C($v0)
    mul.s $f0, $f0, $f2
    sh $v1, 0x9E($a0)
    lhu $v0, 0x114($v0)
    sh $v0, 0xA0($a0)
    swc1 $f0, 0x24($a0)
2:
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071C94 MusicWobbleStart
# WHAT IT DOES: Command 0x97: wobble, a pitch that jumps between two notes.
# HOW: Three bytes: how far in semitones, updates spent there, updates spent
#   on the note itself.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicWobbleStart, "ax", @progbits
.globl MusicWobbleStart
MusicWobbleStart:
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sb $v0, 0xD4($a0)
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sb $v0, 0xCA($a0)
    lbu $v0, 0x0($a1)
    sb $v0, 0xCB($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071CBC MusicWobbleStop
# WHAT IT DOES: Command 0x98: no more wobble.
# HOW: No updates spent off the note.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicWobbleStop, "ax", @progbits
.globl MusicWobbleStop
MusicWobbleStop:
    sb $zero, 0xCA($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071CC8 MusicVelocityRead
# WHAT IT DOES: Command 0x99: from here on each note is followed by its
#   velocity.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicVelocityRead, "ax", @progbits
.globl MusicVelocityRead
MusicVelocityRead:
    li $v0, 0x1
    sb $v0, 0xCE($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071CD8 MusicVelocityStop
# WHAT IT DOES: Command 0x9A: notes come without a velocity.
# HOW: A switch; the default one is used.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicVelocityStop, "ax", @progbits
.globl MusicVelocityStop
MusicVelocityStop:
    sb $zero, 0xCE($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071CE4 MusicVelocitySet
# WHAT IT DOES: Command 0x9B: sets the velocity all notes have from here on.
# HOW: Also turns the notes' own off.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicVelocitySet, "ax", @progbits
.globl MusicVelocitySet
MusicVelocitySet:
    lbu $v0, 0x0($a1)
    sb $zero, 0xCE($a0)
    sb $v0, 0xCF($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071CF8 MusicPanSet
# WHAT IT DOES: Command 0x9C: sets where the channel sounds, left to right.
# HOW: Written as 0 to 255, kept as 0 to 127.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicPanSet, "ax", @progbits
.globl MusicPanSet
MusicPanSet:
    lbu $v0, 0x0($a1)
    srl $v0, $v0, 1
    sb $v0, 0xB9($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071D0C MusicNothing
# WHAT IT DOES: Command 0x9D: does nothing.
# HOW: Skips the two bytes that go with it.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicNothing, "ax", @progbits
.globl MusicNothing
MusicNothing:
    jr $ra
     addiu $v0, $a1, 0x2

# @routine 80071D14 MusicDrumsStart
# WHAT IT DOES: Command 0x9E: notes from here on are drums.
# HOW: One byte, which of the song's drum sets. In a set each note has its
#   own wave, envelope, place and pitch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicDrumsStart, "ax", @progbits
.globl MusicDrumsStart
MusicDrumsStart:
    lw $v1, 0x74($a0)
    lbu $v0, 0x0($a1)
    lw $a2, 0x14($v1)
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    lw $v0, 0x0($v0)
    addu $v1, $v1, $v0
    addiu $v0, $a1, 0x1
    jr $ra
     sw $v1, 0x80($a0)

# @routine 80071D3C MusicDrumsStop
# WHAT IT DOES: Command 0x9F: notes are notes again.
# HOW: No drum set.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicDrumsStop, "ax", @progbits
.globl MusicDrumsStop
MusicDrumsStop:
    sw $zero, 0x80($a0)
    jr $ra
     addu $v0, $a1, $zero

# @routine 80071D48 MusicNothingLater
# WHAT IT DOES: Command 0xA0: does nothing.
# HOW: Skips the byte that goes with it.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicNothingLater, "ax", @progbits
.globl MusicNothingLater
MusicNothingLater:
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071D50 MusicJump
# WHAT IT DOES: Command 0xA1: jumps to another place of the track.
# HOW: Three offsets of two bytes, high first: into the notes, the volume and
#   the bend, each from its start.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicJump, "ax", @progbits
.globl MusicJump
MusicJump:
    lbu $a2, 0x0($a1)
    addiu $a1, $a1, 0x1
    lbu $t1, 0x0($a1)
    addiu $a1, $a1, 0x1
    lbu $a3, 0x0($a1)
    addiu $a1, $a1, 0x1
    lbu $v1, 0x0($a1)
    lw $v0, 0x88($a0)
    addiu $a1, $a1, 0x1
    li $t0, 0x1
    sh $t0, 0x9E($a0)
    sll $a3, $a3, 8
    addu $a3, $a3, $v1
    addu $v0, $v0, $a3
    sw $v0, 0x38($a0)
    lbu $v0, 0x0($a1)
    lbu $a1, 0x1($a1)
    lw $v1, 0x84($a0)
    sll $a2, $a2, 8
    addu $a2, $a2, $t1
    sh $t0, 0xA0($a0)
    sll $a3, $v0, 8
    lw $v0, 0x7C($a0)
    addu $a3, $a3, $a1
    addu $v1, $v1, $a3
    sw $v1, 0x34($a0)
    jr $ra
     addu $v0, $v0, $a2

# @routine 80071DC0 MusicReverbSet
# WHAT IT DOES: Command 0xA2: sets the reverb.
# HOW: The voice is told at the next note.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicReverbSet, "ax", @progbits
.globl MusicReverbSet
MusicReverbSet:
    lbu $v0, 0x0($a1)
    sb $v0, 0xC6($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071DD0 MusicRandomTranspose
# WHAT IT DOES: Command 0xA3: moves the notes by a random number of
#   semitones.
# HOW: Two bytes: the range, and what is added.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicRandomTranspose, "ax", @progbits
.globl MusicRandomTranspose
MusicRandomTranspose:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    lbu $a0, 0x0($s0)
    jal PlayerRandom
     addiu $s0, $s0, 0x1
    addu $v1, $v0, $zero
    sb $v1, 0xB5($s1)
    lbu $a0, 0x0($s0)
    addiu $v0, $s0, 0x1
    addu $v1, $v1, $a0
    sb $v1, 0xB5($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80071E20 MusicRandomVolume
# WHAT IT DOES: Command 0xA4: a random volume.
# HOW: Two bytes: the range, and what is added.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicRandomVolume, "ax", @progbits
.globl MusicRandomVolume
MusicRandomVolume:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    lbu $a0, 0x0($s0)
    jal PlayerRandom
     addiu $s0, $s0, 0x1
    addu $v1, $v0, $zero
    sb $v1, 0xB8($s1)
    lbu $a0, 0x0($s0)
    addiu $v0, $s0, 0x1
    addu $v1, $v1, $a0
    sb $v1, 0xB8($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80071E70 MusicRandomPan
# WHAT IT DOES: Command 0xA5: a random place, left to right.
# HOW: Two bytes: the range, and what is added.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicRandomPan, "ax", @progbits
.globl MusicRandomPan
MusicRandomPan:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    lbu $a0, 0x0($s0)
    jal PlayerRandom
     addiu $s0, $s0, 0x1
    addu $v1, $v0, $zero
    sb $v1, 0xB9($s1)
    lbu $a0, 0x0($s0)
    addiu $v0, $s0, 0x1
    addu $v1, $v1, $a0
    sb $v1, 0xB9($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80071EC0 MusicVolumeSet
# WHAT IT DOES: Command 0xA6: sets the volume.
# HOW: One byte. The volume stream may change it again.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicVolumeSet, "ax", @progbits
.globl MusicVolumeSet
MusicVolumeSet:
    lbu $v0, 0x0($a1)
    sb $v0, 0xB8($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071ED0 MusicEffectStart
# WHAT IT DOES: Command 0xA7: starts a sound effect next to this track.
# HOW: A number of one byte or two. The effect has this channel's volume and
#   pan and also its priority, which is raised for the length of the call
#   only, so that the effect cannot take this very channel. The new channel
#   gets this one's handle, so both are stopped together, and its bank.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicEffectStart, "ax", @progbits
.globl MusicEffectStart
MusicEffectStart:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x24($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x28($sp)
    lbu $a0, 0x0($s1)
    slti $v0, $a0, 0x80
    bne $v0, $zero, 1f
     addiu $s1, $s1, 0x1
    lbu $v1, 0x0($s1)
    addiu $s1, $s1, 0x1
    andi $v0, $a0, 0x7F
    sll $v0, $v0, 8
    addu $a0, $v0, $v1
1:
    lbu $a1, 0xB8($s0)
    lw $v1, 0x48($s0)
    lbu $a2, 0xB9($s0)
    addu $a3, $zero, $zero
    addiu $v0, $v1, 0x1
    sw $v0, 0x48($s0)
    jal EffectPlayWith
     sw $v1, 0x10($sp)
    lw $v1, 0x48($s0)
    addu $a1, $v0, $zero
    addiu $v1, $v1, -0x1
    beq $a1, $zero, 4f
     sw $v1, 0x48($s0)
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 4f
     addu $a0, $zero, $zero
    addu $a2, $v0, $zero
    addiu $v1, $v1, 0x78
2:
    lw $v0, -0x34($v1)
    bne $v0, $a1, 3f
     addiu $a0, $a0, 0x1
    lw $v0, 0x44($s0)
    sw $v0, -0x34($v1)
    lw $v0, 0x78($s0)
    sw $v0, 0x0($v1)
3:
    slt $v0, $a0, $a2
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x134
4:
    addu $v0, $s1, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80071FA0 MusicBendRangeSet
# WHAT IT DOES: Command 0xA8: sets how far a full pitch bend goes.
# HOW: In semitones, kept as what one step of the bend is worth. The bend
#   that goes on is worked out again with the bend itself in place of the new
#   scale, a slip of the original; the next byte of the bend stream puts it
#   right.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicBendRangeSet, "ax", @progbits
.globl MusicBendRangeSet
MusicBendRangeSet:
    lwc1 $f2, 0x70($a0)
    mul.s $f2, $f2, $f2
    lbu $v0, 0x0($a1)
    lui $at, %hi(D_8009EAA0)
    ldc1 $f4, %lo(D_8009EAA0)($at)       # 0.015625
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    mul.d $f0, $f0, $f4
    addiu $v0, $a1, 0x1
    swc1 $f2, 0x24($a0)
    cvt.s.d $f0, $f0
    jr $ra
     swc1 $f0, 0x6C($a0)

# @routine 80071FDC MusicSweepSet
# WHAT IT DOES: Command 0xA9: lets the channel move from side to side.
# HOW: How fast, in 64ths of a step for each tick; 0 stops it.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicSweepSet, "ax", @progbits
.globl MusicSweepSet
MusicSweepSet:
    lbu $v0, 0x0($a1)
    sb $v0, 0xD0($a0)
    jr $ra
     addiu $v0, $a1, 0x1

# @routine 80071FEC MusicReverbKindSet
# WHAT IT DOES: Command 0xAA: chooses the kind of reverb.
# HOW: Only while the game lets songs do so; the byte is passed over in any
#   case.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicReverbKindSet, "ax", @progbits
.globl MusicReverbKindSet
MusicReverbKindSet:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x14($sp)
    lbu $a0, 0x0($s0)
    lui $v1, %hi(reverb_songs_allowed)
    lw $v1, %lo(reverb_songs_allowed)($v1)
    li $v0, 0x1
    bne $v1, $v0, 1f
     addiu $s0, $s0, 0x1
    jal EchoChange
     nop
1:
    addu $v0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
