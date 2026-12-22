# The commands of the music player. A track is a stream of bytes: below 0x80 a
# note, from 0x80 up a command, which reads what follows it and hands back
# where the stream goes on. The commands are called through a table, in the
# order they have here but for two.

.set noreorder
.set noat
.set nomacro

# @routine 8009CCA0 MusicCmdEnd
# WHAT IT DOES: Command 0x80: ends the track and frees the channel.
# HOW: The player itself calls it too when a channel has faded out.
# Entry: the channel, the stream (not used). Exit: NULL.
.section .text.MusicCmdEnd, "ax", @progbits
.globl MusicCmdEnd
MusicCmdEnd:
    sw $a1, 0x4($sp)
    sw $zero, 0x60($a0)
    sw $zero, 0x68($a0)
    sw $zero, 0x54($a0)
    sh $zero, 0xBE($a0)
    sw $zero, 0x14($a0)
    jr $ra
     move $v0, $zero

# @routine 8009CCC0 MusicCmdWave
# WHAT IT DOES: Command 0x81: chooses the wave the next notes play.
# HOW: One byte, or two for a number of 0x80 and up.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdWave, "ax", @progbits
.globl MusicCmdWave
MusicCmdWave:
    lbu $v1, 0x0($a1)
    addiu $a1, $a1, 0x1
    andi $t6, $v1, 0x80
    beq $t6, $zero, 1f
     move $v0, $v1
    lbu $t0, 0x0($a1)
    andi $t7, $v0, 0x7F
    sll $t9, $t7, 8
    or $v1, $t9, $t0
    andi $t1, $v1, 0xFFFF
    move $v1, $t1
    addiu $a1, $a1, 0x1
1:
    sh $v1, 0xCC($a0)
    jr $ra
     move $v0, $a1

# @routine 8009CCFC MusicCmdSlideOn
# WHAT IT DOES: Command 0x82: makes each note slide up or down from the one
#   before.
# HOW: Takes how many ticks a slide lasts.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdSlideOn, "ax", @progbits
.globl MusicCmdSlideOn
MusicCmdSlideOn:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    jr $ra
     sb $t6, 0xEA($a0)

# @routine 8009CD0C MusicCmdSlideOff
# WHAT IT DOES: Command 0x83: no more slides.
# HOW: A slide of no ticks.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdSlideOff, "ax", @progbits
.globl MusicCmdSlideOff
MusicCmdSlideOff:
    sb $zero, 0xEA($a0)
    jr $ra
     move $v0, $a1

# @routine 8009CD18 MusicCmdEnvelope
# WHAT IT DOES: Command 0x84: sets the envelope, how loud a note is as it goes
#   on. Also used for a song's stored envelopes.
# HOW: Seven bytes: speed, first level, attack, peak, decay, sustain, release.
#   A time of 0 is taken as 1, as one over each time is kept.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdEnvelope, "ax", @progbits
.globl MusicCmdEnvelope
MusicCmdEnvelope:
    lbu $v1, 0x0($a1)
    addiu $a1, $a1, 0x1
    bne $v1, $zero, 1f
     lui $at, 0x3FF0                      # 1.0, a double
    li $v1, 0x1
1:
    sb $v1, 0xF4($a0)
    lbu $t6, 0x0($a1)
    mtc1 $at, $f1
    sb $t6, 0xF5($a0)
    lbu $v1, 0x1($a1)
    mtc1 $zero, $f0
    bne $v1, $zero, 2f
     addiu $a1, $a1, 0x2
    li $v1, 0x1
2:
    mtc1 $v1, $f4
    sb $v1, 0xFB($a0)
    bgez $v1, 3f
     cvt.s.w $f6, $f4
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f8
    nop
    add.s $f6, $f6, $f8
3:
    cvt.d.s $f10, $f6
    nop
    div.d $f16, $f0, $f10
    addiu $a1, $a1, 0x2
    lui $at, 0x4F80                      # 0x4F800000
    cvt.s.d $f18, $f16
    swc1 $f18, 0x30($a0)
    lbu $t7, -0x2($a1)
    nop
    sb $t7, 0xF6($a0)
    lbu $v1, -0x1($a1)
    nop
    bne $v1, $zero, 4f
     nop
    li $v1, 0x1
4:
    mtc1 $v1, $f4
    sb $v1, 0xFC($a0)
    bgez $v1, 5f
     cvt.s.w $f8, $f4
    mtc1 $at, $f6
    nop
    add.s $f8, $f8, $f6
5:
    cvt.d.s $f10, $f8
    nop
    div.d $f16, $f0, $f10
    addiu $a1, $a1, 0x2
    lui $at, 0x4F80                      # 0x4F800000
    cvt.s.d $f18, $f16
    swc1 $f18, 0x34($a0)
    lbu $t8, -0x2($a1)
    nop
    sb $t8, 0xF7($a0)
    lbu $v1, -0x1($a1)
    nop
    bne $v1, $zero, 6f
     nop
    li $v1, 0x1
6:
    mtc1 $v1, $f4
    sb $v1, 0xFD($a0)
    bgez $v1, 7f
     cvt.s.w $f6, $f4
    mtc1 $at, $f8
    nop
    add.s $f6, $f6, $f8
7:
    cvt.d.s $f10, $f6
    nop
    div.d $f16, $f0, $f10
    move $v0, $a1
    cvt.s.d $f18, $f16
    jr $ra
     swc1 $f18, 0x38($a0)

# @routine 8009CE3C MusicCmdTempo
# WHAT IT DOES: Command 0x85: sets the tempo, in beats a minute.
# HOW: For a song all its channels change together, each scaled by what was
#   asked for this one from outside. A sound effect changes alone, and there
#   the scaling is left out, a slip of the original.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdTempo, "ax", @progbits
.globl MusicCmdTempo
MusicCmdTempo:
    lbu $t6, 0x0($a1)
    li $at, 0x78
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 13
    div $zero, $t7, $at
    lui $t9, %hi(music_updates_a_second)
    lw $t9, %lo(music_updates_a_second)($t9)
    lh $t1, 0xB4($a0)
    lhu $t3, 0xBE($a0)
    addiu $a1, $a1, 0x1
    lui $a3, %hi(music_channels)
    lui $t0, %hi(channel_count)
    mflo $t8
    nop
    nop
    div $zero, $t8, $t9
    bne $t9, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $t9, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 2f
     nop
    break 6
2:
    mflo $v0
    nop
    nop
    multu $t1, $v0
    mflo $v1
    sra $t2, $v1, 7
    beq $t3, $zero, 3f
     move $v1, $t2
    sh $v0, 0xB8($a0)
    jr $ra
     move $v0, $a1
3:
    lw $t0, %lo(channel_count)($t0)
    lw $a3, %lo(music_channels)($a3)
    blez $t0, 6f
     move $a2, $zero
4:
    lw $t4, 0x54($a0)
    lw $t5, 0x54($a3)
    addiu $a2, $a2, 0x1
    bne $t4, $t5, 5f
     slt $at, $a2, $t0
    sh $v0, 0xBA($a3)
    sh $v1, 0xB8($a3)
    lui $t0, %hi(channel_count)
    lw $t0, %lo(channel_count)($t0)
    nop
    slt $at, $a2, $t0
5:
    bne $at, $zero, 4b
     addiu $a3, $a3, 0x11C
6:
    jr $ra
     move $v0, $a1

# @routine 8009CF1C MusicCmdEarlyEnd
# WHAT IT DOES: Command 0x87: lets notes go a number of ticks before they end.
# HOW: Takes the place of command 0x86.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdEarlyEnd, "ax", @progbits
.globl MusicCmdEarlyEnd
MusicCmdEarlyEnd:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    sh $zero, 0xC2($a0)
    jr $ra
     sh $t6, 0xC4($a0)

# @routine 8009CF30 MusicCmdCutoff
# WHAT IT DOES: Command 0x86: lets notes go a number of ticks after they
#   start.
# HOW: Two bytes, high first. Takes the place of command 0x87.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdCutoff, "ax", @progbits
.globl MusicCmdCutoff
MusicCmdCutoff:
    lbu $v1, 0x0($a1)
    lbu $t9, 0x1($a1)
    sll $t8, $v1, 8
    or $t1, $t8, $t9
    addiu $v0, $a1, 0x2
    sh $t1, 0xC2($a0)
    jr $ra
     sh $zero, 0xC4($a0)

# @routine 8009CF50 MusicCmdVibratoUp
# WHAT IT DOES: Command 0x88: vibrato that starts upward.
# HOW: Three bytes: the ticks before it sets in, its speed, its depth in 50ths
#   of a semitone.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdVibratoUp, "ax", @progbits
.globl MusicCmdVibratoUp
MusicCmdVibratoUp:
    lbu $t6, 0x0($a1)
    mtc1 $zero, $f16
    sb $t6, 0x105($a0)
    lbu $t7, 0x1($a1)
    addiu $a1, $a1, 0x2
    sb $t7, 0xE9($a0)
    lbu $t8, 0x0($a1)
    lui $at, 0x4F80                      # 0x4F800000
    mtc1 $t8, $f4
    bgez $t8, 1f
     cvt.s.w $f6, $f4
    mtc1 $at, $f8
    nop
    add.s $f6, $f6, $f8
1:
    lui $at, 0x4049                      # 3.140625f
    mtc1 $at, $f17
    cvt.d.s $f10, $f6
    nop
    div.d $f18, $f10, $f16
    addiu $v0, $a1, 0x1
    cvt.s.d $f4, $f18
    jr $ra
     swc1 $f4, 0x44($a0)

# @routine 8009CFAC MusicCmdVibratoDown
# WHAT IT DOES: Command 0x89: vibrato that starts downward.
# HOW: As command 0x88 with the depth turned round.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdVibratoDown, "ax", @progbits
.globl MusicCmdVibratoDown
MusicCmdVibratoDown:
    lbu $t6, 0x0($a1)
    mtc1 $zero, $f18
    sb $t6, 0x105($a0)
    lbu $t7, 0x1($a1)
    addiu $a1, $a1, 0x2
    sb $t7, 0xE9($a0)
    lbu $t8, 0x0($a1)
    lui $at, 0x4F80                      # 0x4F800000
    mtc1 $t8, $f4
    bgez $t8, 1f
     cvt.s.w $f6, $f4
    mtc1 $at, $f8
    nop
    add.s $f6, $f6, $f8
1:
    lui $at, 0x4049                      # 3.140625f
    mtc1 $at, $f19
    neg.s $f10, $f6
    cvt.d.s $f16, $f10
    nop
    div.d $f4, $f16, $f18
    addiu $v0, $a1, 0x1
    cvt.s.d $f8, $f4
    jr $ra
     swc1 $f8, 0x44($a0)

# @routine 8009D00C MusicCmdVibratoOff
# WHAT IT DOES: Command 0x8A: no more vibrato.
# HOW: A speed of 0 is off; the pitch goes back.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdVibratoOff, "ax", @progbits
.globl MusicCmdVibratoOff
MusicCmdVibratoOff:
    mtc1 $zero, $f4
    sb $zero, 0xE9($a0)
    move $v0, $a1
    jr $ra
     swc1 $f4, 0x48($a0)

# @routine 8009D020 MusicCmdFixedLength
# WHAT IT DOES: Command 0x8B: gives all notes the same length, so that none is
#   written with them.
# HOW: One byte, or two. A length of 0 turns it off.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdFixedLength, "ax", @progbits
.globl MusicCmdFixedLength
MusicCmdFixedLength:
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    slti $at, $v0, 0x80
    beq $at, $zero, 1f
     move $v1, $v0
    sh $v0, 0xC0($a0)
    jr $ra
     move $v0, $a1
1:
    andi $t6, $v1, 0x7F
    sll $t8, $t6, 8
    sh $t8, 0xC0($a0)
    lbu $t9, 0x0($a1)
    addiu $a1, $a1, 0x1
    addu $t0, $t8, $t9
    sh $t0, 0xC0($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D064 MusicCmdOwnLength
# WHAT IT DOES: Command 0x8C: the next note brings its own length.
# HOW: A mark the note reader takes away again.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdOwnLength, "ax", @progbits
.globl MusicCmdOwnLength
MusicCmdOwnLength:
    li $t6, 0x1
    sb $t6, 0xE6($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D074 MusicCmdTranspose
# WHAT IT DOES: Command 0x8D: moves all notes up or down by semitones.
# HOW: One signed byte.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdTranspose, "ax", @progbits
.globl MusicCmdTranspose
MusicCmdTranspose:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    jr $ra
     sb $t6, 0x118($a0)

# @routine 8009D084 MusicCmdNotTransposed
# WHAT IT DOES: Command 0x8E: the next note is not moved by command 0x8D.
# HOW: A mark that is taken away when the pitch is set.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdNotTransposed, "ax", @progbits
.globl MusicCmdNotTransposed
MusicCmdNotTransposed:
    li $t6, 0x1
    sb $t6, 0xE7($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D094 MusicCmdDetune
# WHAT IT DOES: Command 0x8F: detunes the channel.
# HOW: One signed byte, in 100ths of a semitone.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdDetune, "ax", @progbits
.globl MusicCmdDetune
MusicCmdDetune:
    lbu $v1, 0x0($a1)
    addiu $a1, $a1, 0x1
    andi $t6, $v1, 0x80
    beq $t6, $zero, 1f
     li $at, -0x100
    or $t7, $v1, $at
    move $v1, $t7
1:
    mtc1 $v1, $f4
    lui $at, 0x4059                      # 100.0, a double
    cvt.s.w $f6, $f4
    mtc1 $at, $f11
    mtc1 $zero, $f10
    cvt.d.s $f8, $f6
    nop
    div.d $f16, $f8, $f10
    move $v0, $a1
    cvt.s.d $f18, $f16
    jr $ra
     swc1 $f18, 0x2C($a0)

# @routine 8009D0E0 MusicCmdSongEnvelope
# WHAT IT DOES: Command 0x90: takes one of the song's stored envelopes.
# HOW: A number of one byte or two; each envelope is 7 bytes, as command 0x84
#   reads them.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdSongEnvelope, "ax", @progbits
.globl MusicCmdSongEnvelope
MusicCmdSongEnvelope:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x0($a1)
    addiu $a2, $a1, 0x1
    andi $t6, $v0, 0x80
    beq $t6, $zero, 1f
     andi $t7, $v0, 0x7F
    lbu $t9, 0x0($a2)
    sll $t8, $t7, 8
    addiu $a2, $a2, 0x1
    or $v0, $t8, $t9
1:
    lw $t0, 0x54($a0)
    sll $t2, $v0, 3
    lw $t1, 0x10($t0)
    subu $t2, $t2, $v0
    sw $a2, 0x1C($sp)
    jal MusicCmdEnvelope
     addu $a1, $t1, $t2
    lw $ra, 0x14($sp)
    lw $v0, 0x1C($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8009D138 MusicCmdEnvelopeOff
# WHAT IT DOES: Command 0x91: new notes go on with the envelope where it is.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdEnvelopeOff, "ax", @progbits
.globl MusicCmdEnvelopeOff
MusicCmdEnvelopeOff:
    li $t6, 0x1
    sb $t6, 0xE8($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D148 MusicCmdEnvelopeOn
# WHAT IT DOES: Command 0x92: each note starts the envelope again.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdEnvelopeOn, "ax", @progbits
.globl MusicCmdEnvelopeOn
MusicCmdEnvelopeOn:
    sb $zero, 0xE8($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D154 MusicCmdTriggerOff
# WHAT IT DOES: Command 0x93: new notes do not start the wave again, only its
#   pitch changes.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdTriggerOff, "ax", @progbits
.globl MusicCmdTriggerOff
MusicCmdTriggerOff:
    li $t6, 0x1
    sb $t6, 0xE5($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D164 MusicCmdTriggerOn
# WHAT IT DOES: Command 0x94: each note starts the wave.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdTriggerOn, "ax", @progbits
.globl MusicCmdTriggerOn
MusicCmdTriggerOn:
    sb $zero, 0xE5($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D170 MusicCmdLoopStart
# WHAT IT DOES: Command 0x95: starts a loop.
# HOW: One byte, how many times it plays, 0xFF for ever. The places in all
#   three streams are kept, five loops deep; a sixth is not checked for.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdLoopStart, "ax", @progbits
.globl MusicCmdLoopStart
MusicCmdLoopStart:
    lbu $v1, 0xEC($a0)
    lbu $t6, 0x0($a1)
    addu $v0, $a0, $v1
    sll $t7, $v1, 2
    addiu $a1, $a1, 0x1
    addu $a2, $a0, $t7
    sb $t6, 0x109($v0)
    sw $a1, 0x74($a2)
    lw $t8, 0x60($a0)
    sll $t2, $v1, 1
    sw $t8, 0x88($a2)
    lw $t9, 0x68($a0)
    nop
    sw $t9, 0x9C($a2)
    lbu $t0, 0xEF($a0)
    addu $a2, $a0, $t2
    sb $t0, 0x10E($v0)
    lbu $t1, 0xF0($a0)
    nop
    sb $t1, 0x113($v0)
    lhu $t3, 0xC8($a0)
    move $v0, $a1
    sh $t3, 0xCE($a2)
    lhu $t4, 0xCA($a0)
    nop
    sh $t4, 0xD8($a2)
    lbu $t5, 0xEC($a0)
    nop
    addiu $t6, $t5, 0x1
    jr $ra
     sb $t6, 0xEC($a0)

# @routine 8009D1EC MusicCmdLoopEnd
# WHAT IT DOES: Command 0x96: the end of a loop.
# HOW: Goes back to the loop's start with everything as it was there, or on
#   when it has played often enough.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdLoopEnd, "ax", @progbits
.globl MusicCmdLoopEnd
MusicCmdLoopEnd:
    lbu $v0, 0xEC($a0)
    li $at, 0xFF
    addiu $v0, $v0, -0x1
    addu $v1, $a0, $v0
    lbu $a2, 0x109($v1)
    nop
    beq $a2, $at, 1f
     addiu $t6, $a2, -0x1
    andi $t7, $t6, 0xFF
    bne $t7, $zero, 1f
     sb $t6, 0x109($v1)
    sb $v0, 0xEC($a0)
    li $v0, -0x1
1:
    bltz $v0, 2f
     sll $t8, $v0, 2
    addu $a2, $a0, $t8
    lw $t9, 0x88($a2)
    lw $a1, 0x74($a2)
    sw $t9, 0x60($a0)
    lw $t0, 0x9C($a2)
    addu $v1, $a0, $v0
    sw $t0, 0x68($a0)
    lbu $t1, 0x10E($v1)
    sll $t3, $v0, 1
    sb $t1, 0xEF($a0)
    lbu $t2, 0x113($v1)
    addu $a3, $a0, $t3
    sb $t2, 0xF0($a0)
    lhu $t4, 0xCE($a3)
    nop
    sh $t4, 0xC8($a0)
    lhu $t5, 0xD8($a3)
    nop
    sh $t5, 0xCA($a0)
2:
    jr $ra
     move $v0, $a1

# @routine 8009D27C MusicCmdWobbleOn
# WHAT IT DOES: Command 0x97: wobble, a pitch that jumps between two notes.
# HOW: Three bytes: how far in semitones, updates spent there, updates spent
#   on the note itself.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdWobbleOn, "ax", @progbits
.globl MusicCmdWobbleOn
MusicCmdWobbleOn:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x3
    sb $t6, 0x119($a0)
    lbu $t7, 0x1($a1)
    nop
    sb $t7, 0xEB($a0)
    lbu $t8, 0x2($a1)
    jr $ra
     sb $t8, 0x106($a0)

# @routine 8009D2A0 MusicCmdWobbleOff
# WHAT IT DOES: Command 0x98: no more wobble.
# HOW: No updates spent off the note.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdWobbleOff, "ax", @progbits
.globl MusicCmdWobbleOff
MusicCmdWobbleOff:
    sb $zero, 0xEB($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D2AC MusicCmdVelocityOn
# WHAT IT DOES: Command 0x99: from here on each note is followed by its
#   velocity.
# HOW: A switch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdVelocityOn, "ax", @progbits
.globl MusicCmdVelocityOn
MusicCmdVelocityOn:
    li $t6, 0x1
    sb $t6, 0xED($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D2BC MusicCmdVelocityOff
# WHAT IT DOES: Command 0x9A: notes come without a velocity.
# HOW: A switch; the default one is used.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdVelocityOff, "ax", @progbits
.globl MusicCmdVelocityOff
MusicCmdVelocityOff:
    sb $zero, 0xED($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D2C8 MusicCmdVelocity
# WHAT IT DOES: Command 0x9B: sets the velocity all notes have from here on.
# HOW: Also turns the notes' own off.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdVelocity, "ax", @progbits
.globl MusicCmdVelocity
MusicCmdVelocity:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    sb $zero, 0xED($a0)
    jr $ra
     sb $t6, 0xEE($a0)

# @routine 8009D2DC MusicCmdPan
# WHAT IT DOES: Command 0x9C: sets where the channel sounds, left to right.
# HOW: Written as 0 to 255, kept as 0 to 127.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdPan, "ax", @progbits
.globl MusicCmdPan
MusicCmdPan:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    bgez $t6, 1f
     sra $t7, $t6, 1
    addiu $at, $t6, 0x1
    sra $t7, $at, 1
1:
    jr $ra
     sb $t7, 0xF2($a0)

# @routine 8009D2FC MusicCmdSkipTwo
# WHAT IT DOES: Command 0x9D: does nothing.
# HOW: Skips the two bytes that go with it.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdSkipTwo, "ax", @progbits
.globl MusicCmdSkipTwo
MusicCmdSkipTwo:
    sw $a0, 0x0($sp)
    jr $ra
     addiu $v0, $a1, 0x2

# @routine 8009D308 MusicCmdDrumsOn
# WHAT IT DOES: Command 0x9E: notes from here on are drums.
# HOW: One byte, which of the song's drum sets. In a set each note has its own
#   wave, envelope, place and pitch.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdDrumsOn, "ax", @progbits
.globl MusicCmdDrumsOn
MusicCmdDrumsOn:
    lw $a2, 0x54($a0)
    lbu $t7, 0x0($a1)
    lw $t6, 0x14($a2)
    sll $t8, $t7, 2
    addu $t9, $t6, $t8
    lw $t0, 0x0($t9)
    addiu $v0, $a1, 0x1
    addu $v1, $t0, $a2
    jr $ra
     sw $v1, 0x70($a0)

# @routine 8009D330 MusicCmdDrumsOff
# WHAT IT DOES: Command 0x9F: notes are notes again.
# HOW: No drum set.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdDrumsOff, "ax", @progbits
.globl MusicCmdDrumsOff
MusicCmdDrumsOff:
    sw $zero, 0x70($a0)
    jr $ra
     move $v0, $a1

# @routine 8009D33C MusicCmdNothing
# WHAT IT DOES: Command 0xA0: does nothing.
# HOW: Nothing is left of it.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdNothing, "ax", @progbits
.globl MusicCmdNothing
MusicCmdNothing:
    sw $a0, 0x0($sp)
    jr $ra
     move $v0, $a1

# @routine 8009D348 MusicCmdGoto
# WHAT IT DOES: Command 0xA1: jumps to another place of the track.
# HOW: Three offsets of two bytes, high first: into the notes, the volume and
#   the bend, each from its start.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdGoto, "ax", @progbits
.globl MusicCmdGoto
MusicCmdGoto:
    lbu $v0, 0x2($a1)
    lbu $t9, 0x3($a1)
    lw $t0, 0x64($a0)
    sll $t8, $v0, 8
    lbu $v1, 0x0($a1)
    lbu $t7, 0x1($a1)
    addu $v0, $t8, $t9
    li $a2, 0x1
    addu $t1, $t0, $v0
    sw $t1, 0x60($a0)
    sh $a2, 0xC8($a0)
    lbu $v0, 0x4($a1)
    lbu $t3, 0x5($a1)
    sll $t6, $v1, 8
    lw $t4, 0x6C($a0)
    addu $v1, $t6, $t7
    sll $t2, $v0, 8
    lw $t6, 0x5C($a0)
    addu $v0, $t2, $t3
    addu $t5, $t4, $v0
    addiu $a1, $a1, 0x5
    sw $t5, 0x68($a0)
    sh $a2, 0xCA($a0)
    jr $ra
     addu $v0, $t6, $v1

# @routine 8009D3AC MusicCmdReverb
# WHAT IT DOES: Command 0xA2: sets the reverb.
# HOW: The voice is told at the next note.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdReverb, "ax", @progbits
.globl MusicCmdReverb
MusicCmdReverb:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    jr $ra
     sb $t6, 0xF3($a0)

# @routine 8009D3BC MusicCmdRandomTranspose
# WHAT IT DOES: Command 0xA3: moves the notes by a random number of semitones.
# HOW: Two bytes: the range, and what is added.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdRandomTranspose, "ax", @progbits
.globl MusicCmdRandomTranspose
MusicCmdRandomTranspose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    lbu $a0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sw $a1, 0x1C($sp)
    jal MusicRandom
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    lw $a1, 0x1C($sp)
    sb $v0, 0x118($a2)
    lb $t6, 0x118($a2)
    lbu $t7, 0x0($a1)
    addiu $v0, $a1, 0x1
    addu $t8, $t6, $t7
    sb $t8, 0x118($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009D40C MusicCmdRandomVolume
# WHAT IT DOES: Command 0xA4: a random volume.
# HOW: Two bytes: the range, and what is added.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdRandomVolume, "ax", @progbits
.globl MusicCmdRandomVolume
MusicCmdRandomVolume:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    lbu $a0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sw $a1, 0x1C($sp)
    jal MusicRandom
     sw $a2, 0x18($sp)
    lw $a1, 0x1C($sp)
    lw $a2, 0x18($sp)
    move $t6, $v0
    sb $v0, 0xEF($a2)
    lbu $t7, 0x0($a1)
    addiu $v0, $a1, 0x1
    addu $t8, $t6, $t7
    sb $t8, 0xEF($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009D45C MusicCmdRandomPan
# WHAT IT DOES: Command 0xA5: a random place, left to right.
# HOW: Two bytes: the range, and what is added.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdRandomPan, "ax", @progbits
.globl MusicCmdRandomPan
MusicCmdRandomPan:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    lbu $a0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sw $a1, 0x1C($sp)
    jal MusicRandom
     sw $a2, 0x18($sp)
    lw $a1, 0x1C($sp)
    lw $a2, 0x18($sp)
    move $t6, $v0
    sb $v0, 0xF2($a2)
    lbu $t7, 0x0($a1)
    addiu $v0, $a1, 0x1
    addu $t8, $t6, $t7
    sb $t8, 0xF2($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009D4AC MusicCmdVolume
# WHAT IT DOES: Command 0xA6: sets the volume.
# HOW: One byte. The volume stream may change it again.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdVolume, "ax", @progbits
.globl MusicCmdVolume
MusicCmdVolume:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    jr $ra
     sb $t6, 0xEF($a0)

# @routine 8009D4BC MusicCmdStartEffect
# WHAT IT DOES: Command 0xA7: starts a sound effect next to this track.
# HOW: A number of one byte or two. The effect has this channel's volume and
#   pan and also its priority, which is raised for the length of the call
#   only. The new channel gets this one's handle, so both are stopped
#   together.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdStartEffect, "ax", @progbits
.globl MusicCmdStartEffect
MusicCmdStartEffect:
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lbu $s1, 0x0($a1)
    move $s0, $a0
    slti $at, $s1, 0x80
    bne $at, $zero, 1f
     addiu $s2, $a1, 0x1
    lbu $t6, 0x0($s2)
    andi $t7, $s1, 0x7F
    sll $t8, $t7, 8
    addiu $s2, $s2, 0x1
    addu $s1, $t6, $t8
1:
    lw $v0, 0x20($s0)
    lbu $a1, 0xEF($s0)
    lbu $a2, 0xF2($s0)
    sw $v0, 0x10($sp)
    addiu $t9, $v0, 0x1
    sw $t9, 0x20($s0)
    move $a0, $s1
    jal MusicStartEffect
     move $a3, $zero
    lw $t0, 0x20($s0)
    lui $v1, %hi(music_channels)
    addiu $t1, $t0, -0x1
    bne $v0, $zero, 2f
     sw $t1, 0x20($s0)
    b 6f
     move $v0, $s2
2:
    lui $a1, %hi(channel_count)
    lw $a1, %lo(channel_count)($a1)
    lw $v1, %lo(music_channels)($v1)
    blez $a1, 5f
     move $a0, $zero
3:
    lw $t2, 0x14($v1)
    addiu $a0, $a0, 0x1
    bne $v0, $t2, 4f
     slt $at, $a0, $a1
    lw $t3, 0x14($s0)
    lui $a1, %hi(channel_count)
    sw $t3, 0x14($v1)
    lw $a1, %lo(channel_count)($a1)
    nop
    slt $at, $a0, $a1
4:
    bne $at, $zero, 3b
     addiu $v1, $v1, 0x11C
5:
    move $v0, $s2
6:
    lw $ra, 0x2C($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8009D598 MusicCmdBendRange
# WHAT IT DOES: Command 0xA8: sets how far a full pitch bend goes.
# HOW: In semitones.
# Entry: the channel, the stream. Exit: where the stream goes on.
.section .text.MusicCmdBendRange, "ax", @progbits
.globl MusicCmdBendRange
MusicCmdBendRange:
    lbu $t6, 0x0($a1)
    addiu $v0, $a1, 0x1
    jr $ra
     sb $t6, 0xF1($a0)
