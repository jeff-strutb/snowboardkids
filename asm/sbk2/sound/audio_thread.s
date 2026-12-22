# The sound's own thread. For every retrace it has the synthesizer write the
# list of commands for one piece of sound, hands that to the scheduler as a
# task, and has the last piece played. The waves are read from the cartridge as
# the synthesizer asks for them, into buffers that are kept while they are of
# use.

.set noreorder
.set noat
.set nomacro

# @routine 80070BD0 SoundMakerStart
# WHAT IT DOES: Sets the sound's making up and starts its thread.
# HOW: Buffers, requests, command lists and pieces are taken from the
#   synthesizer's memory. A frame's samples are rounded up to a multiple of
#   16. The thread is made once only, but started every time.
# Entry: the synthesizer's settings; the thread's priority; the output's
#   settings; how many read buffers and how large; fields a second. Exit:
#   nothing; the output's true rate goes into the settings.
.section .text.SoundMakerStart, "ax", @progbits
.globl SoundMakerStart
SoundMakerStart:
    addiu $sp, $sp, -0x48
    sw $s7, 0x3C($sp)
    lw $s7, 0x58($sp)
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $fp, 0x40($sp)
    addu $fp, $a1, $zero
    sw $s6, 0x38($sp)
    addu $s6, $a2, $zero
    sw $s5, 0x34($sp)
    addu $s5, $a3, $zero
    sw $ra, 0x44($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal osCartRomInit
     sw $s0, 0x20($sp)
    lui $at, %hi(cartridge_handle)
    jal osDriveRomInit
     sw $v0, %lo(cartridge_handle)($at)
    lui $at, %hi(wave_reader)
    sb $zero, %lo(wave_reader)($at)
    lw $v1, 0x0($s6)
    lui $at, %hi(disk_drive_handle)
    sw $v0, %lo(disk_drive_handle)($at)
    sltiu $v1, $v1, 0x5622
    lui $at, %hi(wave_buffer_size)
    sw $s7, %lo(wave_buffer_size)($at)
    bne $v1, $zero, 1f
     li $v0, 0x50
    li $v0, 0xF0
1:
    lui $at, %hi(sound_samples_extra)
    sw $v0, %lo(sound_samples_extra)($at)
    lui $v0, %hi(WaveReaderMake)
    addiu $v0, $v0, %lo(WaveReaderMake)
    sw $v0, 0x10($s3)
    jal osAiSetFrequency
     lw $a0, 0x0($s6)
    addu $a0, $zero, $zero
    sw $v0, 0x18($s3)
    sll $v0, $s5, 2
    addu $v0, $v0, $s5
    sll $v0, $v0, 2
    sw $v0, 0x10($sp)
    lw $a2, 0x14($s3)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    addu $a0, $zero, $zero
    sll $v1, $s5, 1
    addu $v1, $v1, $s5
    sll $v1, $v1, 4
    sw $v1, 0x10($sp)
    lw $a2, 0x14($s3)
    addu $a1, $zero, $zero
    lui $at, %hi(wave_buffers)
    sw $v0, %lo(wave_buffers)($at)
    jal alHeapDBAlloc
     li $a3, 0x1
    addu $a0, $zero, $zero
    sll $v1, $s5, 3
    sw $v1, 0x10($sp)
    lw $a2, 0x14($s3)
    addu $a1, $zero, $zero
    lui $at, %hi(wave_requests)
    sw $v0, %lo(wave_requests)($at)
    jal alHeapDBAlloc
     li $a3, 0x1
    lw $v1, 0x4($s6)
    lui $at, %hi(wave_messages)
    sw $v0, %lo(wave_messages)($at)
    mtc1 $v1, $f2
    nop
    cvt.d.w $f2, $f2
    bgezl $v1, 2f
     cvt.s.d $f0, $f2
    lui $at, %hi(D_8009EA60)
    ldc1 $f0, %lo(D_8009EA60)($at)       # 4294967296.0
    add.d $f2, $f2, $f0
    cvt.s.d $f0, $f2
2:
    lwc1 $f2, 0x18($s3)
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    lwc1 $f2, 0x5C($sp)
    cvt.s.w $f2, $f2
    div.s $f4, $f0, $f2
    trunc.w.s $f0, $f4
    mfc1 $v1, $f0
    lui $at, %hi(sound_samples)
    sw $v1, %lo(sound_samples)($at)
    mtc1 $v1, $f2
    nop
    cvt.d.w $f2, $f2
    bgezl $v1, 3f
     cvt.s.d $f0, $f2
    lui $at, %hi(D_8009EA68)
    ldc1 $f0, %lo(D_8009EA68)($at)       # 4294967296.0
    add.d $f2, $f2, $f0
    cvt.s.d $f0, $f2
3:
    c.lt.s $f0, $f4
    nop
    nop
    bc1f 4f
     addiu $v0, $v1, 0x1
    lui $at, %hi(sound_samples)
    sw $v0, %lo(sound_samples)($at)
4:
    lui $v1, %hi(sound_samples)
    lw $v1, %lo(sound_samples)($v1)
    andi $v0, $v1, 0xF
    beq $v0, $zero, 5f
     li $v0, -0x10
    and $v0, $v1, $v0
    addiu $v0, $v0, 0x10
    lui $at, %hi(sound_samples)
    sw $v0, %lo(sound_samples)($at)
5:
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    lui $v0, %hi(sound_samples)
    lw $v0, %lo(sound_samples)($v0)
    lui $a2, %hi(sound_samples_extra)
    lw $a2, %lo(sound_samples_extra)($a2)
    addiu $v1, $v0, -0x10
    addu $v0, $v0, $a2
    addiu $v0, $v0, 0x10
    lui $at, %hi(sound_samples_least)
    sw $v1, %lo(sound_samples_least)($at)
    lui $at, %hi(sound_samples_room)
    sw $v0, %lo(sound_samples_room)($at)
    jal SynthesizerStart
     addu $a1, $s3, $zero
    lui $v0, %hi(wave_buffers)
    lw $v0, %lo(wave_buffers)($v0)
    sw $zero, 0x4($v0)
    sw $zero, 0x0($v0)
    addiu $v0, $s5, -0x1
    beq $v0, $zero, 7f
     addu $s1, $zero, $zero
    addu $s4, $v0, $zero
    li $s2, 0x14
    addu $s0, $zero, $zero
6:
    lui $a1, %hi(wave_buffers)
    lw $a1, %lo(wave_buffers)($a1)
    addu $a0, $a1, $s2
    jal alLink
     addu $a1, $a1, $s0
    addu $a0, $zero, $zero
    sw $s7, 0x10($sp)
    lw $a2, 0x14($s3)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lui $v1, %hi(wave_buffers)
    lw $v1, %lo(wave_buffers)($v1)
    addiu $s1, $s1, 0x1
    addiu $s2, $s2, 0x14
    addu $v1, $s0, $v1
    sw $v0, 0x10($v1)
    sltu $v0, $s1, $s4
    bne $v0, $zero, 6b
     addiu $s0, $s0, 0x14
7:
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    sw $s7, 0x10($sp)
    lw $a2, 0x14($s3)
    lui $s0, %hi(sound_maker)
    addiu $s0, $s0, %lo(sound_maker)
    jal alHeapDBAlloc
     li $a3, 0x1
    lui $a0, %hi(wave_buffers)
    lw $a0, %lo(wave_buffers)($a0)
    sll $v1, $s1, 2
    addu $v1, $v1, $s1
    addu $s1, $zero, $zero
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    sw $v0, 0x10($v1)
8:
    lw $v0, 0x8($s6)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    sll $v0, $v0, 3
    sw $v0, 0x10($sp)
    lw $a2, 0x14($s3)
    li $a3, 0x1
    jal alHeapDBAlloc
     addiu $s1, $s1, 0x1
    sw $v0, 0x0($s0)
    sltiu $v0, $s1, 0x2
    bne $v0, $zero, 8b
     addiu $s0, $s0, 0x4
    addu $s1, $zero, $zero
    li $s4, 0x70
    lw $v0, 0x8($s6)
    li $s2, 0x9
    lui $s0, %hi(sound_maker+0x8)
    addiu $s0, $s0, %lo(sound_maker+0x8)
    lui $at, %hi(sound_commands_room)
    sw $v0, %lo(sound_commands_room)($at)
9:
    addu $a0, $zero, $zero
    sw $s4, 0x10($sp)
    lw $a2, 0x14($s3)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    sw $v0, 0x0($s0)
    sh $s2, 0x50($v0)
    lui $v0, %hi(sound_samples_room)
    lw $v0, %lo(sound_samples_room)($v0)
    lw $v1, 0x0($s0)
    addu $a0, $zero, $zero
    sll $v0, $v0, 2
    sw $v1, 0x54($v1)
    sw $v0, 0x10($sp)
    lw $a2, 0x14($s3)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lw $v1, 0x0($s0)
    addiu $s1, $s1, 0x1
    sw $v0, 0x0($v1)
    sltiu $v0, $s1, 0x4
    bne $v0, $zero, 9b
     addiu $s0, $s0, 0x4
    lui $s0, %hi(sound_maker+0x200)
    addiu $s0, $s0, %lo(sound_maker+0x200)
    addu $a0, $s0, $zero
    addiu $a1, $s0, 0x18
    jal osCreateMesgQueue
     li $a2, 0x8
    addiu $a0, $s0, -0x38
    addiu $a1, $s0, -0x20
    jal osCreateMesgQueue
     li $a2, 0x8
    lui $a1, %hi(wave_messages)
    lw $a1, %lo(wave_messages)($a1)
    lui $a0, %hi(wave_queue)
    addiu $a0, $a0, %lo(wave_queue)
    jal osCreateMesgQueue
     sll $a2, $s5, 1
    lui $v0, %hi(sound_thread_made)
    lw $v0, %lo(sound_thread_made)($v0)
    bne $v0, $zero, 10f
     addiu $a0, $s0, -0x1E8
    li $a1, 0x3
    lui $a2, %hi(SoundMakerThread)
    addiu $a2, $a2, %lo(SoundMakerThread)
    addu $a3, $zero, $zero
    lui $v0, %hi(wave_reader)
    addiu $v0, $v0, %lo(wave_reader)
    sw $v0, 0x10($sp)
    jal osCreateThread
     sw $fp, 0x14($sp)
10:
    jal osStartThread
     addiu $a0, $s0, -0x1E8
    li $v0, 0x1
    lui $at, %hi(sound_thread_made)
    sw $v0, %lo(sound_thread_made)($at)
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80071000 SoundMakerThread
# WHAT IT DOES: The sound's thread: a piece of sound for every retrace.
# HOW: As a client of the scheduler. After each message it takes one more
#   that may have come in the meantime, so that it does not run behind. When
#   a piece has been handed over it waits until that is made. Nothing ends
#   the loop, though what is done after it is there.
# Entry: arg, not used. Exit: never.
.section .text.SoundMakerThread, "ax", @progbits
.globl SoundMakerThread
SoundMakerThread:
    addiu $sp, $sp, -0x40
    sw $s3, 0x34($sp)
    addu $s3, $zero, $zero
    addiu $a0, $sp, 0x10
    sw $s0, 0x28($sp)
    lui $s0, %hi(sound_maker+0x1C8)
    addiu $s0, $s0, %lo(sound_maker+0x1C8)
    addu $a1, $s0, $zero
    li $a2, 0x1
    sw $ra, 0x38($sp)
    sw $s2, 0x30($sp)
    jal SchedulerAddClient
     sw $s1, 0x2C($sp)
    li $s2, 0x5
    addiu $s1, $s0, -0x1C0
    addu $a0, $s0, $zero
1:
    addiu $a1, $sp, 0x20
    jal osRecvMesg
     li $a2, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     addu $a2, $zero, $zero
    lhu $v0, 0x20($sp)
    bne $v0, $s2, 2f
     nop
    lui $v0, %hi(sound_frame)
    lw $v0, %lo(sound_frame)($v0)
    lui $a1, %hi(sound_piece_last)
    lw $a1, %lo(sound_piece_last)($a1)
    andi $v0, $v0, 0x3
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    jal SoundPieceMake
     lw $a0, 0x0($v0)
    beq $v0, $zero, 2f
     addiu $a0, $s0, 0x38
    addiu $a1, $sp, 0x24
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x24($sp)
    jal SoundPieceCheck
     lw $a0, 0x4($v0)
    lw $v0, 0x24($sp)
    lw $v0, 0x4($v0)
    lui $at, %hi(sound_piece_last)
    sw $v0, %lo(sound_piece_last)($at)
2:
    beq $s3, $zero, 1b
     addu $a0, $s0, $zero
    lui $a0, %hi(sound_synthesizer)
    jal alClose
     addiu $a0, $a0, %lo(sound_synthesizer)
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800710EC SoundPieceMake
# WHAT IT DOES: Has the last piece played and the next one made.
# HOW: The next is as long as what the output still has to play leaves room
#   for, so that the two never drift apart, but not shorter than a frame less
#   16 samples. The synthesizer writes the command list, which goes to the
#   scheduler as a task.
# Entry: the piece to make; the last one, NULL at the start. Exit: 1, or 0
#   when there was nothing to do.
.section .text.SoundPieceMake, "ax", @progbits
.globl SoundPieceMake
SoundPieceMake:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x24($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x2C($sp)
    jal WaveReaderTidy
     sw $s2, 0x28($sp)
    lw $a0, 0x0($s0)
    jal osVirtualToPhysical
     nop
    beq $s1, $zero, 1f
     addu $s2, $v0, $zero
    lh $a1, 0x4($s1)
    lw $a0, 0x0($s1)
    jal osAiSetNextBuffer
     sll $a1, $a1, 2
1:
    jal osAiGetLength
     nop
    lui $v1, %hi(sound_samples)
    lw $v1, %lo(sound_samples)($v1)
    lui $a0, %hi(sound_samples_extra)
    lw $a0, %lo(sound_samples_extra)($a0)
    srl $v0, $v0, 2
    subu $v1, $v1, $v0
    addu $v1, $v1, $a0
    lui $v0, %hi(sound_samples_least)
    lw $v0, %lo(sound_samples_least)($v0)
    addiu $v1, $v1, 0x10
    andi $v1, $v1, 0xFFF0
    sh $v1, 0x4($s0)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sltu $v1, $v1, $v0
    bnel $v1, $zero, 2f
     sh $v0, 0x4($s0)
2:
    lui $v0, %hi(sound_list_now)
    lw $v0, %lo(sound_list_now)($v0)
    lh $a3, 0x4($s0)
    sll $v0, $v0, 2
    lui $a0, %hi(sound_maker)
    addu $a0, $a0, $v0
    lw $a0, %lo(sound_maker)($a0)
    addiu $a1, $sp, 0x10
    jal alAudioFrame
     addu $a2, $s2, $zero
    lw $v1, 0x10($sp)
    lui $s1, %hi(sound_maker)
    addiu $s1, $s1, %lo(sound_maker)
    beq $v1, $zero, 3f
     addu $a2, $v0, $zero
    lui $v1, %hi(sound_list_now)
    lw $v1, %lo(sound_list_now)($v1)
    addiu $v0, $s1, 0x200
    sw $v0, 0x48($s0)
    addiu $v0, $s0, 0x50
    sw $v0, 0x4C($s0)
    sll $v1, $v1, 2
    addu $v1, $v1, $s1
    lw $v0, 0x0($v1)
    addiu $a0, $s0, 0x8
    sw $v0, 0x38($s0)
    lw $a1, 0x0($v1)
    li $v0, 0x2
    lui $v1, %hi(rspbootTextStart)
    addiu $v1, $v1, %lo(rspbootTextStart)
    sw $v0, 0x8($s0)
    lui $v0, %hi(aspMainTextStart)
    addiu $v0, $v0, %lo(aspMainTextStart)
    subu $v0, $v0, $v1
    sw $v0, 0x14($s0)
    lui $v0, %hi(aspMainTextStart)
    addiu $v0, $v0, %lo(aspMainTextStart)
    sw $v0, 0x18($s0)
    lui $v0, %hi(sound_program_data)
    addiu $v0, $v0, %lo(sound_program_data)
    sw $v0, 0x20($s0)
    li $v0, 0x800
    sw $v1, 0x10($s0)
    sw $zero, 0xC($s0)
    sw $v0, 0x24($s0)
    sw $zero, 0x28($s0)
    sw $zero, 0x2C($s0)
    sw $zero, 0x30($s0)
    sw $zero, 0x34($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    subu $a1, $a2, $a1
    sra $a1, $a1, 3
    sll $a1, $a1, 3
    jal SchedulerSendSound
     sw $a1, 0x3C($s0)
    lui $v1, %hi(sound_list_now)
    lw $v1, %lo(sound_list_now)($v1)
    xori $v1, $v1, 0x1
    lui $at, %hi(sound_list_now)
    sw $v1, %lo(sound_list_now)($at)
    j 4f
     li $v0, 0x1
3:
    addu $v0, $zero, $zero
4:
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80071294 SoundPieceCheck
# WHAT IT DOES: Looks whether the output has run dry.
# HOW: Nothing comes of it. The mark it asks about is 1 from the start, and
#   were it 0 it would only be set to 0 again. What is left of a report.
# Entry: the piece that was made, not used. Exit: nothing.
.section .text.SoundPieceCheck, "ax", @progbits
.globl SoundPieceCheck
SoundPieceCheck:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal osAiGetLength
     nop
    srl $v0, $v0, 2
    bne $v0, $zero, 1f
     nop
    lui $v0, %hi(audio_never_waits)
    lw $v0, %lo(audio_never_waits)($v0)
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(audio_never_waits)
    sw $zero, %lo(audio_never_waits)($at)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800712D4 WaveRead
# WHAT IT DOES: Gets a stretch of a wave into memory for the synthesizer.
# HOW: A wave can also lie in the disk drive's ROM, and with WAVES_IN_MEMORY
#   nothing is read at all. When a buffer has the stretch already, that one
#   is marked as used in this frame. Else a free buffer goes on the used list
#   in the order of the addresses and a read is started, from an even
#   address. The synthesizer's commands run later, so it is not waited for.
#   With no buffer free it hands back the address of the first buffer's
#   record instead of its data, a slip of the original that gives noise but
#   does not stop the game.
# Entry: the address in the cartridge; the size; the reader, not used. Exit:
#   where it will be, as the signal processor sees it.
.section .text.WaveRead, "ax", @progbits
.globl WaveRead
WaveRead:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    lui $v1, 0xFF00                      # 0xFF000000
    and $v0, $s2, $v1
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    bne $v0, $v1, 1f
     sw $s0, 0x10($sp)
    lui $s3, %hi(disk_drive_handle)
    lw $s3, %lo(disk_drive_handle)($s3)
    lui $v0, 0xFF                        # 0x00FFFFFF
    ori $v0, $v0, 0xFFFF
    and $s2, $s2, $v0
    lui $v0, 0x14                        # 0x00140000
    j 3f
     addu $s2, $s2, $v0
1:
    lui $v0, %hi(player_flags)
    lw $v0, %lo(player_flags)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     nop
    jal osVirtualToPhysical
     addu $a0, $s2, $zero
    j 11f
     nop
2:
    lui $s3, %hi(cartridge_handle)
    lw $s3, %lo(cartridge_handle)($s3)
3:
    lui $s1, %hi(wave_reader+0x4)
    lw $s1, %lo(wave_reader+0x4)($s1)
    addu $s0, $zero, $zero
    beq $s1, $zero, 5f
     addu $a1, $s2, $a1
    lui $a0, %hi(wave_buffer_size)
    lw $a0, %lo(wave_buffer_size)($a0)
4:
    lw $v0, 0x8($s1)
    addu $v1, $v0, $a0
    sltu $v0, $s2, $v0
    bne $v0, $zero, 5f
     slt $v0, $v1, $a1
    beq $v0, $zero, 8f
     addu $s0, $s1, $zero
    lw $s1, 0x0($s1)
    bne $s1, $zero, 4b
     nop
5:
    lui $v1, %hi(wave_reader+0x8)
    addiu $v1, $v1, %lo(wave_reader+0x8)
    lw $s1, 0x0($v1)
    bne $s1, $zero, 6f
     addu $a0, $s1, $zero
    lui $a0, %hi(wave_reader+0x4)
    jal osVirtualToPhysical
     lw $a0, %lo(wave_reader+0x4)($a0)
    j 11f
     nop
6:
    lw $v0, 0x0($s1)
    jal alUnlink
     sw $v0, 0x0($v1)
    beq $s0, $zero, 7f
     addu $a0, $s1, $zero
    jal alLink
     addu $a1, $s0, $zero
    j 10f
     nop
7:
    lui $a1, %hi(wave_reader+0x4)
    lw $a1, %lo(wave_reader+0x4)($a1)
    beq $a1, $zero, 9f
     addu $s0, $a1, $zero
    lui $at, %hi(wave_reader+0x4)
    sw $s1, %lo(wave_reader+0x4)($at)
    sw $s0, 0x0($s1)
    sw $zero, 0x4($s1)
    j 10f
     sw $s1, 0x4($s0)
8:
    lw $a0, 0x10($s1)
    lw $v0, 0x8($s1)
    lui $v1, %hi(sound_frame)
    lw $v1, %lo(sound_frame)($v1)
    addu $a0, $a0, $s2
    subu $a0, $a0, $v0
    jal osVirtualToPhysical
     sw $v1, 0xC($s1)
    j 11f
     nop
9:
    lui $at, %hi(wave_reader+0x4)
    sw $s1, %lo(wave_reader+0x4)($at)
    sw $zero, 0x0($s1)
    sw $zero, 0x4($s1)
10:
    lui $v0, %hi(sound_frame)
    lw $v0, %lo(sound_frame)($v0)
    lui $v1, %hi(wave_reads)
    lw $v1, %lo(wave_reads)($v1)
    lui $a1, %hi(wave_requests)
    lw $a1, %lo(wave_requests)($a1)
    andi $s0, $s2, 0x1
    subu $s2, $s2, $s0
    sw $s2, 0x8($s1)
    sw $v0, 0xC($s1)
    lw $s1, 0x10($s1)
    addu $a0, $s3, $zero
    addiu $v0, $v1, 0x1
    lui $at, %hi(wave_reads)
    sw $v0, %lo(wave_reads)($at)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    sb $zero, 0x2($a1)
    lui $v1, %hi(wave_buffer_size)
    lw $v1, %lo(wave_buffer_size)($v1)
    addu $a2, $zero, $zero
    lui $v0, %hi(wave_queue)
    addiu $v0, $v0, %lo(wave_queue)
    sw $v0, 0x4($a1)
    sw $s2, 0xC($a1)
    sw $s1, 0x8($a1)
    jal osEPiStartDma
     sw $v1, 0x10($a1)
    jal osVirtualToPhysical
     addu $a0, $s1, $zero
    addu $v0, $v0, $s0
11:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800714D8 WaveReaderMake
# WHAT IT DOES: Tells the synthesizer how a voice reads its wave.
# HOW: All voices share one reader, which is set up at the first call.
# Entry: where the reader's address goes. Exit: the reading routine.
.section .text.WaveReaderMake, "ax", @progbits
.globl WaveReaderMake
WaveReaderMake:
    lui $a1, %hi(wave_reader)
    addiu $a1, $a1, %lo(wave_reader)
    lbu $v0, 0x0($a1)
    bne $v0, $zero, 1f
     li $v0, 0x1
    lui $v1, %hi(wave_buffers)
    lw $v1, %lo(wave_buffers)($v1)
    lui $at, %hi(wave_reader+0x4)
    sw $zero, %lo(wave_reader+0x4)($at)
    sb $v0, 0x0($a1)
    lui $at, %hi(wave_reader+0x8)
    sw $v1, %lo(wave_reader+0x8)($at)
1:
    lui $v0, %hi(WaveRead)
    addiu $v0, $v0, %lo(WaveRead)
    jr $ra
     sw $a1, 0x0($a0)

# @routine 80071518 WaveReaderTidy
# WHAT IT DOES: Tidies the read buffers before a new frame of sound.
# HOW: Takes the messages of the last frame's reads, without waiting for any
#   that is not done, and frees each buffer that the last two frames did not
#   use.
# Entry: nothing. Exit: nothing; the frame counter is one on.
.section .text.WaveReaderTidy, "ax", @progbits
.globl WaveReaderTidy
WaveReaderTidy:
    lui $v0, %hi(wave_reads)
    lw $v0, %lo(wave_reads)($v0)
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    beq $v0, $zero, 2f
     sw $s1, 0x24($sp)
1:
    lui $a0, %hi(wave_queue)
    addiu $a0, $a0, %lo(wave_queue)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     addu $a2, $zero, $zero
    lui $v0, %hi(wave_reads)
    lw $v0, %lo(wave_reads)($v0)
    addiu $s0, $s0, 0x1
    sltu $v0, $s0, $v0
    bne $v0, $zero, 1b
     nop
2:
    lui $v0, %hi(wave_reader+0x4)
    addiu $v0, $v0, %lo(wave_reader+0x4)
    lw $s0, 0x0($v0)
    beq $s0, $zero, 7f
     nop
    addu $s2, $v0, $zero
3:
    lw $v0, 0xC($s0)
    lui $v1, %hi(sound_frame)
    lw $v1, %lo(sound_frame)($v1)
    lw $s1, 0x0($s0)
    addiu $v0, $v0, 0x1
    sltu $v0, $v0, $v1
    beql $v0, $zero, 6f
     addu $s0, $s1, $zero
    lw $v0, 0x0($s2)
    beql $v0, $s0, 4f
     sw $s1, 0x0($s2)
4:
    jal alUnlink
     addu $a0, $s0, $zero
    lw $a1, 0x4($s2)
    beql $a1, $zero, 5f
     sw $s0, 0x4($s2)
    jal alLink
     addu $a0, $s0, $zero
    j 6f
     addu $s0, $s1, $zero
5:
    sw $zero, 0x0($s0)
    sw $zero, 0x4($s0)
    addu $s0, $s1, $zero
6:
    bne $s0, $zero, 3b
     nop
7:
    lui $v0, %hi(sound_frame)
    lw $v0, %lo(sound_frame)($v0)
    lui $at, %hi(wave_reads)
    sw $zero, %lo(wave_reads)($at)
    addiu $v0, $v0, 0x1
    lui $at, %hi(sound_frame)
    sw $v0, %lo(sound_frame)($at)
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30
