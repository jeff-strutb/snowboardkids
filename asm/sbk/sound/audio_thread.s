# The thread that makes the sound: on every retrace it has the synthesizer
# write a command list, hands it to the scheduler, and gives the output the
# piece that was made before. Also here: the reading of the waves from the
# cartridge, through a set of buffers that are kept as long as they are used.

.set noreorder
.set noat
.set nomacro

# @routine 8009F810 SoundThreadSetUp
# WHAT IT DOES: Sets the sound's making up and starts its thread.
# HOW: Buffers, requests, command lists and pieces are taken from the
#   synthesizer's memory. A frame's samples are rounded up to a multiple of 16.
#   The thread is made once only, but started every time.
# Entry: the scheduler; the synthesizer's settings; the thread's priority; the
#   output's settings; how many read buffers and how large; fields a second.
#   Exit: nothing; the output's true rate goes into the settings.
.section .text.SoundThreadSetUp, "ax", @progbits
.globl SoundThreadSetUp
SoundThreadSetUp:
    addiu $sp, $sp, -0x50
    sw $s5, 0x30($sp)
    lui $at, %hi(sound_scheduler)
    lw $s5, 0x64($sp)
    sw $a0, %lo(sound_scheduler)($at)
    lui $at, %hi(wave_read_size)
    sw $s5, %lo(wave_read_size)($at)
    lui $at, %hi(wave_reader)
    lui $t6, %hi(WaveReadSetUp)
    sw $ra, 0x3C($sp)
    sw $s7, 0x38($sp)
    sw $s6, 0x34($sp)
    sw $s4, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $a2, 0x58($sp)
    sb $zero, %lo(wave_reader)($at)
    addiu $t6, $t6, %lo(WaveReadSetUp)
    sw $t6, 0x10($a1)
    lw $a0, 0x0($a3)
    move $s3, $a1
    jal osAiSetFrequency
     move $s6, $a3
    lw $s1, 0x60($sp)
    sw $v0, 0x18($s3)
    sll $t7, $s1, 2
    addu $t7, $t7, $s1
    sll $t7, $t7, 2
    lw $a2, 0x14($s3)
    sw $t7, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lui $s4, %hi(wave_read_buffers)
    addiu $s4, $s4, %lo(wave_read_buffers)
    sll $v1, $s1, 1
    sw $v0, 0x0($s4)
    sll $t8, $v1, 2
    subu $t8, $t8, $v1
    lw $a2, 0x14($s3)
    sll $t8, $t8, 3
    sw $t8, 0x10($sp)
    sw $v1, 0x44($sp)
    move $s0, $v1
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lui $at, %hi(wave_read_requests)
    sw $v0, %lo(wave_read_requests)($at)
    lw $a2, 0x14($s3)
    sll $t9, $s0, 2
    sw $t9, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lui $at, %hi(wave_read_messages)
    sw $v0, %lo(wave_read_messages)($at)
    lw $t0, 0x4($s6)
    lui $a0, %hi(sound_samples_a_frame)
    mtc1 $t0, $f4
    addiu $a0, $a0, %lo(sound_samples_a_frame)
    bgez $t0, 1f
     cvt.s.w $f6, $f4
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f8
    nop
    add.s $f6, $f6, $f8
1:
    lw $t1, 0x18($s3)
    lw $t2, 0x68($sp)
    mtc1 $t1, $f10
    mtc1 $t2, $f4
    cvt.s.w $f16, $f10
    lui $s7, %hi(sound_samples_most)
    addiu $s7, $s7, %lo(sound_samples_most)
    mul.s $f18, $f6, $f16
    move $a1, $s3
    cvt.s.w $f8, $f4
    nop
    div.s $f0, $f18, $f8
    cfc1 $t3, $31
    nop
    ori $at, $t3, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    nop
    cvt.w.s $f10, $f0
    mfc1 $v1, $f10
    ctc1 $t3, $31
    mtc1 $v1, $f6
    sw $v1, 0x0($a0)
    bgez $v1, 2f
     cvt.s.w $f16, $f6
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f4
    nop
    add.s $f16, $f16, $f4
2:
    c.lt.s $f16, $f0
    nop
    bc1f 3f
     addiu $t5, $v1, 0x1
    sw $t5, 0x0($a0)
    move $v1, $t5
3:
    andi $t6, $v1, 0xF
    beq $t6, $zero, 4f
     li $at, -0x10
    and $t7, $v1, $at
    addiu $v1, $t7, 0x10
    sw $v1, 0x0($a0)
4:
    addiu $t9, $v1, -0x10
    lui $at, %hi(sound_samples_least)
    sw $t9, %lo(sound_samples_least)($at)
    addiu $t0, $v1, 0x68
    lui $a0, %hi(music_synthesizer)
    sw $t0, 0x0($s7)
    jal alInit
     addiu $a0, $a0, %lo(music_synthesizer)
    lw $t1, 0x0($s4)
    addiu $s0, $s1, -0x1
    sw $zero, 0x4($t1)
    lw $t2, 0x0($s4)
    move $s2, $zero
    beq $s0, $zero, 6f
     sw $zero, 0x0($t2)
    move $s1, $zero
5:
    lw $t3, 0x0($s4)
    nop
    addu $a1, $s1, $t3
    jal alLink
     addiu $a0, $a1, 0x14
    lw $a2, 0x14($s3)
    sw $s5, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lw $t4, 0x0($s4)
    addiu $s2, $s2, 0x1
    addu $t5, $t4, $s1
    addiu $s1, $s1, 0x14
    bne $s2, $s0, 5b
     sw $v0, 0x10($t5)
6:
    sll $s1, $s2, 2
    addu $s1, $s1, $s2
    lw $a2, 0x14($s3)
    sw $s5, 0x10($sp)
    sll $s1, $s1, 2
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lw $t6, 0x0($s4)
    lui $s0, %hi(sound_maker)
    addu $t7, $t6, $s1
    lui $s1, %hi(sound_maker+0x8)
    sw $v0, 0x10($t7)
    addiu $s1, $s1, %lo(sound_maker+0x8)
    addiu $s0, $s0, %lo(sound_maker)
7:
    lw $t8, 0x8($s6)
    lw $a2, 0x14($s3)
    sll $t9, $t8, 3
    sw $t9, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    addiu $s0, $s0, 0x4
    sltu $at, $s0, $s1
    bne $at, $zero, 7b
     sw $v0, -0x4($s0)
    lw $t0, 0x8($s6)
    lui $at, %hi(sound_commands_most)
    lui $s0, %hi(sound_maker)
    lui $s2, %hi(sound_maker+0xC)
    addiu $s2, $s2, %lo(sound_maker+0xC)
    addiu $s0, $s0, %lo(sound_maker)
    li $s1, 0x2
    sw $t0, %lo(sound_commands_most)($at)
8:
    lw $a2, 0x14($s3)
    li $t1, 0x70
    sw $t1, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    sw $v0, 0x8($s0)
    sh $s1, 0x68($v0)
    lw $v1, 0x8($s0)
    move $a0, $zero
    sw $v1, 0x6C($v1)
    lw $t2, 0x0($s7)
    lw $a2, 0x14($s3)
    sll $t3, $t2, 2
    sw $t3, 0x10($sp)
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    lw $t4, 0x8($s0)
    addiu $s0, $s0, 0x4
    bne $s0, $s2, 8b
     sw $v0, 0x0($t4)
    lui $a0, %hi(sound_maker+0x200)
    lui $a1, %hi(sound_maker+0x218)
    addiu $a1, $a1, %lo(sound_maker+0x218)
    addiu $a0, $a0, %lo(sound_maker+0x200)
    jal osCreateMesgQueue
     li $a2, 0x8
    lui $a0, %hi(sound_maker+0x1C8)
    lui $a1, %hi(sound_maker+0x1E0)
    addiu $a1, $a1, %lo(sound_maker+0x1E0)
    addiu $a0, $a0, %lo(sound_maker+0x1C8)
    jal osCreateMesgQueue
     li $a2, 0x8
    lui $a1, %hi(wave_read_messages)
    lw $a1, %lo(wave_read_messages)($a1)
    lui $a0, %hi(wave_read_queue)
    lw $a2, 0x44($sp)
    jal osCreateMesgQueue
     addiu $a0, $a0, %lo(wave_read_queue)
    lui $s0, %hi(sound_thread_made)
    addiu $s0, $s0, %lo(sound_thread_made)
    lw $t5, 0x0($s0)
    lui $a0, %hi(sound_thread)
    bne $t5, $zero, 9f
     addiu $a0, $a0, %lo(sound_thread)
    lw $t7, 0x58($sp)
    lui $t6, %hi(wave_reader)
    addiu $t6, $t6, %lo(wave_reader)
    lui $a2, %hi(SoundThread)
    addiu $a2, $a2, %lo(SoundThread)
    sw $t6, 0x10($sp)
    li $a1, 0x3
    move $a3, $zero
    jal osCreateThread
     sw $t7, 0x14($sp)
9:
    lui $a0, %hi(sound_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(sound_thread)
    li $t8, 0x1
    lw $ra, 0x3C($sp)
    sw $t8, 0x0($s0)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    lw $s6, 0x34($sp)
    lw $s7, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8009FC0C SoundThread
# WHAT IT DOES: The sound's thread: a piece of sound for every retrace.
# HOW: As a client of the scheduler. When a piece has been handed over it waits
#   until that is made. The reset button changes nothing; a message of 10 ends
#   the thread, but nothing sends it.
# Entry: arg, not used. Exit: nothing.
.section .text.SoundThread, "ax", @progbits
.globl SoundThread
SoundThread:
    addiu $sp, $sp, -0x58
    sw $s3, 0x24($sp)
    sw $a0, 0x58($sp)
    lui $s3, %hi(sound_maker+0x1C8)
    lui $a0, %hi(sound_scheduler)
    addiu $s3, $s3, %lo(sound_maker+0x1C8)
    sw $ra, 0x3C($sp)
    sw $s0, 0x18($sp)
    lw $a0, %lo(sound_scheduler)($a0)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    move $s0, $zero
    move $a2, $s3
    jal SchedulerAddClient
     addiu $a1, $sp, 0x48
    lui $fp, %hi(sound_frame_count)
    lui $s7, %hi(sound_maker)
    lui $s2, %hi(sound_last_piece)
    addiu $s2, $s2, %lo(sound_last_piece)
    addiu $s7, $s7, %lo(sound_maker)
    addiu $fp, $fp, %lo(sound_frame_count)
    li $s6, 0xA
    li $s5, 0x3
    li $s4, 0x1
    addiu $s1, $sp, 0x50
    move $a0, $s3
1:
    move $a1, $s1
    jal osRecvMesg
     move $a2, $s4
    lw $t6, 0x50($sp)
    nop
    lh $v1, 0x0($t6)
    nop
    beq $v1, $s4, 2f
     nop
    beq $v1, $s5, 4f
     nop
    beq $v1, $s6, 3f
     nop
    b 4f
     nop
2:
    lw $t7, 0x0($fp)
    li $at, 0x3
    divu $zero, $t7, $at
    lw $a1, 0x0($s2)
    mfhi $t8
    sll $t9, $t8, 2
    addu $t0, $s7, $t9
    lw $a0, 0x8($t0)
    jal SoundMakePiece
     nop
    beq $v0, $zero, 4f
     lui $a0, %hi(sound_maker+0x200)
    addiu $a0, $a0, %lo(sound_maker+0x200)
    move $a1, $s1
    jal osRecvMesg
     move $a2, $s4
    lw $t1, 0x50($sp)
    nop
    lw $a0, 0x4($t1)
    jal SoundPieceDone
     nop
    lw $t2, 0x50($sp)
    nop
    lw $t3, 0x4($t2)
    b 4f
     sw $t3, 0x0($s2)
3:
    li $s0, 0x1
4:
    beq $s0, $zero, 1b
     move $a0, $s3
    lui $a0, %hi(music_synthesizer)
    jal alClose
     addiu $a0, $a0, %lo(music_synthesizer)
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8009FD74 SoundMakePiece
# WHAT IT DOES: Has the last piece played and the next one made.
# HOW: The next is as long as what the output still has to play leaves room
#   for, so that the two never drift apart, but not shorter than a frame less
#   16 samples. The synthesizer writes the command list, which goes to the
#   scheduler as a task.
# Entry: the piece to make; the last one, NULL at the start. Exit: 1, or 0 when
#   there was nothing to do.
.section .text.SoundMakePiece, "ax", @progbits
.globl SoundMakePiece
SoundMakePiece:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    jal WaveReadTidy
     sw $a1, 0x4C($sp)
    lw $a0, 0x0($s0)
    jal osVirtualToPhysical
     nop
    lw $v1, 0x4C($sp)
    sw $v0, 0x44($sp)
    beq $v1, $zero, 1f
     nop
    lh $a1, 0x4($v1)
    lw $a0, 0x0($v1)
    sll $t6, $a1, 2
    jal osAiSetNextBuffer
     move $a1, $t6
1:
    jal osAiGetLength
     nop
    lui $t7, %hi(sound_samples_a_frame)
    lw $t7, %lo(sound_samples_a_frame)($t7)
    srl $t8, $v0, 2
    subu $t9, $t7, $t8
    addiu $t0, $t9, 0x68
    andi $t1, $t0, 0xFFF0
    sh $t1, 0x4($s0)
    lui $v1, %hi(sound_samples_least)
    lw $v1, %lo(sound_samples_least)($v1)
    lh $a3, 0x4($s0)
    lui $t2, %hi(sound_list_next)
    sltu $at, $a3, $v1
    beq $at, $zero, 2f
     lui $a0, %hi(sound_maker)
    sh $v1, 0x4($s0)
    lh $a3, 0x4($s0)
    nop
2:
    lw $t2, %lo(sound_list_next)($t2)
    lw $a2, 0x44($sp)
    sll $t3, $t2, 2
    addu $a0, $a0, $t3
    lw $a0, %lo(sound_maker)($a0)
    jal alAudioFrame
     addiu $a1, $sp, 0x3C
    lw $t4, 0x3C($sp)
    lui $a2, %hi(sound_maker)
    addiu $a2, $a2, %lo(sound_maker)
    bne $t4, $zero, 3f
     move $v1, $v0
    b 4f
     move $v0, $zero
3:
    lui $t5, %hi(sound_maker+0x200)
    lui $a1, %hi(sound_list_next)
    addiu $t5, $t5, %lo(sound_maker+0x200)
    addiu $t6, $s0, 0x68
    addiu $a1, $a1, %lo(sound_list_next)
    sw $zero, 0x8($s0)
    sw $t5, 0x58($s0)
    sw $t6, 0x5C($s0)
    sw $zero, 0x10($s0)
    lw $t7, 0x0($a1)
    lui $v0, %hi(rsp_boot_code)
    sll $t8, $t7, 2
    addu $t9, $a2, $t8
    lw $t0, 0x0($t9)
    lui $t9, %hi(rsp_sound_program)
    sw $t0, 0x48($s0)
    lw $t1, 0x0($a1)
    addiu $v0, $v0, %lo(rsp_boot_code)
    sll $t2, $t1, 2
    addu $t3, $a2, $t2
    lw $t4, 0x0($t3)
    addiu $t9, $t9, %lo(rsp_sound_program)
    subu $t5, $v1, $t4
    sra $t6, $t5, 3
    lui $t1, %hi(rsp_sound_program)
    lui $t2, %hi(rsp_sound_data)
    sll $t7, $t6, 3
    li $t8, 0x2
    subu $t0, $t9, $v0
    addiu $t1, $t1, %lo(rsp_sound_program)
    addiu $t2, $t2, %lo(rsp_sound_data)
    li $t3, 0x800
    sw $t7, 0x4C($s0)
    sw $t8, 0x18($s0)
    sw $v0, 0x20($s0)
    sw $t0, 0x24($s0)
    sw $zero, 0x1C($s0)
    sw $t1, 0x28($s0)
    sw $t2, 0x30($s0)
    sw $t3, 0x34($s0)
    sw $zero, 0x38($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    sw $zero, 0x50($s0)
    sw $zero, 0x54($s0)
    lui $a0, %hi(sound_scheduler)
    lw $a0, %lo(sound_scheduler)($a0)
    jal SchedulerSoundQueue
     nop
    move $a0, $v0
    addiu $a1, $s0, 0x8
    jal osSendMesg
     li $a2, 0x1
    lui $t4, %hi(sound_list_next)
    lw $t4, %lo(sound_list_next)($t4)
    lui $at, %hi(sound_list_next)
    xori $t5, $t4, 0x1
    sw $t5, %lo(sound_list_next)($at)
    li $v0, 0x1
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8009FF40 SoundPieceDone
# WHAT IT DOES: Looks whether the output has run dry.
# HOW: Nothing comes of it. The mark it asks about is 1 from the start, and
#   were it 0 it would only be set to 0 again. What is left of a report.
# Entry: the piece that was made, not used. Exit: nothing.
.section .text.SoundPieceDone, "ax", @progbits
.globl SoundPieceDone
SoundPieceDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal osAiGetLength
     sw $a0, 0x18($sp)
    srl $t6, $v0, 2
    bne $t6, $zero, 1f
     lui $t7, %hi(sound_first_time)
    lw $t7, %lo(sound_first_time)($t7)
    lui $at, %hi(sound_first_time)
    bne $t7, $zero, 2f
     lw $ra, 0x14($sp)
    sw $zero, %lo(sound_first_time)($at)
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009FF80 WaveRead
# WHAT IT DOES: Gets a stretch of a wave into memory for the synthesizer.
# HOW: When a buffer has it already, that one is marked as used in this frame.
#   Else a free buffer goes on the used list in the order of the addresses and
#   a read is started, from an even address. The synthesizer's commands run
#   later, so it is not waited for. With no buffer free it hands back the
#   address of the first buffer's record instead of its data, a slip of the
#   original that gives noise but does not stop the game.
# Entry: the address in the cartridge; the size; the reader, not used.
#   Exit: where it will be, as the signal processor sees it.
.section .text.WaveRead, "ax", @progbits
.globl WaveRead
WaveRead:
    addiu $sp, $sp, -0x48
    lui $t0, %hi(wave_reader)
    addiu $t0, $t0, %lo(wave_reader)
    sw $s1, 0x28($sp)
    lw $s1, 0x4($t0)
    sw $s0, 0x24($sp)
    sw $a2, 0x50($sp)
    sw $ra, 0x2C($sp)
    move $a3, $a0
    move $a2, $zero
    beq $s1, $zero, 3f
     move $s0, $s1
    lui $a0, %hi(wave_read_size)
    lw $a0, %lo(wave_read_size)($a0)
    lui $t7, %hi(sound_frame_count)
1:
    lw $v0, 0x8($s0)
    addu $t6, $a3, $a1
    sltu $at, $a3, $v0
    bne $at, $zero, 3f
     addu $v1, $v0, $a0
    slt $at, $v1, $t6
    bne $at, $zero, 2f
     move $a2, $s0
    lw $t8, 0x10($s0)
    lw $t7, %lo(sound_frame_count)($t7)
    addu $t9, $t8, $a3
    subu $a0, $t9, $v0
    jal osVirtualToPhysical
     sw $t7, 0xC($s0)
    b 9f
     lw $ra, 0x2C($sp)
2:
    lw $s0, 0x0($s0)
    nop
    bne $s0, $zero, 1b
     nop
3:
    lw $s0, 0x8($t0)
    nop
    bne $s0, $zero, 4f
     move $a0, $s0
    jal osVirtualToPhysical
     move $a0, $s1
    b 9f
     lw $ra, 0x2C($sp)
4:
    lw $t2, 0x0($s0)
    sw $a3, 0x48($sp)
    sw $a2, 0x30($sp)
    jal alUnlink
     sw $t2, 0x8($t0)
    lw $a2, 0x30($sp)
    lw $a3, 0x48($sp)
    lui $t0, %hi(wave_reader)
    beq $a2, $zero, 5f
     addiu $t0, $t0, %lo(wave_reader)
    move $a0, $s0
    move $a1, $a2
    jal alLink
     sw $a3, 0x48($sp)
    lw $a3, 0x48($sp)
    b 8f
     andi $s1, $a3, 0x1
5:
    lw $s1, 0x4($t0)
    nop
    beq $s1, $zero, 6f
     nop
    sw $s0, 0x4($t0)
    sw $s1, 0x0($s0)
    sw $zero, 0x4($s0)
    b 7f
     sw $s0, 0x4($s1)
6:
    sw $s0, 0x4($t0)
    sw $zero, 0x0($s0)
    sw $zero, 0x4($s0)
7:
    andi $s1, $a3, 0x1
8:
    subu $a3, $a3, $s1
    sw $a3, 0x8($s0)
    lui $t3, %hi(sound_frame_count)
    lw $t3, %lo(sound_frame_count)($t3)
    lui $t1, %hi(wave_reads)
    sw $t3, 0xC($s0)
    addiu $t1, $t1, %lo(wave_reads)
    lw $t0, 0x10($s0)
    lw $v1, 0x0($t1)
    lui $t5, %hi(wave_read_requests)
    lui $t6, %hi(wave_read_size)
    sll $t4, $v1, 2
    lw $t6, %lo(wave_read_size)($t6)
    lw $t5, %lo(wave_read_requests)($t5)
    lui $t7, %hi(wave_read_queue)
    subu $t4, $t4, $v1
    sll $t4, $t4, 3
    addiu $t7, $t7, %lo(wave_read_queue)
    addiu $t8, $v1, 0x1
    sw $t8, 0x0($t1)
    sw $t7, 0x18($sp)
    move $a1, $zero
    move $a2, $zero
    sw $t0, 0x10($sp)
    sw $t0, 0x44($sp)
    sw $t6, 0x14($sp)
    jal osPiStartDma
     addu $a0, $t4, $t5
    lw $a0, 0x44($sp)
    jal osVirtualToPhysical
     nop
    addu $v0, $v0, $s1
    lw $ra, 0x2C($sp)
9:
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800A0138 WaveReadSetUp
# WHAT IT DOES: Tells the synthesizer how a voice reads its wave.
# HOW: All voices share one reader, which is set up at the first call.
# Entry: where the reader's address goes. Exit: the reading routine.
.section .text.WaveReadSetUp, "ax", @progbits
.globl WaveReadSetUp
WaveReadSetUp:
    lui $v1, %hi(wave_reader)
    addiu $v1, $v1, %lo(wave_reader)
    lbu $t6, 0x0($v1)
    lui $v0, %hi(WaveRead)
    bne $t6, $zero, 1f
     addiu $v0, $v0, %lo(WaveRead)
    sw $zero, 0x4($v1)
    lui $t7, %hi(wave_read_buffers)
    lw $t7, %lo(wave_read_buffers)($t7)
    li $t8, 0x1
    sb $t8, 0x0($v1)
    sw $t7, 0x8($v1)
1:
    jr $ra
     sw $v1, 0x0($a0)

# @routine 800A0170 WaveReadTidy
# WHAT IT DOES: Tidies the read buffers before a new frame of sound.
# HOW: Takes the messages of the last frame's reads, without waiting for any
#   that is not done, and frees each buffer that the last two frames did not
#   use.
# Entry: nothing. Exit: nothing; the frame counter is one on.
.section .text.WaveReadTidy, "ax", @progbits
.globl WaveReadTidy
WaveReadTidy:
    addiu $sp, $sp, -0x48
    sw $s4, 0x28($sp)
    lui $s4, %hi(wave_reads)
    addiu $s4, $s4, %lo(wave_reads)
    lw $t6, 0x0($s4)
    sw $s0, 0x18($sp)
    sw $ra, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    beq $t6, $zero, 2f
     move $s0, $zero
    lui $s1, %hi(wave_read_queue)
    addiu $s1, $s1, %lo(wave_read_queue)
    addiu $s2, $sp, 0x40
    move $a0, $s1
1:
    move $a1, $s2
    jal osRecvMesg
     move $a2, $zero
    lw $t7, 0x0($s4)
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $t7
    bne $at, $zero, 1b
     move $a0, $s1
2:
    lui $s2, %hi(wave_reader)
    addiu $s2, $s2, %lo(wave_reader)
    lw $s0, 0x4($s2)
    lui $s3, %hi(sound_frame_count)
    beq $s0, $zero, 7f
     addiu $s3, $s3, %lo(sound_frame_count)
3:
    lw $t9, 0xC($s0)
    lw $t8, 0x0($s3)
    lw $v0, 0x0($s0)
    addiu $t0, $t9, 0x1
    sltu $at, $t0, $t8
    beq $at, $zero, 6f
     move $s1, $v0
    lw $t1, 0x4($s2)
    nop
    bne $s0, $t1, 4f
     nop
    sw $v0, 0x4($s2)
4:
    jal alUnlink
     move $a0, $s0
    lw $a1, 0x8($s2)
    nop
    beq $a1, $zero, 5f
     nop
    jal alLink
     move $a0, $s0
    b 6f
     nop
5:
    sw $s0, 0x8($s2)
    sw $zero, 0x0($s0)
    sw $zero, 0x4($s0)
6:
    bne $s1, $zero, 3b
     move $s0, $s1
7:
    lui $s3, %hi(sound_frame_count)
    addiu $s3, $s3, %lo(sound_frame_count)
    lw $t2, 0x0($s3)
    lw $ra, 0x2C($sp)
    addiu $t3, $t2, 0x1
    sw $zero, 0x0($s4)
    sw $t3, 0x0($s3)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48
