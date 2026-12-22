# Loading from the cartridge: a thread of its own copies files into memory
# blocks and unpacks them; overlays are loaded on the spot.

.set noreorder
.set noat
.set nomacro

# @routine 8003B5A0 RomLoadsInit
# WHAT IT DOES: Sets loading from the cartridge up.
# HOW: Takes the memory for the jobs and for packed files, starts the library's cartridge manager and
#      the thread that loads.
# Entry: nothing. Exit: nothing.
.section .text.RomLoadsInit, "ax", @progbits
.globl RomLoadsInit
RomLoadsInit:
    addiu $sp, $sp, -0x28
    addu $a0, $zero, $zero
    li $a1, 0x168
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lui $at, %hi(rom_load_next_job)
    sw $zero, %lo(rom_load_next_job)($at)
    lui $at, %hi(rom_load_age)
    sw $zero, %lo(rom_load_age)($at)
    jal BlockGet
     addiu $a2, $sp, 0x18
    addu $a0, $zero, $zero
    li $a1, 0x730
    lui $at, %hi(rom_loads_buffer)
    sw $v0, %lo(rom_loads_buffer)($at)
    jal BlockGet
     addiu $a2, $sp, 0x18
    addu $a0, $zero, $zero
    li $a1, 0x1000
    lui $at, %hi(rom_load_job_list)
    sw $v0, %lo(rom_load_job_list)($at)
    jal BlockGet
     addiu $a2, $sp, 0x18
    li $a0, 0x96
    lui $a1, %hi(cartridge_commands)
    addiu $a1, $a1, %lo(cartridge_commands)
    lui $a2, %hi(cartridge_commands_buffer)
    addiu $a2, $a2, %lo(cartridge_commands_buffer)
    lui $at, %hi(rom_load_packed)
    sw $v0, %lo(rom_load_packed)($at)
    jal osCreatePiManager
     li $a3, 0xC8
    lui $a0, %hi(rom_loads_copy_done)
    addiu $a0, $a0, %lo(rom_loads_copy_done)
    lui $a1, %hi(rom_loads_copy_buffer)
    addiu $a1, $a1, %lo(rom_loads_copy_buffer)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(overlay_copy_done)
    addiu $a0, $a0, %lo(overlay_copy_done)
    lui $a1, %hi(overlay_copy_buffer)
    addiu $a1, $a1, %lo(overlay_copy_buffer)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a1, %hi(rom_loads_buffer)
    lw $a1, %lo(rom_loads_buffer)($a1)
    lui $a0, %hi(rom_load_jobs)
    addiu $a0, $a0, %lo(rom_load_jobs)
    jal osCreateMesgQueue
     li $a2, 0x5A
    lui $s0, %hi(rom_load_thread)
    addiu $s0, $s0, %lo(rom_load_thread)
    addu $a0, $s0, $zero
    li $a1, 0x7
    lui $a2, %hi(RomLoadsThread)
    addiu $a2, $a2, %lo(RomLoadsThread)
    addu $a3, $zero, $zero
    lui $v0, %hi(rom_load_jobs)
    addiu $v0, $v0, %lo(rom_load_jobs)
    sw $v0, 0x10($sp)
    li $v0, 0x1
    jal osCreateThread
     sw $v0, 0x14($sp)
    jal osStartThread
     addu $a0, $s0, $zero
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003B6B4 RomLoadsThread
# WHAT IT DOES: The thread that loads files: waits for a job and does it.
# HOW: Copies 4096 bytes at a time. A plain file goes straight to its block. A packed one is a row of
#      two-byte codes: 0 and a byte stand for that byte, anything else for a run to repeat, its length in
#      the top four bits and how far back it lies in the other twelve. It ends when the block is full.
#      Then the block is let go and, unless it was the caller's own, the load no longer counts as
#      under way.
# Entry: arg, unused. Exit: never.
.section .text.RomLoadsThread, "ax", @progbits
.globl RomLoadsThread
RomLoadsThread:
    addiu $sp, $sp, -0x70
    sw $s5, 0x64($sp)
    lui $s5, %hi(rom_loads_copy_done)
    addiu $s5, $s5, %lo(rom_loads_copy_done)
    sw $ra, 0x68($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s1, 0x54($sp)
    sw $s0, 0x50($sp)
1:
    lui $a0, %hi(rom_load_jobs)
    addiu $a0, $a0, %lo(rom_load_jobs)
    addiu $a1, $sp, 0x38
    jal osRecvMesg
     li $a2, 0x1
    lw $a0, 0x38($sp)
    lw $v0, 0x8($a0)
    bne $v0, $zero, 4f
     addu $s0, $zero, $zero
    lw $s2, 0xC($a0)
    lw $a0, 0x10($a0)
    jal osInvalDCache
     addu $a1, $s2, $zero
    lw $v0, 0x38($sp)
    lw $s4, 0x0($v0)
    beq $s2, $zero, 13f
     lw $s3, 0x10($v0)
2:
    sltiu $v0, $s2, 0x1001
    bne $v0, $zero, 3f
     addu $s1, $s2, $zero
    li $s1, 0x1000
3:
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $s4, $zero
    sw $s3, 0x10($sp)
    sw $s1, 0x14($sp)
    jal osPiStartDma
     sw $s5, 0x18($sp)
    addu $a0, $s5, $zero
    addiu $a1, $sp, 0x3C
    jal osRecvMesg
     li $a2, 0x1
    addu $s4, $s4, $s1
    subu $s2, $s2, $s1
    bne $s2, $zero, 2b
     addu $s3, $s3, $s1
    j 12f
     nop
4:
    lw $v1, 0x4($a0)
    lw $v0, 0x0($a0)
    lw $s3, 0x10($a0)
    subu $s2, $v1, $v0
    beq $s2, $zero, 12f
     addu $s4, $v0, $zero
5:
    lui $a0, %hi(rom_load_packed)
    lw $a0, %lo(rom_load_packed)($a0)
    li $a1, 0x1000
    jal osInvalDCache
     addu $s1, $s2, $zero
    sltiu $v0, $s2, 0x1001
    beql $v0, $zero, 6f
     li $s1, 0x1000
6:
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    lui $v0, %hi(rom_load_packed)
    lw $v0, %lo(rom_load_packed)($v0)
    addu $a2, $zero, $zero
    addu $a3, $s4, $zero
    sw $s1, 0x14($sp)
    sw $s5, 0x18($sp)
    jal osPiStartDma
     sw $v0, 0x10($sp)
    addu $a0, $s5, $zero
    addiu $a1, $sp, 0x3C
    jal osRecvMesg
     li $a2, 0x1
    blez $s1, 11f
     addu $t0, $zero, $zero
    addu $a3, $s0, $s3
7:
    lui $v0, %hi(rom_load_packed)
    lw $v0, %lo(rom_load_packed)($v0)
    addu $v0, $v0, $t0
    lbu $v1, 0x0($v0)
    andi $a2, $v1, 0xFF
    bne $a2, $zero, 8f
     andi $a1, $v1, 0xF
    lbu $v0, 0x1($v0)
    addiu $s0, $s0, 0x1
    sb $v0, 0x0($a3)
    j 10f
     addiu $a3, $a3, 0x1
8:
    lbu $v0, 0x1($v0)
    sll $a1, $a1, 8
    addu $a0, $zero, $zero
    srl $a2, $a2, 4
    beq $a2, $zero, 10f
     or $a1, $a1, $v0
    addu $v1, $s0, $s3
9:
    addiu $a3, $a3, 0x1
    subu $v0, $s0, $a1
    addu $v0, $s3, $v0
    lbu $v0, 0x0($v0)
    addiu $s0, $s0, 0x1
    addiu $a0, $a0, 0x1
    sb $v0, 0x0($v1)
    slt $v0, $a0, $a2
    bne $v0, $zero, 9b
     addiu $v1, $v1, 0x1
10:
    lw $v0, 0x38($sp)
    lw $v0, 0xC($v0)
    sltu $v0, $s0, $v0
    beq $v0, $zero, 12f
     addiu $t0, $t0, 0x2
    slt $v0, $t0, $s1
    bne $v0, $zero, 7b
     nop
11:
    subu $s2, $s2, $s1
    bne $s2, $zero, 5b
     addu $s4, $s4, $s1
12:
    lw $v0, 0x38($sp)
13:
    jal BlockSetLoaded
     lw $a0, 0x10($v0)
    lw $v0, 0x38($sp)
    lw $v0, 0x8($v0)
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 1b
     nop
    lui $v0, %hi(rom_loads_left)
    lw $v0, %lo(rom_loads_left)($v0)
    addiu $v0, $v0, -0x1
    lui $at, %hi(rom_loads_left)
    j 1b
     sw $v0, %lo(rom_loads_left)($at)
    lw $ra, 0x68($sp)
    lw $s5, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8003B8F0 RomLoadPlain
# WHAT IT DOES: Gives a plain file from the cartridge and has it loaded if it is not in memory.
# HOW: The block goes by the file's place in the cartridge; if it is new it is held until the thread
#      has filled it.
# Entry: the file's start and end in the cartridge. Exit: its block, perhaps not filled yet.
.section .text.RomLoadPlain, "ax", @progbits
.globl RomLoadPlain
RomLoadPlain:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a1, $zero
    lui $v1, %hi(rom_load_next_job)
    lw $v1, %lo(rom_load_next_job)($v1)
    lui $a3, %hi(rom_load_job_list)
    lw $a3, %lo(rom_load_job_list)($a3)
    subu $a1, $s2, $s1
    addiu $a2, $sp, 0x10
    sw $ra, 0x24($sp)
    sw $s0, 0x18($sp)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a3
    jal BlockGet
     sw $a1, 0xC($v0)
    lui $v1, %hi(rom_load_next_job)
    lw $v1, %lo(rom_load_next_job)($v1)
    addu $s0, $v0, $zero
    lui $a0, %hi(rom_load_job_list)
    lw $a0, %lo(rom_load_job_list)($a0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    lbu $v1, 0x10($sp)
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    bne $v1, $zero, 2f
     sw $s0, 0x10($v0)
    jal BlockSetLoading
     addu $a0, $s0, $zero
    lui $a0, %hi(rom_load_jobs)
    addiu $a0, $a0, %lo(rom_load_jobs)
    lui $v0, %hi(rom_load_next_job)
    lw $v0, %lo(rom_load_next_job)($v0)
    lui $v1, %hi(rom_load_job_list)
    lw $v1, %lo(rom_load_job_list)($v1)
    sll $a1, $v0, 2
    addu $a1, $a1, $v0
    lui $v0, %hi(rom_loads_left)
    lw $v0, %lo(rom_loads_left)($v0)
    sll $a1, $a1, 2
    addu $a1, $a1, $v1
    sw $s1, 0x0($a1)
    sw $s2, 0x4($a1)
    sw $zero, 0x8($a1)
    addiu $v0, $v0, 0x1
    lui $at, %hi(rom_loads_left)
    sw $v0, %lo(rom_loads_left)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $v0, %hi(rom_load_next_job)
    lw $v0, %lo(rom_load_next_job)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(rom_load_next_job)
    sw $v0, %lo(rom_load_next_job)($at)
    slti $v0, $v0, 0x5C
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(rom_load_next_job)
    sw $zero, %lo(rom_load_next_job)($at)
1:
    lui $a1, %hi(rom_load_age)
    lw $a1, %lo(rom_load_age)($a1)
    addiu $a1, $a1, 0x1
    lui $at, %hi(rom_load_age)
    sw $a1, %lo(rom_load_age)($at)
    jal BlockSetLoadOrder
     addu $a0, $s0, $zero
2:
    addu $v0, $s0, $zero
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003BA24 RomLoadPacked
# WHAT IT DOES: Gives a packed file from the cartridge and has it loaded if it is not in memory.
# HOW: As RomLoadPlain; the block has the size of the file once unpacked.
# Entry: the file's start and end in the cartridge, its size unpacked. Exit: its block, perhaps not
#        filled yet.
.section .text.RomLoadPacked, "ax", @progbits
.globl RomLoadPacked
RomLoadPacked:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a1, $zero
    addu $a1, $a2, $zero
    lui $v1, %hi(rom_load_next_job)
    lw $v1, %lo(rom_load_next_job)($v1)
    lui $a3, %hi(rom_load_job_list)
    lw $a3, %lo(rom_load_job_list)($a3)
    addiu $a2, $sp, 0x10
    sw $ra, 0x24($sp)
    sw $s0, 0x18($sp)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a3
    jal BlockGet
     sw $a1, 0xC($v0)
    lui $v1, %hi(rom_load_next_job)
    lw $v1, %lo(rom_load_next_job)($v1)
    addu $s0, $v0, $zero
    lui $a0, %hi(rom_load_job_list)
    lw $a0, %lo(rom_load_job_list)($a0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    lbu $v1, 0x10($sp)
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    bne $v1, $zero, 2f
     sw $s0, 0x10($v0)
    jal BlockSetLoading
     addu $a0, $s0, $zero
    lui $a0, %hi(rom_load_jobs)
    addiu $a0, $a0, %lo(rom_load_jobs)
    lui $v0, %hi(rom_load_next_job)
    lw $v0, %lo(rom_load_next_job)($v0)
    lui $a3, %hi(rom_load_job_list)
    lw $a3, %lo(rom_load_job_list)($a3)
    lui $v1, %hi(rom_loads_left)
    lw $v1, %lo(rom_loads_left)($v1)
    sll $a1, $v0, 2
    addu $a1, $a1, $v0
    sll $a1, $a1, 2
    addu $a1, $a1, $a3
    li $v0, 0x1
    addiu $v1, $v1, 0x1
    sw $s1, 0x0($a1)
    sw $s2, 0x4($a1)
    sw $v0, 0x8($a1)
    lui $at, %hi(rom_loads_left)
    sw $v1, %lo(rom_loads_left)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $v0, %hi(rom_load_next_job)
    lw $v0, %lo(rom_load_next_job)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(rom_load_next_job)
    sw $v0, %lo(rom_load_next_job)($at)
    slti $v0, $v0, 0x5C
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(rom_load_next_job)
    sw $zero, %lo(rom_load_next_job)($at)
1:
    lui $a1, %hi(rom_load_age)
    lw $a1, %lo(rom_load_age)($a1)
    addiu $a1, $a1, 0x1
    lui $at, %hi(rom_load_age)
    sw $a1, %lo(rom_load_age)($at)
    jal BlockSetLoadOrder
     addu $a0, $s0, $zero
2:
    addu $v0, $s0, $zero
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003BB5C RomLoadsLeft
# WHAT IT DOES: Says how many files are still being loaded.
# HOW: Those loaded into a block of the caller's are not counted.
# Entry: nothing. Exit: the count.
.section .text.RomLoadsLeft, "ax", @progbits
.globl RomLoadsLeft
RomLoadsLeft:
    lui $v0, %hi(rom_loads_left)
    jr $ra
     lw $v0, %lo(rom_loads_left)($v0)

# @routine 8003BB68 RomLoadPackedInto
# WHAT IT DOES: Has a packed file loaded into a block the caller has.
# HOW: The block is held until the thread has filled it.
# Entry: the file's start and end in the cartridge, its size unpacked, the block. Exit: the block.
.section .text.RomLoadPackedInto, "ax", @progbits
.globl RomLoadPackedInto
RomLoadPackedInto:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $v1, %hi(rom_load_next_job)
    lw $v1, %lo(rom_load_next_job)($v1)
    lui $a1, %hi(rom_load_job_list)
    lw $a1, %lo(rom_load_job_list)($a1)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a3, $zero
    addu $a0, $s2, $zero
    sw $ra, 0x1C($sp)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sw $a2, 0xC($v0)
    jal BlockSetLoading
     sw $s2, 0x10($v0)
    lui $v0, %hi(rom_load_next_job)
    lw $v0, %lo(rom_load_next_job)($v0)
    lui $a0, %hi(rom_load_jobs)
    addiu $a0, $a0, %lo(rom_load_jobs)
    lui $v1, %hi(rom_load_job_list)
    lw $v1, %lo(rom_load_job_list)($v1)
    li $a2, 0x1
    sll $a1, $v0, 2
    addu $a1, $a1, $v0
    sll $a1, $a1, 2
    addu $a1, $a1, $v1
    li $v0, 0x2
    sw $s0, 0x0($a1)
    sw $s1, 0x4($a1)
    jal osSendMesg
     sw $v0, 0x8($a1)
    lui $v0, %hi(rom_load_next_job)
    lw $v0, %lo(rom_load_next_job)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(rom_load_next_job)
    sw $v0, %lo(rom_load_next_job)($at)
    slti $v0, $v0, 0x5C
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(rom_load_next_job)
    sw $zero, %lo(rom_load_next_job)($at)
1:
    lui $a1, %hi(rom_load_age)
    lw $a1, %lo(rom_load_age)($a1)
    addiu $a1, $a1, 0x1
    lui $at, %hi(rom_load_age)
    sw $a1, %lo(rom_load_age)($at)
    jal BlockSetLoadOrder
     addu $a0, $s2, $zero
    addu $v0, $s2, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003BC58 RomLoadsEmpty
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty.
# Entry: nothing. Exit: nothing.
.section .text.RomLoadsEmpty, "ax", @progbits
.globl RomLoadsEmpty
RomLoadsEmpty:
    jr $ra
     nop

# @routine 8003BC60 RomLoadOverlay
# WHAT IT DOES: Loads an overlay and waits for it.
# HOW: Clears its variables, drops what the caches hold of its code and data, and copies it 4096 bytes at
#      a time.
# Entry: its start and end in the cartridge, where it goes, and the starts and ends of its code, its data
#        and its cleared variables. Exit: nothing.
.section .text.RomLoadOverlay, "ax", @progbits
.globl RomLoadOverlay
RomLoadOverlay:
    addiu $sp, $sp, -0x60
    sw $s2, 0x48($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x44($sp)
    addu $s1, $a1, $zero
    sw $s6, 0x58($sp)
    lw $s6, 0x70($sp)
    lw $a0, 0x7C($sp)
    lw $a1, 0x80($sp)
    sw $s5, 0x54($sp)
    lw $s5, 0x74($sp)
    sw $s3, 0x4C($sp)
    lw $s3, 0x78($sp)
    sw $s4, 0x50($sp)
    addu $s4, $a2, $zero
    sw $s0, 0x40($sp)
    addu $s0, $a3, $zero
    beq $a1, $a0, 1f
     sw $ra, 0x5C($sp)
    jal bzero
     subu $a1, $a1, $a0
1:
    addu $a0, $s0, $zero
    jal osInvalICache
     subu $a1, $s6, $a0
    addu $a0, $s5, $zero
    jal osInvalDCache
     subu $a1, $s3, $a0
    subu $s1, $s1, $s2
    addu $s3, $s2, $zero
    beq $s1, $zero, 4f
     addu $s2, $s4, $zero
    lui $s4, %hi(overlay_copy_done)
    addiu $s4, $s4, %lo(overlay_copy_done)
2:
    sltiu $v0, $s1, 0x1001
    bne $v0, $zero, 3f
     addu $s0, $s1, $zero
    li $s0, 0x1000
3:
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $s3, $zero
    sw $s2, 0x10($sp)
    sw $s0, 0x14($sp)
    jal osPiStartDma
     sw $s4, 0x18($sp)
    addu $a0, $s4, $zero
    addiu $a1, $sp, 0x38
    jal osRecvMesg
     li $a2, 0x1
    addu $s3, $s3, $s0
    subu $s1, $s1, $s0
    bne $s1, $zero, 2b
     addu $s2, $s2, $s0
4:
    lw $ra, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x60
