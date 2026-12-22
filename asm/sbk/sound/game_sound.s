# What the game asks of the music player: the song that plays, a queue of
# sounds that take turns on the player's channels, and the sounds that go on
# and on for each rider. The player runs in a thread of its own; it is stopped
# while its handles are looked through.

.set noreorder
.set noat
.set nomacro

# @routine 80071830 SoundInit
# WHAT IT DOES: Starts the music player and empties everything here.
# HOW: Clears the song, the voices, the queue and the riders' sounds, takes
#   0x80000 bytes for the player and 0x10000 for a song, loads the bank, and
#   hands it all over: 24 channels, 22050 a second.
# Entry: nothing. Exit: nothing.
.section .text.SoundInit, "ax", @progbits
.globl SoundInit
SoundInit:
    lui $at, %hi(song_request)
    sw $zero, %lo(song_request)($at)
    lui $at, %hi(song_request_arg)
    sw $zero, %lo(song_request_arg)($at)
    lui $at, %hi(song_halted)
    li $t6, 0x1
    sw $t6, %lo(song_halted)($at)
    lui $at, %hi(song_handle)
    sw $zero, %lo(song_handle)($at)
    addiu $sp, $sp, -0x70
    lui $at, %hi(song_wanted)
    li $t7, -0x1
    lui $v1, %hi(voice_free_stack)
    lui $v0, %hi(voices)
    lui $a0, %hi(voice_first)
    sw $ra, 0x14($sp)
    sw $t7, %lo(song_wanted)($at)
    addiu $a0, $a0, %lo(voice_first)
    addiu $v0, $v0, %lo(voices)
    addiu $v1, $v1, %lo(voice_free_stack)
1:
    sw $v0, 0x0($v1)
    addiu $v0, $v0, 0x10
    sltu $at, $v0, $a0
    bne $at, $zero, 1b
     addiu $v1, $v1, 0x4
    li $t8, 0xD
    lui $at, %hi(voice_free_count)
    sw $t8, %lo(voice_free_count)($at)
    lui $at, %hi(sound_next_full)
    sb $zero, %lo(sound_next_full)($at)
    lui $at, %hi(sound_queue_head)
    sw $zero, %lo(sound_queue_head)($at)
    lui $at, %hi(sound_queue_tail)
    sw $zero, %lo(sound_queue_tail)($at)
    lui $at, %hi(voice_first)
    sw $zero, %lo(voice_first)($at)
    lui $at, %hi(voice_last)
    sw $zero, %lo(voice_last)($at)
    lui $at, %hi(rider_second_sounds)
    sw $zero, %lo(rider_second_sounds)($at)
    lui $at, %hi(rider_first_sounds)
    sw $zero, %lo(rider_first_sounds)($at)
    lui $at, %hi(rider_first_sound_ids)
    sh $zero, %lo(rider_first_sound_ids)($at)
    lui $at, %hi(rider_second_sounds+0x4)
    sw $zero, %lo(rider_second_sounds+0x4)($at)
    lui $at, %hi(rider_first_sounds+0x4)
    sw $zero, %lo(rider_first_sounds+0x4)($at)
    lui $at, %hi(rider_first_sound_ids+0x2)
    sh $zero, %lo(rider_first_sound_ids+0x2)($at)
    lui $at, %hi(rider_second_sounds+0x8)
    sw $zero, %lo(rider_second_sounds+0x8)($at)
    lui $at, %hi(rider_first_sounds+0x8)
    sw $zero, %lo(rider_first_sounds+0x8)($at)
    lui $at, %hi(rider_first_sound_ids+0x4)
    sh $zero, %lo(rider_first_sound_ids+0x4)($at)
    lui $at, %hi(rider_second_sounds+0xC)
    sw $zero, %lo(rider_second_sounds+0xC)($at)
    lui $at, %hi(rider_first_sounds+0xC)
    sw $zero, %lo(rider_first_sounds+0xC)($at)
    lui $at, %hi(rider_first_sound_ids+0x6)
    sh $zero, %lo(rider_first_sound_ids+0x6)($at)
    lui $at, %hi(place_sound)
    sw $zero, %lo(place_sound)($at)
    jal MemoryTake
     lui $a0, 0x8                         # 0x00080000
    lui $at, %hi(loaded_blocks+0x6)
    lui $a0, 0x27                        # 0x00270000
    lui $a1, 0x28                        # 0x00280000
    sh $v0, %lo(loaded_blocks+0x6)($at)
    addiu $a1, $a1, -0x1D70
    addiu $a0, $a0, 0x5A90
    jal FileLoadPacked
     li $a2, 0x4
    jal MemoryTake
     lui $a0, 0x1                         # 0x00010000
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    lui $t0, %hi(main_scheduler)
    li $t9, 0x18
    addiu $t0, $t0, %lo(main_scheduler)
    li $t1, 0x6E
    lh $a0, 0x6($v1)
    sh $v0, 0xA($v1)
    sw $t9, 0x2C($sp)
    sw $t0, 0x30($sp)
    jal MemoryAddress
     sw $t1, 0x34($sp)
    lui $a0, %hi(loaded_blocks+0x8)
    lui $t2, 0x8                         # 0x00080000
    lh $a0, %lo(loaded_blocks+0x8)($a0)
    sw $v0, 0x38($sp)
    jal MemoryAddress
     sw $t2, 0x3C($sp)
    lui $t3, 0x28                        # 0x00280000
    addiu $t3, $t3, -0x1D70
    sw $t3, 0x44($sp)
    lui $t4, %hi(music_wave_key_table)
    lui $t5, %hi(music_wave_detune_table)
    lui $t6, %hi(effect_track_table)
    lui $t7, %hi(effect_priority_table)
    addiu $t4, $t4, %lo(music_wave_key_table)
    addiu $t5, $t5, %lo(music_wave_detune_table)
    addiu $t6, $t6, %lo(effect_track_table)
    addiu $t7, $t7, %lo(effect_priority_table)
    li $t8, 0x100
    li $t9, 0x5622
    li $t0, 0x2000
    li $t1, 0x1
    li $t2, 0x20
    li $t3, 0x1000
    sw $v0, 0x40($sp)
    sw $t4, 0x48($sp)
    sw $t5, 0x4C($sp)
    sw $t6, 0x50($sp)
    sw $t7, 0x54($sp)
    sw $t8, 0x58($sp)
    sw $t9, 0x5C($sp)
    sw $t0, 0x60($sp)
    sw $t1, 0x64($sp)
    sw $t2, 0x68($sp)
    sw $t3, 0x6C($sp)
    jal MusicSetUp
     addiu $a0, $sp, 0x2C
    li $a0, 0x1
    jal MusicSetKindVolume
     li $a1, 0x7FFF
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x70
    jr $ra
     nop

# @routine 80071A3C SongHalt
# WHAT IT DOES: Tells the song to stop, once.
# HOW: By its handle, if there is one.
# Entry: how slowly it fades. Exit: nothing.
.section .text.SongHalt, "ax", @progbits
.globl SongHalt
SongHalt:
    lui $t6, %hi(song_halted)
    lw $t6, %lo(song_halted)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 2f
     move $a1, $a0
    lui $a0, %hi(song_handle)
    lw $a0, %lo(song_handle)($a0)
    nop
    beq $a0, $zero, 1f
     li $t7, 0x1
    jal MusicStop
     nop
    li $t7, 0x1
1:
    lui $at, %hi(song_halted)
    sw $t7, %lo(song_halted)($at)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80071A8C SongLoadAndStart
# WHAT IT DOES: Loads a song and starts it, or makes the one that plays stop
#   first.
# HOW: Copies it from the cartridge to its block. One song is played louder
#   than all the others.
# Entry: the song. Exit: 0 when it plays, 1 to try again.
.section .text.SongLoadAndStart, "ax", @progbits
.globl SongLoadAndStart
SongLoadAndStart:
    lui $t6, %hi(song_handle)
    lw $t6, %lo(song_handle)($t6)
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    bne $t6, $zero, 3f
     sw $a0, 0x28($sp)
    move $t8, $a0
    lui $t0, %hi(song_table)
    addiu $t0, $t0, %lo(song_table)
    sll $t9, $t8, 3
    addu $s0, $t9, $t0
    lw $t1, 0x4($s0)
    lw $t2, 0x0($s0)
    lui $a0, %hi(loaded_blocks+0xA)
    lh $a0, %lo(loaded_blocks+0xA)($a0)
    subu $t3, $t1, $t2
    jal MemoryAddress
     sw $t3, 0x24($sp)
    lw $a0, 0x0($s0)
    lw $a2, 0x24($sp)
    jal CartRead
     move $a1, $v0
    lui $a0, %hi(loaded_blocks+0xA)
    lh $a0, %lo(loaded_blocks+0xA)($a0)
    jal MemoryAddress
     nop
    jal MusicStartSong
     move $a0, $v0
    lui $v1, %hi(song_handle)
    addiu $v1, $v1, %lo(song_handle)
    beq $v0, $zero, 4f
     sw $v0, 0x0($v1)
    lw $t5, 0x28($sp)
    lui $t6, %hi(ending_song_entry)
    lui $at, %hi(song_wanted)
    addiu $t6, $t6, %lo(ending_song_entry)
    bne $s0, $t6, 1f
     sw $t5, %lo(song_wanted)($at)
    li $a0, 0x2
    jal MusicSetKindVolume
     li $a1, 0x7FFF
    b 2f
     nop
1:
    li $a0, 0x2
    jal MusicSetKindVolume
     li $a1, 0x60FF
2:
    lui $at, %hi(song_halted)
    sw $zero, %lo(song_halted)($at)
    b 5f
     move $v0, $zero
3:
    jal SongHalt
     li $a0, 0x4
4:
    li $v0, 0x1
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80071B74 SoundQueuePut
# WHAT IT DOES: Takes the next place to fill in the queue.
# HOW: A ring of 64; it is full one short of that.
# Entry: nothing. Exit: the place, or -1 when the queue is full.
.section .text.SoundQueuePut, "ax", @progbits
.globl SoundQueuePut
SoundQueuePut:
    lui $a2, %hi(sound_queue_head)
    addiu $a2, $a2, %lo(sound_queue_head)
    lw $v1, 0x0($a2)
    lui $t7, %hi(sound_queue_tail)
    lw $t7, %lo(sound_queue_tail)($t7)
    addiu $a0, $v1, 0x1
    andi $t6, $a0, 0x3F
    bne $t7, $t6, 1f
     move $a0, $t6
    jr $ra
     li $v0, -0x1
1:
    sw $a0, 0x0($a2)
    move $v0, $v1
    jr $ra
     nop

# @routine 80071BB0 SoundQueueTake
# WHAT IT DOES: Takes the oldest place out of the queue.
# HOW: The other end of the ring.
# Entry: nothing. Exit: the place, or -1 when the queue is empty.
.section .text.SoundQueueTake, "ax", @progbits
.globl SoundQueueTake
SoundQueueTake:
    lui $a1, %hi(sound_queue_tail)
    addiu $a1, $a1, %lo(sound_queue_tail)
    lw $v1, 0x0($a1)
    lui $t6, %hi(sound_queue_head)
    lw $t6, %lo(sound_queue_head)($t6)
    addiu $t7, $v1, 0x1
    bne $v1, $t6, 1f
     andi $t8, $t7, 0x3F
    jr $ra
     li $v0, -0x1
1:
    sw $t8, 0x0($a1)
    move $v0, $v1
    jr $ra
     nop

# @routine 80071BE8 VoiceFree
# WHAT IT DOES: Takes a voice off the list and gives it back.
# HOW: Links its neighbours, or moves the list's ends, then pushes it on the
#   free stack.
# Entry: the voice. Exit: nothing.
.section .text.VoiceFree, "ax", @progbits
.globl VoiceFree
VoiceFree:
    lw $v0, 0x0($a0)
    nop
    bne $v0, $zero, 2f
     nop
    lw $t6, 0x4($a0)
    lui $at, %hi(voice_first)
    sw $t6, %lo(voice_first)($at)
    lw $v1, 0x4($a0)
    lui $at, %hi(voice_last)
    beq $v1, $zero, 1f
     nop
    lw $t7, 0x0($a0)
    b 4f
     sw $t7, 0x0($v1)
1:
    b 4f
     sw $zero, %lo(voice_last)($at)
2:
    lw $t8, 0x4($a0)
    nop
    sw $t8, 0x4($v0)
    lw $v1, 0x4($a0)
    nop
    beq $v1, $zero, 3f
     nop
    lw $t9, 0x0($a0)
    b 4f
     sw $t9, 0x0($v1)
3:
    lw $t0, 0x0($a0)
    lui $at, %hi(voice_last)
    sw $t0, %lo(voice_last)($at)
4:
    lui $v1, %hi(voice_free_count)
    addiu $v1, $v1, %lo(voice_free_count)
    lw $v0, 0x0($v1)
    lui $at, %hi(voice_free_stack)
    sll $t1, $v0, 2
    addu $at, $at, $t1
    sw $a0, %lo(voice_free_stack)($at)
    addiu $t2, $v0, 0x1
    jr $ra
     sw $t2, 0x0($v1)

# @routine 80071C84 VoiceTake
# WHAT IT DOES: Takes a free voice.
# HOW: The top of the free stack.
# Entry: nothing. Exit: the voice, or NULL when none is free.
.section .text.VoiceTake, "ax", @progbits
.globl VoiceTake
VoiceTake:
    lui $a0, %hi(voice_free_count)
    addiu $a0, $a0, %lo(voice_free_count)
    lw $v1, 0x0($a0)
    lui $v0, %hi(voice_free_stack)
    bne $v1, $zero, 1f
     addiu $t6, $v1, -0x1
    jr $ra
     move $v0, $zero
1:
    sll $t8, $t6, 2
    sw $t6, 0x0($a0)
    addu $v0, $v0, $t8
    lw $v0, %lo(voice_free_stack)($v0)
    nop
    jr $ra
     nop

# @routine 80071CC0 VoiceStart
# WHAT IT DOES: Plays the sound taken from the queue.
# HOW: With no voice free, a sound of less priority than the last voice is
#   dropped; for any other that voice is told to stop, and the sound waits for
#   it. Else it starts the sound and links its voice in before the first one
#   whose priority is not higher.
# Entry: the sound in sound_next to sound_next_spare. Exit: 1 when done with it, 0 to
#   try again.
.section .text.VoiceStart, "ax", @progbits
.globl VoiceStart
VoiceStart:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    jal VoiceTake
     nop
    bne $v0, $zero, 3f
     move $t0, $v0
    lui $v1, %hi(voice_last)
    addiu $v1, $v1, %lo(voice_last)
    lw $v0, 0x0($v1)
    lui $t6, %hi(sound_next_priority)
    lbu $t6, %lo(sound_next_priority)($t6)
    lhu $t7, 0xC($v0)
    nop
    slt $at, $t6, $t7
    beq $at, $zero, 1f
     nop
    b 12f
     li $v0, 0x1
1:
    lbu $t8, 0xE($v0)
    nop
    beq $t8, $zero, 2f
     nop
    sb $zero, 0xE($v0)
    lw $t9, 0x0($v1)
    move $a1, $zero
    lw $a0, 0x8($t9)
    jal MusicStop
     nop
2:
    b 12f
     move $v0, $zero
3:
    lui $v0, %hi(sound_next)
    addiu $v0, $v0, %lo(sound_next)
    lbu $a0, 0x0($v0)
    lui $a1, %hi(sound_next_volume)
    slti $at, $a0, 0x70
    beq $at, $zero, 4f
     lui $a2, %hi(sound_next_pan)
    bgez $a0, 5f
     nop
4:
    sb $zero, 0x0($v0)
    andi $a0, $zero, 0xFF
5:
    lui $t1, %hi(sound_next_priority)
    lbu $t1, %lo(sound_next_priority)($t1)
    lbu $a1, %lo(sound_next_volume)($a1)
    lbu $a2, %lo(sound_next_pan)($a2)
    move $a3, $zero
    sw $t0, 0x24($sp)
    jal MusicStartEffect
     sw $t1, 0x10($sp)
    lw $t0, 0x24($sp)
    lui $t2, %hi(sound_next_spare)
    sw $v0, 0x8($t0)
    lbu $t2, %lo(sound_next_spare)($t2)
    lui $t3, %hi(sound_next_priority)
    sb $t2, 0xF($t0)
    lbu $t3, %lo(sound_next_priority)($t3)
    lui $a1, %hi(voice_first)
    li $t4, 0x1
    addiu $a1, $a1, %lo(voice_first)
    sb $t4, 0xE($t0)
    sh $t3, 0xC($t0)
    lw $a0, 0x0($a1)
    lui $v1, %hi(voice_last)
    bne $a0, $zero, 6f
     addiu $v1, $v1, %lo(voice_last)
    sw $a0, 0x0($t0)
    sw $zero, 0x4($t0)
    sw $t0, 0x0($a1)
    sw $t0, 0x0($v1)
    b 12f
     li $v0, 0x1
6:
    beq $a0, $zero, 11f
     move $v1, $a0
    lhu $v0, 0xC($t0)
    nop
7:
    lhu $t5, 0xC($v1)
    nop
    slt $at, $v0, $t5
    bne $at, $zero, 10f
     nop
    lw $v0, 0x0($v1)
    sw $v1, 0x4($t0)
    bne $v0, $zero, 8f
     sw $v0, 0x0($t0)
    b 9f
     sw $t0, 0x0($a1)
8:
    sw $t0, 0x4($v0)
9:
    sw $t0, 0x0($v1)
    b 12f
     li $v0, 0x1
10:
    lw $v1, 0x4($v1)
    nop
    bne $v1, $zero, 7b
     nop
11:
    lui $v1, %hi(voice_last)
    addiu $v1, $v1, %lo(voice_last)
    lw $t7, 0x0($v1)
    li $v0, 0x1
    lw $t8, 0x4($t7)
    nop
    sw $t8, 0x4($t0)
    lw $t9, 0x0($v1)
    nop
    sw $t9, 0x0($t0)
    lw $t1, 0x0($v1)
    nop
    sw $t0, 0x4($t1)
    sw $t0, 0x0($v1)
12:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80071E80 SoundUpdate
# WHAT IT DOES: Does the frame's sound work: frees what has ended, starts one
#   waiting sound, starts or stops the song.
# HOW: With the player's thread stopped. A sound that found no voice stays in
#   sound_next_full and is tried again the next frame.
# Entry: nothing. Exit: nothing.
.section .text.SoundUpdate, "ax", @progbits
.globl SoundUpdate
SoundUpdate:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    lui $a0, %hi(sound_thread)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    jal osStopThread
     addiu $a0, $a0, %lo(sound_thread)
    lui $s0, %hi(voice_first)
    lw $s0, %lo(voice_first)($s0)
    nop
    beq $s0, $zero, 5f
     nop
1:
    lw $a0, 0x8($s0)
    nop
    bne $a0, $zero, 2f
     nop
    jal VoiceFree
     move $a0, $s0
    b 4f
     lw $s0, 0x4($s0)
2:
    jal MusicCount
     nop
    bne $v0, $zero, 3f
     nop
    jal VoiceFree
     move $a0, $s0
3:
    lw $s0, 0x4($s0)
4:
    nop
    bne $s0, $zero, 1b
     nop
5:
    lui $s1, %hi(rider_first_sounds)
    lui $s0, %hi(rider_second_sounds)
    addiu $s0, $s0, %lo(rider_second_sounds)
    addiu $s1, $s1, %lo(rider_first_sounds)
6:
    lw $a0, 0x0($s1)
    nop
    beq $a0, $zero, 7f
     nop
    jal MusicCount
     nop
    bne $v0, $zero, 7f
     nop
    sw $zero, 0x0($s1)
7:
    lw $a0, 0x0($s0)
    nop
    beq $a0, $zero, 8f
     nop
    jal MusicCount
     nop
    bne $v0, $zero, 8f
     nop
    sw $zero, 0x0($s0)
8:
    lui $t6, %hi(rider_first_sounds)
    addiu $t6, $t6, %lo(rider_first_sounds)
    addiu $s0, $s0, 0x4
    sltu $at, $s0, $t6
    bne $at, $zero, 6b
     addiu $s1, $s1, 0x4
    lui $s0, %hi(place_sound)
    addiu $s0, $s0, %lo(place_sound)
    lw $a0, 0x0($s0)
    nop
    beq $a0, $zero, 9f
     nop
    jal MusicCount
     nop
    bne $v0, $zero, 9f
     nop
    sw $zero, 0x0($s0)
9:
    lui $s0, %hi(sound_next_full)
    addiu $s0, $s0, %lo(sound_next_full)
    lbu $t7, 0x0($s0)
    nop
    bne $t7, $zero, 10f
     nop
    jal SoundQueueTake
     nop
    li $at, -0x1
    beq $v0, $at, 10f
     sll $t8, $v0, 2
    subu $t8, $t8, $v0
    lui $t9, %hi(sound_queue)
    addiu $t9, $t9, %lo(sound_queue)
    sll $t8, $t8, 1
    addu $v1, $t8, $t9
    lbu $t0, 0x0($v1)
    lui $at, %hi(sound_next_full)
    sb $t0, %lo(sound_next_full)($at)
    lbu $t1, 0x1($v1)
    lui $at, %hi(sound_next)
    sb $t1, %lo(sound_next)($at)
    lbu $t2, 0x2($v1)
    lui $at, %hi(sound_next_volume)
    sb $t2, %lo(sound_next_volume)($at)
    lbu $t3, 0x3($v1)
    lui $at, %hi(sound_next_pan)
    sb $t3, %lo(sound_next_pan)($at)
    lbu $t4, 0x4($v1)
    lui $at, %hi(sound_next_priority)
    sb $t4, %lo(sound_next_priority)($at)
    lbu $t5, 0x5($v1)
    lui $at, %hi(sound_next_spare)
    sb $t5, %lo(sound_next_spare)($at)
10:
    lbu $t6, 0x0($s0)
    li $s1, 0x1
    bne $s1, $t6, 11f
     nop
    jal VoiceStart
     nop
    beq $v0, $zero, 11f
     nop
    sb $zero, 0x0($s0)
11:
    lui $s0, %hi(song_handle)
    addiu $s0, $s0, %lo(song_handle)
    lw $a0, 0x0($s0)
    nop
    beq $a0, $zero, 12f
     nop
    jal MusicCount
     nop
    bne $v0, $zero, 12f
     li $t7, -0x1
    sw $zero, 0x0($s0)
    lui $at, %hi(song_wanted)
    sw $t7, %lo(song_wanted)($at)
12:
    lui $s0, %hi(song_request)
    addiu $s0, $s0, %lo(song_request)
    lw $t8, 0x0($s0)
    lui $a0, %hi(song_request_arg)
    bne $s1, $t8, 13f
     nop
    lw $a0, %lo(song_request_arg)($a0)
    jal SongLoadAndStart
     nop
    bne $v0, $zero, 13f
     nop
    sw $zero, 0x0($s0)
13:
    lw $t9, 0x0($s0)
    li $at, 0x2
    bne $t9, $at, 14f
     lui $a0, %hi(song_request_arg)
    lw $a0, %lo(song_request_arg)($a0)
    jal SongHalt
     nop
    sw $zero, 0x0($s0)
14:
    lui $a0, %hi(sound_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(sound_thread)
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800720E4 SongPlay
# WHAT IT DOES: Asks for a song, unless it is the one asked for last.
# HOW: Leaves word for SoundUpdate.
# Entry: the song. Exit: nothing.
.section .text.SongPlay, "ax", @progbits
.globl SongPlay
SongPlay:
    lui $v0, %hi(song_wanted)
    addiu $v0, $v0, %lo(song_wanted)
    lw $t6, 0x0($v0)
    li $t7, 0x1
    beq $a0, $t6, 1f
     lui $at, %hi(song_request)
    sw $a0, 0x0($v0)
    sw $t7, %lo(song_request)($at)
    lui $at, %hi(song_request_arg)
    sw $a0, %lo(song_request_arg)($at)
1:
    jr $ra
     nop

# @routine 80072114 SongStop
# WHAT IT DOES: Asks for the song to stop.
# HOW: Leaves word for SoundUpdate.
# Entry: how slowly it fades. Exit: nothing.
.section .text.SongStop, "ax", @progbits
.globl SongStop
SongStop:
    li $t6, 0x2
    lui $at, %hi(song_request)
    sw $t6, %lo(song_request)($at)
    lui $at, %hi(song_request_arg)
    sw $a0, %lo(song_request_arg)($at)
    lui $at, %hi(song_wanted)
    li $t7, -0x1
    jr $ra
     sw $t7, %lo(song_wanted)($at)

# @routine 80072138 SoundPlay
# WHAT IT DOES: Plays a sound at full volume, from the middle.
# HOW: Puts it in the queue.
# Entry: the sound, its priority. Exit: 0, or 1 when the queue is full.
.section .text.SoundPlay, "ax", @progbits
.globl SoundPlay
SoundPlay:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal SoundQueuePut
     sw $a1, 0x1C($sp)
    li $at, -0x1
    bne $v0, $at, 1f
     move $a0, $v0
    b 2f
     li $v0, 0x1
1:
    sll $t6, $a0, 2
    subu $t6, $t6, $a0
    lui $t7, %hi(sound_queue)
    addiu $t7, $t7, %lo(sound_queue)
    sll $t6, $t6, 1
    addu $v1, $t6, $t7
    lh $t9, 0x1A($sp)
    lh $t2, 0x1E($sp)
    li $t8, 0x1
    li $t0, 0xFF
    li $t1, 0x80
    sb $t8, 0x0($v1)
    sb $t0, 0x2($v1)
    sb $t1, 0x3($v1)
    sb $zero, 0x5($v1)
    move $v0, $zero
    sb $t9, 0x1($v1)
    sb $t2, 0x4($v1)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800721B8 SoundPlayAtVolume
# WHAT IT DOES: Plays a sound at a volume, from the middle.
# HOW: Puts it in the queue; one of no volume is left out.
# Entry: the sound, its volume, its priority. Exit: 0, or 1 when the queue is
#   full.
.section .text.SoundPlayAtVolume, "ax", @progbits
.globl SoundPlayAtVolume
SoundPlayAtVolume:
    addiu $sp, $sp, -0x18
    sw $a1, 0x1C($sp)
    sll $t6, $a1, 16
    sra $a1, $t6, 16
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    bgtz $a1, 1f
     sw $a2, 0x20($sp)
    b 4f
     move $v0, $zero
1:
    jal SoundQueuePut
     sh $a1, 0x1E($sp)
    lh $a1, 0x1E($sp)
    li $at, -0x1
    bne $v0, $at, 2f
     move $a0, $v0
    b 4f
     li $v0, 0x1
2:
    slti $at, $a1, 0x100
    bne $at, $zero, 3f
     sll $t8, $a0, 2
    li $a1, 0xFF
3:
    subu $t8, $t8, $a0
    lui $t9, %hi(sound_queue)
    addiu $t9, $t9, %lo(sound_queue)
    sll $t8, $t8, 1
    addu $v1, $t8, $t9
    lh $t1, 0x1A($sp)
    lh $t3, 0x22($sp)
    li $t0, 0x1
    li $t2, 0x80
    sb $t0, 0x0($v1)
    sb $a1, 0x2($v1)
    sb $t2, 0x3($v1)
    sb $zero, 0x5($v1)
    move $v0, $zero
    sb $t1, 0x1($v1)
    sb $t3, 0x4($v1)
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072260 SoundsSilence
# WHAT IT DOES: Silences all sounds at once and empties the queue.
# HOW: With the player's thread stopped.
# Entry: nothing. Exit: nothing.
.section .text.SoundsSilence, "ax", @progbits
.globl SoundsSilence
SoundsSilence:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(sound_thread)
    jal osStopThread
     addiu $a0, $a0, %lo(sound_thread)
    lui $at, %hi(sound_next_full)
    sb $zero, %lo(sound_next_full)($at)
    lui $at, %hi(sound_queue_head)
    sw $zero, %lo(sound_queue_head)($at)
    lui $at, %hi(sound_queue_tail)
    sw $zero, %lo(sound_queue_tail)($at)
    li $a0, 0x1
    jal MusicStopKind
     move $a1, $zero
    lui $a0, %hi(sound_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(sound_thread)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800722B4 SoundFadeAll
# WHAT IT DOES: Fades everything out, songs and sounds.
# HOW: With the player's thread stopped.
# Entry: nothing. Exit: nothing.
.section .text.SoundFadeAll, "ax", @progbits
.globl SoundFadeAll
SoundFadeAll:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(sound_thread)
    jal osStopThread
     addiu $a0, $a0, %lo(sound_thread)
    li $a0, 0x3
    jal MusicStopKind
     li $a1, 0x14
    lui $a0, %hi(sound_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(sound_thread)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800722F0 SoundHeardVolume
# WHAT IT DOES: How loud a sound at a place is heard.
# HOW: Takes the nearest of the cameras in use and scales the volume by one
#   less the sine of the distance, a quarter wave over 0x4000000. One farther
#   along any axis is not measured.
# Entry: the place, the volume it has there. Exit: the volume, 0 to 0x7F.
.section .text.SoundHeardVolume, "ax", @progbits
.globl SoundHeardVolume
SoundHeardVolume:
    addiu $sp, $sp, -0x88
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    move $s5, $a0
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x8C($sp)
    bgtz $a1, 1f
     lui $s6, 0x400                       # 0x04000000
    b 8f
     move $v0, $zero
1:
    lw $t7, 0x8C($sp)
    lui $s1, %hi(cameras)
    slti $at, $t7, 0x80
    bne $at, $zero, 2f
     addiu $s1, $s1, %lo(cameras)
    li $t8, 0x7F
    sw $t8, 0x8C($sp)
2:
    lui $fp, %hi(current_camera)
    lui $s4, 0x400                       # 0x04000001
    ori $s4, $s4, 0x1
    addiu $fp, $fp, %lo(current_camera)
    li $s7, 0x1
    lui $s3, 0xFC00                      # 0xFC000000
3:
    lb $t9, 0xAC($s1)
    nop
    bne $s7, $t9, 4f
     nop
    lw $t0, 0x94($s1)
    lw $t1, 0x0($s5)
    nop
    subu $s2, $t0, $t1
    slt $at, $s2, $s3
    bne $at, $zero, 4f
     slt $at, $s2, $s4
    beq $at, $zero, 4f
     nop
    lw $t2, 0x98($s1)
    lw $t3, 0x4($s5)
    nop
    subu $v0, $t2, $t3
    slt $at, $v0, $s3
    bne $at, $zero, 4f
     slt $at, $v0, $s4
    beq $at, $zero, 4f
     nop
    lw $t4, 0x9C($s1)
    lw $t5, 0x8($s5)
    nop
    subu $s0, $t4, $t5
    slt $at, $s0, $s3
    bne $at, $zero, 4f
     slt $at, $s0, $s4
    beq $at, $zero, 4f
     sra $a2, $v0, 31
    sw $a2, 0x40($sp)
    sw $v0, 0x44($sp)
    move $a0, $a2
    move $a1, $v0
    jal __ll_mul
     move $a3, $v0
    sra $a2, $s2, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $s2, 0x44($sp)
    move $a1, $s2
    jal __ll_mul
     move $a3, $s2
    sra $a2, $s0, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    sw $s0, 0x44($sp)
    move $a1, $s0
    jal __ll_mul
     move $a3, $s0
    lw $t9, 0x5C($sp)
    lw $t3, 0x54($sp)
    addu $t1, $v1, $t9
    sltu $at, $t1, $t9
    lw $t8, 0x58($sp)
    addu $t0, $at, $v0
    addu $a1, $t1, $t3
    lw $t2, 0x50($sp)
    sltu $at, $a1, $t3
    addu $t0, $t0, $t8
    addu $a0, $at, $t0
    jal SquareRoot
     addu $a0, $a0, $t2
    slt $at, $v0, $s6
    beq $at, $zero, 4f
     nop
    move $s6, $v0
4:
    addiu $s1, $s1, 0xB0
    bne $s1, $fp, 3b
     nop
    bgez $s6, 5f
     sra $a0, $s6, 16
    ori $at, $zero, 0xFFFF
    addu $at, $at, $s6
    sra $a0, $at, 16
5:
    sll $t4, $a0, 16
    jal Sine
     sra $a0, $t4, 16
    lw $t6, 0x8C($sp)
    li $t7, 0x1000
    subu $t8, $t7, $v0
    multu $t6, $t8
    mflo $a0
    bgez $a0, 6f
     sra $t9, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t9, $at, 12
6:
    bgez $t9, 7f
     move $a1, $t9
    move $a1, $zero
7:
    move $v0, $a1
8:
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
     addiu $sp, $sp, 0x88

# @routine 80072518 SoundRiderLoop
# WHAT IT DOES: Keeps a rider's first sound going: its volume and pitch follow
#   him, another sound takes the place of the one before.
# HOW: The more views are open, the quieter it is; opening_scene_on counts as four
#   views. Silent, it is stopped.
# Entry: the sound, the rider, its volume, its pitch in half tones, held to 6
#   either way. Exit: nothing.
.section .text.SoundRiderLoop, "ax", @progbits
.globl SoundRiderLoop
SoundRiderLoop:
    mtc1 $a3, $f12
    lui $at, 0x4018                      # 6.0, a double
    mtc1 $at, $f5
    mtc1 $zero, $f4
    cvt.d.s $f0, $f12
    c.lt.d $f4, $f0
    addiu $sp, $sp, -0x38
    sw $ra, 0x1C($sp)
    sw $a0, 0x38($sp)
    bc1f 1f
     sw $a1, 0x3C($sp)
    lui $at, 0x40C0                      # 6f
    mtc1 $at, $f12
    nop
    cvt.d.s $f0, $f12
1:
    lui $at, 0xC018                      # -6.0, a double
    mtc1 $at, $f7
    mtc1 $zero, $f6
    lw $t6, 0x3C($sp)
    c.lt.d $f0, $f6
    sll $t7, $t6, 2
    bc1f 2f
     subu $t7, $t7, $t6
    lui $at, 0xC0C0                      # -6f
    mtc1 $at, $f12
    nop
2:
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    lui $t9, %hi(riders)
    addiu $t9, $t9, %lo(riders)
    addiu $t8, $t7, 0x1C
    addu $a0, $t8, $t9
    move $a1, $a2
    jal SoundHeardVolume
     swc1 $f12, 0x44($sp)
    lui $a1, %hi(cameras)
    addiu $a1, $a1, %lo(cameras)
    lb $t1, 0xAC($a1)
    lw $t0, 0x3C($sp)
    lwc1 $f12, 0x44($sp)
    beq $t1, $zero, 3f
     move $v1, $zero
    li $v1, 0x1
3:
    lb $t2, 0x15C($a1)
    lui $t5, %hi(opening_scene_on)
    beq $t2, $zero, 4f
     nop
    addiu $v1, $v1, 0x1
4:
    lb $t3, 0x20C($a1)
    nop
    beq $t3, $zero, 5f
     nop
    addiu $v1, $v1, 0x1
5:
    lb $t4, 0x2BC($a1)
    sll $t3, $t0, 2
    beq $t4, $zero, 6f
     nop
    addiu $v1, $v1, 0x1
6:
    lbu $t5, %lo(opening_scene_on)($t5)
    lui $t4, %hi(rider_first_sounds)
    beq $t5, $zero, 7f
     addiu $t4, $t4, %lo(rider_first_sounds)
    li $v1, 0x4
7:
    sll $t6, $v1, 2
    addu $t6, $t6, $v1
    sll $t6, $t6, 1
    addiu $t7, $t6, -0x1
    multu $t7, $v0
    li $at, 0x64
    lui $t6, %hi(rider_first_sounds)
    addiu $t6, $t6, %lo(rider_first_sounds)
    sll $t5, $t0, 2
    addu $v1, $t5, $t6
    mflo $t8
    nop
    nop
    div $zero, $t8, $at
    mflo $t9
    subu $t1, $v0, $t9
    bne $t1, $zero, 8f
     sw $t1, 0x34($sp)
    addu $v1, $t3, $t4
    lw $a0, 0x0($v1)
    move $a1, $zero
    beq $a0, $zero, 12f
     lw $ra, 0x1C($sp)
    jal MusicStop
     sw $v1, 0x24($sp)
    lw $v1, 0x24($sp)
    b 11f
     sw $zero, 0x0($v1)
8:
    lw $a0, 0x0($v1)
    lw $t7, 0x38($sp)
    beq $a0, $zero, 9f
     sll $t8, $t0, 1
    lui $t9, %hi(rider_first_sound_ids)
    addu $t9, $t9, $t8
    lh $t9, %lo(rider_first_sound_ids)($t9)
    move $a1, $zero
    beq $t7, $t9, 9f
     nop
    sw $v1, 0x24($sp)
    jal MusicStop
     swc1 $f12, 0x44($sp)
    lw $v1, 0x24($sp)
    lw $t0, 0x3C($sp)
    lwc1 $f12, 0x44($sp)
    move $a0, $zero
    sw $zero, 0x0($v1)
9:
    bne $a0, $zero, 10f
     sll $t2, $t0, 1
    lw $t1, 0x38($sp)
    lui $at, %hi(rider_first_sound_ids)
    addu $at, $at, $t2
    lw $a0, 0x38($sp)
    lw $a1, 0x34($sp)
    li $t3, 0x46
    sw $t3, 0x10($sp)
    li $a2, 0x80
    move $a3, $zero
    sw $v1, 0x24($sp)
    swc1 $f12, 0x44($sp)
    jal MusicStartEffect
     sh $t1, %lo(rider_first_sound_ids)($at)
    lwc1 $f12, 0x44($sp)
    lw $v1, 0x24($sp)
    mfc1 $a1, $f12
    move $a0, $v0
    jal MusicSetPitch
     sw $v0, 0x0($v1)
    b 12f
     lw $ra, 0x1C($sp)
10:
    lw $a1, 0x34($sp)
    sw $v1, 0x24($sp)
    jal MusicSetVolume
     swc1 $f12, 0x44($sp)
    lw $v1, 0x24($sp)
    lwc1 $f12, 0x44($sp)
    lw $a0, 0x0($v1)
    mfc1 $a1, $f12
    jal MusicSetPitch
     nop
11:
    lw $ra, 0x1C($sp)
12:
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @routine 8007276C SoundRiderOnce
# WHAT IT DOES: Plays a rider's second sound, in place of the one before.
# HOW: Never quieter than the least volume given.
# Entry: the sound, the rider, its volume, the least volume. Exit: nothing.
.section .text.SoundRiderOnce, "ax", @progbits
.globl SoundRiderOnce
SoundRiderOnce:
    sll $t7, $a1, 2
    subu $t7, $t7, $a1
    sll $t7, $t7, 5
    addu $t7, $t7, $a1
    addiu $sp, $sp, -0x28
    sll $t7, $t7, 2
    subu $t7, $t7, $a1
    sll $t7, $t7, 2
    lui $t9, %hi(riders)
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    addiu $t9, $t9, %lo(riders)
    addiu $t8, $t7, 0x1C
    sw $a3, 0x34($sp)
    addu $a0, $t8, $t9
    jal SoundHeardVolume
     move $a1, $a2
    lw $v1, 0x34($sp)
    sw $v0, 0x24($sp)
    slt $at, $v0, $v1
    beq $at, $zero, 1f
     lui $t3, %hi(rider_second_sounds)
    sw $v1, 0x24($sp)
1:
    lw $t0, 0x24($sp)
    lw $t1, 0x2C($sp)
    beq $t0, $zero, 3f
     sll $t2, $t1, 2
    addiu $t3, $t3, %lo(rider_second_sounds)
    addu $v1, $t2, $t3
    lw $a0, 0x0($v1)
    move $a1, $zero
    beq $a0, $zero, 2f
     nop
    jal MusicStop
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    nop
    sw $zero, 0x0($v1)
2:
    lw $a0, 0x28($sp)
    lw $a1, 0x24($sp)
    li $t4, 0x5A
    sw $t4, 0x10($sp)
    li $a2, 0x80
    move $a3, $zero
    jal MusicStartEffect
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    nop
    sw $v0, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80072844 SoundPlaceLoop
# WHAT IT DOES: Keeps the one sound going that belongs to a place.
# HOW: Starts it, follows its volume, stops it when it is silent.
# Entry: the sound, the place, its volume. Exit: nothing.
.section .text.SoundPlaceLoop, "ax", @progbits
.globl SoundPlaceLoop
SoundPlaceLoop:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    sll $t6, $a2, 16
    sra $t7, $t6, 16
    sw $ra, 0x1C($sp)
    move $a0, $a1
    sw $a2, 0x28($sp)
    jal SoundHeardVolume
     move $a1, $t7
    bne $v0, $zero, 1f
     move $a1, $v0
    lui $a0, %hi(place_sound)
    lw $a0, %lo(place_sound)($a0)
    nop
    beq $a0, $zero, 4f
     lw $ra, 0x1C($sp)
    jal MusicStop
     move $a1, $zero
    lui $at, %hi(place_sound)
    b 3f
     sw $zero, %lo(place_sound)($at)
1:
    lui $a0, %hi(place_sound)
    lw $a0, %lo(place_sound)($a0)
    li $a2, 0x80
    bne $a0, $zero, 2f
     move $a3, $zero
    lh $a0, 0x22($sp)
    li $t8, 0x32
    jal MusicStartEffect
     sw $t8, 0x10($sp)
    lui $at, %hi(place_sound)
    b 3f
     sw $v0, %lo(place_sound)($at)
2:
    jal MusicSetVolume
     nop
3:
    lw $ra, 0x1C($sp)
4:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800728E0 SongPlayForCourse
# WHAT IT DOES: Asks for the course's song.
# HOW: From a table.
# Entry: the course in course. Exit: nothing.
.section .text.SongPlayForCourse, "ax", @progbits
.globl SongPlayForCourse
SongPlayForCourse:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $a0, %hi(course_songs)
    sll $t7, $t6, 1
    addiu $sp, $sp, -0x18
    addu $a0, $a0, $t7
    sw $ra, 0x14($sp)
    lhu $a0, %lo(course_songs)($a0)
    jal SongPlay
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072918 SoundAnyBusy
# WHAT IT DOES: Whether anything plays. Nothing is known to reach it.
# HOW: Asks the player about both kinds.
# Entry: nothing. Exit: how many channels are busy.
.section .text.SoundAnyBusy, "ax", @progbits
.globl SoundAnyBusy
SoundAnyBusy:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal MusicCountKind
     li $a0, 0x3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072938 SongBusy
# WHAT IT DOES: Whether a song plays.
# HOW: Asks the player about songs only.
# Entry: nothing. Exit: how many channels are busy with it.
.section .text.SongBusy, "ax", @progbits
.globl SongBusy
SongBusy:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal MusicCountKind
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072958 SoundRequestsClear
# WHAT IT DOES: Forgets the frame's requests for sounds at places.
# HOW: They lie in memory that lasts one frame, so only the list is cleared.
# Entry: nothing. Exit: nothing.
.section .text.SoundRequestsClear, "ax", @progbits
.globl SoundRequestsClear
SoundRequestsClear:
    lui $at, %hi(sound_requests)
    jr $ra
     sw $zero, %lo(sound_requests)($at)

# @routine 80072964 SoundRequestAdd
# WHAT IT DOES: Asks for a sound at a place.
# HOW: Puts a request before the others; with no memory left it is lost.
# Entry: the sound, the place, its volume there, its priority, its pitch, its
#   kind, its least volume. Exit: nothing.
.section .text.SoundRequestAdd, "ax", @progbits
.globl SoundRequestAdd
SoundRequestAdd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    sw $a3, 0x24($sp)
    jal DrawQueueAlloc
     li $a0, 0x20
    beq $v0, $zero, 1f
     lui $t6, %hi(sound_requests)
    lw $t6, %lo(sound_requests)($t6)
    nop
    sw $t6, 0x0($v0)
    lw $t7, 0x1C($sp)
    nop
    lw $at, 0x0($t7)
    nop
    sw $at, 0x4($v0)
    lw $t9, 0x4($t7)
    nop
    sw $t9, 0x8($v0)
    lw $at, 0x8($t7)
    nop
    sw $at, 0xC($v0)
    lh $t0, 0x1A($sp)
    lui $at, %hi(sound_requests)
    sh $t0, 0x10($v0)
    lh $t1, 0x22($sp)
    nop
    sh $t1, 0x12($v0)
    lh $t2, 0x32($sp)
    nop
    sh $t2, 0x14($v0)
    lh $t3, 0x26($sp)
    nop
    sh $t3, 0x16($v0)
    lh $t4, 0x2E($sp)
    nop
    sh $t4, 0x18($v0)
    lwc1 $f4, 0x28($sp)
    nop
    swc1 $f4, 0x1C($v0)
    sw $v0, %lo(sound_requests)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072A20 SoundRequestWithPitch
# WHAT IT DOES: Asks for a rider's first sound, or the one for all, with a pitch.
# HOW: SoundRequestAdd with no least volume.
# Entry: the sound, the place, its volume, its priority, its pitch, its kind.
#   Exit: nothing.
.section .text.SoundRequestWithPitch, "ax", @progbits
.globl SoundRequestWithPitch
SoundRequestWithPitch:
    addiu $sp, $sp, -0x28
    lwc1 $f4, 0x38($sp)
    lh $t2, 0x3E($sp)
    sw $ra, 0x24($sp)
    sw $a0, 0x28($sp)
    sw $a2, 0x30($sp)
    sw $a3, 0x34($sp)
    sll $t6, $a0, 16
    sll $t8, $a2, 16
    sll $t0, $a3, 16
    sra $a3, $t0, 16
    sra $a2, $t8, 16
    sra $a0, $t6, 16
    sw $zero, 0x18($sp)
    swc1 $f4, 0x10($sp)
    jal SoundRequestAdd
     sw $t2, 0x14($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80072A74 SoundRequestOnce
# WHAT IT DOES: Asks for a sound that plays once at a place.
# HOW: SoundRequestAdd with kind -1.
# Entry: the sound, the place, its volume, its priority. Exit: nothing.
.section .text.SoundRequestOnce, "ax", @progbits
.globl SoundRequestOnce
SoundRequestOnce:
    addiu $sp, $sp, -0x28
    mtc1 $zero, $f4
    sw $ra, 0x24($sp)
    sw $a0, 0x28($sp)
    sw $a2, 0x30($sp)
    sw $a3, 0x34($sp)
    sll $t6, $a0, 16
    sll $t8, $a2, 16
    sll $t0, $a3, 16
    li $t2, -0x1
    sra $a3, $t0, 16
    sra $a2, $t8, 16
    sra $a0, $t6, 16
    sw $t2, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SoundRequestAdd
     swc1 $f4, 0x10($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80072AC8 SoundRequestForRider
# WHAT IT DOES: Asks for a rider's second sound.
# HOW: SoundRequestAdd with the rider's kind, 4 to 7.
# Entry: the sound, the place, its volume, its priority, the rider, the least
#   volume. Exit: nothing.
.section .text.SoundRequestForRider, "ax", @progbits
.globl SoundRequestForRider
SoundRequestForRider:
    addiu $sp, $sp, -0x28
    lh $t2, 0x3A($sp)
    lh $t4, 0x3E($sp)
    mtc1 $zero, $f4
    sw $ra, 0x24($sp)
    sw $a0, 0x28($sp)
    sw $a2, 0x30($sp)
    sw $a3, 0x34($sp)
    sll $t6, $a0, 16
    sll $t8, $a2, 16
    sll $t0, $a3, 16
    addiu $t3, $t2, 0x4
    sra $a3, $t0, 16
    sra $a2, $t8, 16
    sra $a0, $t6, 16
    sw $t3, 0x14($sp)
    sw $t4, 0x18($sp)
    jal SoundRequestAdd
     swc1 $f4, 0x10($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80072B24 SoundRequestsPlay
# WHAT IT DOES: Plays the frame's requests.
# HOW: By kind, with the player's thread stopped. For a rider's sounds the place
#   given is not used: his own is.
# Entry: nothing. Exit: nothing.
# @table 800E15B0 SoundRequestsPlay_table
.section .text.SoundRequestsPlay, "ax", @progbits
.globl SoundRequestsPlay
SoundRequestsPlay:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    lui $a0, %hi(sound_thread)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    jal osStopThread
     addiu $a0, $a0, %lo(sound_thread)
    lui $s0, %hi(sound_requests)
    lw $s0, %lo(sound_requests)($s0)
    nop
    beq $s0, $zero, 8f
     nop
1:
    lh $s1, 0x18($s0)
    nop
    addiu $t6, $s1, 0x1
    sltiu $at, $t6, 0xC
    beq $at, $zero, 6f
     sll $t6, $t6, 2
    lui $at, %hi(SoundRequestsPlay_table)
    addu $at, $at, $t6
    lw $t6, %lo(SoundRequestsPlay_table)($at)
    nop
    jr $t6
     nop
2:
    lh $a1, 0x12($s0)
    jal SoundHeardVolume
     addiu $a0, $s0, 0x4
    sll $a1, $v0, 16
    sra $t7, $a1, 16
    lh $a0, 0x10($s0)
    lh $a2, 0x16($s0)
    jal SoundPlayAtVolume
     move $a1, $t7
    b 7f
     lw $s0, 0x0($s0)
3:
    lh $a0, 0x10($s0)
    lh $a2, 0x12($s0)
    lw $a3, 0x1C($s0)
    jal SoundRiderLoop
     move $a1, $s1
    b 7f
     lw $s0, 0x0($s0)
4:
    lh $a0, 0x10($s0)
    lh $a2, 0x12($s0)
    lh $a3, 0x14($s0)
    jal SoundRiderOnce
     addiu $a1, $s1, -0x4
    b 7f
     lw $s0, 0x0($s0)
5:
    lh $a0, 0x10($s0)
    lh $a2, 0x12($s0)
    jal SoundPlaceLoop
     addiu $a1, $s0, 0x4
6:
    lw $s0, 0x0($s0)
7:
    nop
    bne $s0, $zero, 1b
     nop
8:
    lui $a0, %hi(sound_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(sound_thread)
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.SoundRequestsPlay_table, "a", @progbits
SoundRequestsPlay_table:
    .word 2b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 4b
    .word 4b
    .word 4b
    .word 4b
    .word 6b
    .word 6b
    .word 5b
