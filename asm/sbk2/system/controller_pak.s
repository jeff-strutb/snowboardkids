# The Controller Pak: the part of the work done by the controllers' thread.
# Every job answers on the paks' queue. The calls that would ask for these jobs
# were emptied before the game was finished, so none of them is ever asked for.

.set noreorder
.set noat
.set nomacro

# @routine 8003A1DC PakSetupAsk
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty; it stands where the call that asks for the pak to be set up would be.
# Entry: nothing. Exit: nothing.
.section .text.PakSetupAsk, "ax", @progbits
.globl PakSetupAsk
PakSetupAsk:
    jr $ra
     nop

# @routine 8003A1E4 PakSetupAnswer
# WHAT IT DOES: Says that the pak is set up. Nothing is known to reach it.
# HOW: Always 0.
# Entry: nothing. Exit: 0.
.section .text.PakSetupAnswer, "ax", @progbits
.globl PakSetupAnswer
PakSetupAnswer:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8003A1EC PakSetup
# WHAT IT DOES: Sets a pad's pak up.
# HOW: Once more when the pak was changed.
# Entry: the pad. Exit: nothing; the library's answer is posted.
.section .text.PakSetup, "ax", @progbits
.globl PakSetup
PakSetup:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    lui $s2, %hi(pads_port_events)
    addiu $s2, $s2, %lo(pads_port_events)
    sw $s0, 0x10($sp)
    andi $s0, $a0, 0xFFFF
    addu $a0, $s2, $zero
    sll $v0, $s0, 1
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    sll $v0, $v0, 3
    lui $v1, %hi(pak_files)
    addiu $v1, $v1, %lo(pak_files)
    sw $s1, 0x14($sp)
    addu $s1, $v0, $v1
    addu $a1, $s1, $zero
    sw $ra, 0x1C($sp)
    jal osPfsInitPak
     addu $a2, $s0, $zero
    addu $a1, $v0, $zero
    li $v0, 0x2
    bne $a1, $v0, 1f
     addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    jal osPfsInitPak
     addu $a2, $s0, $zero
    addu $a1, $v0, $zero
1:
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A284 PakLoadAsk
# WHAT IT DOES: Would ask for a file to be loaded, but does nothing.
# HOW: Empty.
# Entry: nothing used. Exit: nothing.
.section .text.PakLoadAsk, "ax", @progbits
.globl PakLoadAsk
PakLoadAsk:
    jr $ra
     nop

# @routine 8003A28C PakLoadAnswer
# WHAT IT DOES: Says that the file is loaded.
# HOW: Always 0.
# Entry: nothing. Exit: 0.
.section .text.PakLoadAnswer, "ax", @progbits
.globl PakLoadAnswer
PakLoadAnswer:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8003A294 PakLoad
# WHAT IT DOES: Loads a file from a pad's pak.
# HOW: Finds it by its names, reads it and adds its bytes up against the sum it begins with. When it is
#      not there the answer is that, or that no note or not enough room is left to make it.
# Entry: the pad, the file asked for. Exit: nothing; 0 or what went wrong is posted.
.section .text.PakLoad, "ax", @progbits
.globl PakLoad
PakLoad:
    addiu $sp, $sp, -0x48
    sw $s2, 0x30($sp)
    addu $s2, $a1, $zero
    sw $s5, 0x3C($sp)
    addu $s5, $a0, $zero
    sw $s4, 0x38($sp)
    lui $s4, %hi(pads_port_events)
    addiu $s4, $s4, %lo(pads_port_events)
    addu $a0, $s4, $zero
    sw $s1, 0x2C($sp)
    andi $s1, $s5, 0xFFFF
    sll $v0, $s1, 1
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sll $v0, $v0, 3
    lui $v1, %hi(pak_files)
    addiu $v1, $v1, %lo(pak_files)
    sw $s3, 0x34($sp)
    addu $s3, $v0, $v1
    addu $a1, $s3, $zero
    addu $a2, $s1, $zero
    sw $ra, 0x40($sp)
    jal osPfsInitPak
     sw $s0, 0x28($sp)
    addu $s0, $v0, $zero
    li $v0, 0x2
    bne $s0, $v0, 1f
     addu $a0, $s4, $zero
    addu $a1, $s3, $zero
    jal osPfsInitPak
     addu $a2, $s1, $zero
    addu $s0, $v0, $zero
1:
    bne $s0, $zero, 10f
     nop
    lw $v1, 0x0($s2)
    andi $v0, $v1, 0x1F
    bnel $v0, $zero, 10f
     li $s0, 0xF
    srl $v0, $v1, 8
    addiu $s4, $v0, 0x1
    addu $a0, $v0, $zero
    andi $v0, $v1, 0xFF
    beql $v0, $zero, 2f
     addu $s4, $a0, $zero
2:
    lw $v0, 0x4($s2)
    lui $at, %hi(pak_file_kind+0x4)
    sw $v0, %lo(pak_file_kind+0x4)($at)
    lhu $v0, 0x8($s2)
    addu $v1, $zero, $zero
    lui $at, %hi(pak_file_name)
    sh $v0, %lo(pak_file_name)($at)
    addu $v0, $s2, $v1
3:
    lbu $v0, 0x1A($v0)
    lui $at, %hi(pak_file_name+0x2)
    addu $at, $at, $v1
    sb $v0, %lo(pak_file_name+0x2)($at)
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x4
    bne $v0, $zero, 3b
     addu $v0, $s2, $v1
    addu $v1, $zero, $zero
    addu $v0, $s2, $v1
4:
    lbu $v0, 0xA($v0)
    lui $at, %hi(pak_file_name+0x6)
    addu $at, $at, $v1
    sb $v0, %lo(pak_file_name+0x6)($at)
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x10
    bne $v0, $zero, 4b
     addu $v0, $s2, $v1
    andi $t0, $s5, 0xFFFF
    sll $v0, $t0, 1
    addu $v0, $v0, $t0
    sll $v0, $v0, 2
    addu $v0, $v0, $t0
    sll $v0, $v0, 3
    lui $v1, %hi(pak_files)
    addiu $v1, $v1, %lo(pak_files)
    addu $s1, $v0, $v1
    addu $a0, $s1, $zero
    lui $a2, %hi(pak_file_kind+0x4)
    lw $a2, %lo(pak_file_kind+0x4)($a2)
    lui $v0, %hi(pak_file_name)
    addiu $v0, $v0, %lo(pak_file_name)
    addiu $a3, $v0, 0x6
    addiu $v1, $v0, 0x2
    sw $v1, 0x10($sp)
    lhu $a1, 0x0($v0)
    sll $t0, $t0, 2
    lui $v0, %hi(pak_file_numbers)
    addiu $v0, $v0, %lo(pak_file_numbers)
    addu $s3, $t0, $v0
    jal osPfsFindFile
     sw $s3, 0x14($sp)
    addu $s0, $v0, $zero
    bne $s0, $zero, 7f
     addu $a0, $s1, $zero
    lw $v0, 0x0($s2)
    sw $v0, 0x10($sp)
    lw $v0, 0x20($s2)
    sw $v0, 0x14($sp)
    lw $a1, 0x0($s3)
    addu $a2, $zero, $zero
    jal osPfsReadWriteFile
     addu $a3, $zero, $zero
    bnel $v0, $zero, 10f
     li $s0, 0xE
    addu $a1, $zero, $zero
    lw $a0, 0x20($s2)
    lw $a2, 0x0($s2)
    li $v1, 0x4
    slt $v0, $v1, $a2
    beq $v0, $zero, 6f
     addiu $a0, $a0, 0x4
5:
    lbu $v0, 0x0($a0)
    addiu $v1, $v1, 0x1
    addu $a1, $a1, $v0
    slt $v0, $v1, $a2
    bne $v0, $zero, 5b
     addiu $a0, $a0, 0x1
6:
    lw $v0, 0x20($s2)
    lw $v0, 0x0($v0)
    xor $v0, $a1, $v0
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    j 10f
     andi $s0, $v0, 0xE
7:
    addiu $a1, $sp, 0x18
    jal osPfsNumFiles
     addiu $a2, $sp, 0x1C
    lw $v1, 0x1C($sp)
    li $v0, 0x10
    bne $v1, $v0, 8f
     addu $a0, $s1, $zero
    j 10f
     li $s0, 0xC
8:
    jal osPfsFreeBlocks
     addiu $a1, $sp, 0x20
    lw $v0, 0x20($sp)
    bltzl $v0, 9f
     addiu $v0, $v0, 0xFF
9:
    sra $v0, $v0, 8
    sw $v0, 0x20($sp)
    andi $v1, $s4, 0xFFFF
    slt $v0, $v0, $v1
    bnel $v0, $zero, 10f
     li $s0, 0xD
10:
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $s0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8003A51C PakSaveAsk
# WHAT IT DOES: Would ask for a file to be saved, but does nothing.
# HOW: Empty.
# Entry: nothing used. Exit: nothing.
.section .text.PakSaveAsk, "ax", @progbits
.globl PakSaveAsk
PakSaveAsk:
    jr $ra
     nop

# @routine 8003A524 PakSaveAnswer
# WHAT IT DOES: Says that the file is saved.
# HOW: Always 0.
# Entry: nothing. Exit: 0.
.section .text.PakSaveAnswer, "ax", @progbits
.globl PakSaveAnswer
PakSaveAnswer:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8003A52C PakSave
# WHAT IT DOES: Saves a file on a pad's pak.
# HOW: Finds it by its names. When it is not there and a note and enough blocks are free, makes it; how
#      that went is not looked at. Then puts the sum of the bytes in front and writes them.
# Entry: the pad, the file. Exit: nothing; 0 or what went wrong is posted.
.section .text.PakSave, "ax", @progbits
.globl PakSave
PakSave:
    addiu $sp, $sp, -0x50
    sw $s3, 0x3C($sp)
    addu $s3, $a1, $zero
    sw $s5, 0x44($sp)
    addu $s5, $a0, $zero
    sw $s4, 0x40($sp)
    lui $s4, %hi(pads_port_events)
    addiu $s4, $s4, %lo(pads_port_events)
    addu $a0, $s4, $zero
    sw $s1, 0x34($sp)
    andi $s1, $s5, 0xFFFF
    sll $v0, $s1, 1
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sll $v0, $v0, 3
    lui $v1, %hi(pak_files)
    addiu $v1, $v1, %lo(pak_files)
    sw $s2, 0x38($sp)
    addu $s2, $v0, $v1
    addu $a1, $s2, $zero
    addu $a2, $s1, $zero
    sw $ra, 0x48($sp)
    jal osPfsInitPak
     sw $s0, 0x30($sp)
    addu $s0, $v0, $zero
    li $v0, 0x2
    bne $s0, $v0, 1f
     addu $a0, $s4, $zero
    addu $a1, $s2, $zero
    jal osPfsInitPak
     addu $a2, $s1, $zero
    addu $s0, $v0, $zero
1:
    bne $s0, $zero, 11f
     nop
    lw $v0, 0x0($s3)
    srl $v1, $v0, 8
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 2f
     addiu $s2, $v1, 0x1
    addu $s2, $v1, $zero
2:
    andi $v0, $s2, 0xFFFF
    sll $v0, $v0, 8
    lui $at, %hi(pak_file_kind)
    sw $v0, %lo(pak_file_kind)($at)
    lw $v0, 0x4($s3)
    lui $at, %hi(pak_file_kind+0x4)
    sw $v0, %lo(pak_file_kind+0x4)($at)
    lhu $v0, 0x8($s3)
    addu $v1, $zero, $zero
    lui $at, %hi(pak_file_name)
    sh $v0, %lo(pak_file_name)($at)
    addu $v0, $s3, $v1
3:
    lbu $v0, 0x1A($v0)
    lui $at, %hi(pak_file_name+0x2)
    addu $at, $at, $v1
    sb $v0, %lo(pak_file_name+0x2)($at)
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x4
    bne $v0, $zero, 3b
     addu $v0, $s3, $v1
    addu $v1, $zero, $zero
    addu $v0, $s3, $v1
4:
    lbu $v0, 0xA($v0)
    lui $at, %hi(pak_file_name+0x6)
    addu $at, $at, $v1
    sb $v0, %lo(pak_file_name+0x6)($at)
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x10
    bne $v0, $zero, 4b
     addu $v0, $s3, $v1
    andi $t0, $s5, 0xFFFF
    sll $v0, $t0, 1
    addu $v0, $v0, $t0
    sll $v0, $v0, 2
    addu $v0, $v0, $t0
    sll $v0, $v0, 3
    lui $v1, %hi(pak_files)
    addiu $v1, $v1, %lo(pak_files)
    addu $s1, $v0, $v1
    addu $a0, $s1, $zero
    lui $a2, %hi(pak_file_kind+0x4)
    lw $a2, %lo(pak_file_kind+0x4)($a2)
    lui $v0, %hi(pak_file_name)
    addiu $v0, $v0, %lo(pak_file_name)
    addiu $a3, $v0, 0x6
    addiu $v1, $v0, 0x2
    sw $v1, 0x10($sp)
    lhu $a1, 0x0($v0)
    sll $t0, $t0, 2
    lui $v0, %hi(pak_file_numbers)
    addiu $v0, $v0, %lo(pak_file_numbers)
    addu $t0, $t0, $v0
    jal osPfsFindFile
     sw $t0, 0x14($sp)
    addu $s0, $v0, $zero
    li $v0, 0x5
    bne $s0, $v0, 8f
     addu $a0, $s1, $zero
    addiu $a1, $sp, 0x20
    jal osPfsNumFiles
     addiu $a2, $sp, 0x24
    lw $v1, 0x24($sp)
    li $v0, 0x10
    bne $v1, $v0, 5f
     addu $s0, $zero, $zero
    j 7f
     li $s0, 0xC
5:
    addu $a0, $s1, $zero
    jal osPfsFreeBlocks
     addiu $a1, $sp, 0x28
    lw $v0, 0x28($sp)
    bltzl $v0, 6f
     addiu $v0, $v0, 0xFF
6:
    sra $v0, $v0, 8
    sw $v0, 0x28($sp)
    andi $v1, $s2, 0xFFFF
    slt $v0, $v0, $v1
    bnel $v0, $zero, 7f
     li $s0, 0xD
7:
    bne $s0, $zero, 11f
     andi $t0, $s5, 0xFFFF
    sll $a0, $t0, 1
    addu $a0, $a0, $t0
    sll $a0, $a0, 2
    addu $a0, $a0, $t0
    sll $a0, $a0, 3
    lui $v0, %hi(pak_files)
    addiu $v0, $v0, %lo(pak_files)
    addu $a0, $a0, $v0
    lui $a2, %hi(pak_file_kind+0x4)
    lw $a2, %lo(pak_file_kind+0x4)($a2)
    lui $v0, %hi(pak_file_name)
    addiu $v0, $v0, %lo(pak_file_name)
    addiu $a3, $v0, 0x6
    addiu $v1, $v0, 0x2
    sw $v1, 0x10($sp)
    lhu $a1, 0x0($v0)
    lui $v1, %hi(pak_file_kind)
    lw $v1, %lo(pak_file_kind)($v1)
    sll $t0, $t0, 2
    lui $v0, %hi(pak_file_numbers)
    addiu $v0, $v0, %lo(pak_file_numbers)
    addu $t0, $t0, $v0
    sw $t0, 0x18($sp)
    jal osPfsAllocateFile
     sw $v1, 0x14($sp)
8:
    bne $s0, $zero, 11f
     nop
    lw $a2, 0x0($s3)
    andi $v0, $a2, 0x1F
    bne $v0, $zero, 11f
     li $s0, 0xF
    lw $a0, 0x20($s3)
    addu $a1, $zero, $zero
    li $v1, 0x4
    slt $v0, $v1, $a2
    beq $v0, $zero, 10f
     addiu $a0, $a0, 0x4
9:
    lbu $v0, 0x0($a0)
    addiu $v1, $v1, 0x1
    addu $a1, $a1, $v0
    slt $v0, $v1, $a2
    bne $v0, $zero, 9b
     addiu $a0, $a0, 0x1
10:
    lw $v0, 0x20($s3)
    andi $v1, $s5, 0xFFFF
    sll $a0, $v1, 1
    addu $a0, $a0, $v1
    sll $a0, $a0, 2
    addu $a0, $a0, $v1
    sw $a1, 0x0($v0)
    lw $v0, 0x0($s3)
    sll $a0, $a0, 3
    sll $v1, $v1, 2
    sw $v0, 0x10($sp)
    lw $a1, 0x20($s3)
    li $a2, 0x1
    addu $a3, $zero, $zero
    sw $a1, 0x14($sp)
    lui $a1, %hi(pak_file_numbers)
    addu $a1, $a1, $v1
    lw $a1, %lo(pak_file_numbers)($a1)
    lui $v0, %hi(pak_files)
    addiu $v0, $v0, %lo(pak_files)
    jal osPfsReadWriteFile
     addu $a0, $a0, $v0
    addu $s0, $v0, $zero
11:
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $s0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8003A854 PakListAsk
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty; it stands where the call that asks for the files to be listed would be.
# Entry: nothing. Exit: nothing.
.section .text.PakListAsk, "ax", @progbits
.globl PakListAsk
PakListAsk:
    jr $ra
     nop

# @routine 8003A85C PakListAnswer
# WHAT IT DOES: Says that the files are listed. Nothing is known to reach it.
# HOW: Always 0.
# Entry: nothing. Exit: 0.
.section .text.PakListAnswer, "ax", @progbits
.globl PakListAnswer
PakListAnswer:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8003A864 PakList
# WHAT IT DOES: Lists the files on a pad's pak.
# HOW: Each pad has 16 lines in the list; a note that cannot be read gives a line without a game code.
# Entry: the pad, the list. Exit: nothing; 0 or why the pak was not ready is posted.
.section .text.PakList, "ax", @progbits
.globl PakList
PakList:
    addiu $sp, $sp, -0x50
    sw $s3, 0x3C($sp)
    addu $s3, $a1, $zero
    sw $s0, 0x30($sp)
    andi $s0, $a0, 0xFFFF
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    sll $v0, $s0, 1
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    sw $s2, 0x38($sp)
    sll $s2, $v0, 3
    lui $a1, %hi(pak_files)
    addiu $a1, $a1, %lo(pak_files)
    addu $a1, $s2, $a1
    addu $a2, $s0, $zero
    sw $ra, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    jal osPfsInitPak
     sw $s1, 0x34($sp)
    bne $v0, $zero, 6f
     nop
    addu $s1, $zero, $zero
    addu $s5, $s2, $zero
    addiu $s4, $sp, 0x1E
    addiu $s2, $sp, 0x1A
    sll $s0, $s0, 4
1:
    lui $a0, %hi(pak_files)
    addiu $a0, $a0, %lo(pak_files)
    addu $a0, $s5, $a0
    addu $a1, $s1, $zero
    jal osPfsFileState
     addiu $a2, $sp, 0x10
    beq $v0, $zero, 2f
     sll $v0, $s0, 3
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $v0, $v0, $s3
    sw $zero, 0x4($v0)
    j 5f
     sh $zero, 0x8($v0)
2:
    addu $v0, $v0, $s0
    lw $v1, 0x10($sp)
    sll $v0, $v0, 2
    addu $v0, $v0, $s3
    sw $v1, 0x0($v0)
    lw $v1, 0x14($sp)
    addu $a0, $zero, $zero
    sw $v1, 0x4($v0)
    lhu $v1, 0x18($sp)
    addu $a2, $v0, $zero
    addu $a1, $s4, $zero
    sh $v1, 0x8($a2)
3:
    lbu $v1, 0x0($a1)
    addu $v0, $a2, $a0
    addiu $a0, $a0, 0x1
    sb $v1, 0xA($v0)
    slti $v0, $a0, 0x10
    bne $v0, $zero, 3b
     addiu $a1, $a1, 0x1
    addu $a0, $zero, $zero
    sll $v0, $s0, 3
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $a2, $v0, $s3
    addu $a1, $s2, $zero
4:
    lbu $v1, 0x0($a1)
    addu $v0, $a2, $a0
    addiu $a0, $a0, 0x1
    sb $v1, 0x1A($v0)
    slti $v0, $a0, 0x4
    bne $v0, $zero, 4b
     addiu $a1, $a1, 0x1
5:
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x10
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x1
    addu $v0, $zero, $zero
6:
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8003A9DC PakEraseListedAsk
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty; it stands where the call that asks for a listed file to be erased would be.
# Entry: nothing. Exit: nothing.
.section .text.PakEraseListedAsk, "ax", @progbits
.globl PakEraseListedAsk
PakEraseListedAsk:
    jr $ra
     nop

# @routine 8003A9E4 PakEraseListedAnswer
# WHAT IT DOES: Says that the file is erased. Nothing is known to reach it.
# HOW: Always 0.
# Entry: nothing. Exit: 0.
.section .text.PakEraseListedAnswer, "ax", @progbits
.globl PakEraseListedAnswer
PakEraseListedAnswer:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8003A9EC PakEraseListed
# WHAT IT DOES: Erases one of the listed files from a pad's pak.
# HOW: By the names in the list; the line is cleared when it is gone.
# Entry: the pad, the file's place in the list, the list. Exit: nothing; the library's answer is posted.
.section .text.PakEraseListed, "ax", @progbits
.globl PakEraseListed
PakEraseListed:
    addiu $sp, $sp, -0x30
    sw $s3, 0x24($sp)
    addu $s3, $a2, $zero
    sw $s0, 0x18($sp)
    andi $s0, $a0, 0xFFFF
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    sw $s2, 0x20($sp)
    addu $s2, $a1, $zero
    sll $v0, $s0, 1
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    sll $v0, $v0, 3
    lui $v1, %hi(pak_files)
    addiu $v1, $v1, %lo(pak_files)
    sw $s1, 0x1C($sp)
    addu $s1, $v0, $v1
    addu $a1, $s1, $zero
    sw $ra, 0x28($sp)
    jal osPfsInitPak
     addu $a2, $s0, $zero
    bne $v0, $zero, 1f
     sll $v1, $s0, 4
    andi $v0, $s2, 0xFFFF
    addu $v1, $v1, $v0
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $s0, $v0, $s3
    lhu $a1, 0x8($s0)
    addiu $v0, $s0, 0x1A
    sw $v0, 0x10($sp)
    lw $a2, 0x4($s0)
    addu $a0, $s1, $zero
    jal osPfsDeleteFile
     addiu $a3, $s0, 0xA
    bne $v0, $zero, 1f
     nop
    sh $zero, 0x8($s0)
    sw $zero, 0x4($s0)
    sw $zero, 0x0($s0)
1:
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8003AAC4 PakEraseAsk
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty; it stands where the call that asks for a file to be erased would be.
# Entry: nothing. Exit: nothing.
.section .text.PakEraseAsk, "ax", @progbits
.globl PakEraseAsk
PakEraseAsk:
    jr $ra
     nop

# @routine 8003AACC PakEraseAnswer
# WHAT IT DOES: Says that the file is erased. Nothing is known to reach it.
# HOW: Always 0.
# Entry: nothing. Exit: 0.
.section .text.PakEraseAnswer, "ax", @progbits
.globl PakEraseAnswer
PakEraseAnswer:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8003AAD4 PakErase
# WHAT IT DOES: Erases a file from a pad's pak.
# HOW: By its names, which are cleared when it is gone.
# Entry: the pad, the file. Exit: nothing; the library's answer is posted.
.section .text.PakErase, "ax", @progbits
.globl PakErase
PakErase:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a1, $zero
    andi $a2, $a0, 0xFFFF
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    sll $v0, $a2, 1
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 3
    lui $v1, %hi(pak_files)
    addiu $v1, $v1, %lo(pak_files)
    sw $s1, 0x1C($sp)
    addu $s1, $v0, $v1
    sw $ra, 0x20($sp)
    jal osPfsInitPak
     addu $a1, $s1, $zero
    bne $v0, $zero, 1f
     addu $a0, $s1, $zero
    lhu $a1, 0x8($s0)
    addiu $v0, $s0, 0x1A
    sw $v0, 0x10($sp)
    lw $a2, 0x4($s0)
    jal osPfsDeleteFile
     addiu $a3, $s0, 0xA
    bne $v0, $zero, 1f
     nop
    sh $zero, 0x8($s0)
    sw $zero, 0x4($s0)
1:
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003AB74 PakMeasureAsk
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty; it stands where the call that asks for the pak to be measured would be.
# Entry: nothing. Exit: nothing.
.section .text.PakMeasureAsk, "ax", @progbits
.globl PakMeasureAsk
PakMeasureAsk:
    jr $ra
     nop

# @routine 8003AB7C PakMeasureAnswer
# WHAT IT DOES: Says that the pak is measured. Nothing is known to reach it.
# HOW: Always 0.
# Entry: nothing. Exit: 0.
.section .text.PakMeasureAnswer, "ax", @progbits
.globl PakMeasureAnswer
PakMeasureAnswer:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8003AB84 PakMeasure
# WHAT IT DOES: Measures how much is free on a pak and how many files it has.
# HOW: Sets up the pak asked for, but then always measures the first pad's.
# Entry: the pad. Exit: nothing; the library's last answer is posted.
.section .text.PakMeasure, "ax", @progbits
.globl PakMeasure
PakMeasure:
    addiu $sp, $sp, -0x20
    andi $a2, $a0, 0xFFFF
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    sll $a1, $a1, 2
    addu $a1, $a1, $a2
    sll $a1, $a1, 3
    sw $s0, 0x18($sp)
    lui $s0, %hi(pak_files)
    addiu $s0, $s0, %lo(pak_files)
    sw $ra, 0x1C($sp)
    jal osPfsInitPak
     addu $a1, $a1, $s0
    bne $v0, $zero, 2f
     nop
    lui $a1, %hi(pak_free_bytes)
    addiu $a1, $a1, %lo(pak_free_bytes)
    jal osPfsFreeBlocks
     addu $a0, $s0, $zero
    bne $v0, $zero, 1f
     addu $a0, $s0, $zero
    lui $a2, %hi(pak_file_count)
    addiu $a2, $a2, %lo(pak_file_count)
    jal osPfsNumFiles
     addiu $a1, $sp, 0x10
    beq $v0, $zero, 2f
     nop
    lui $at, %hi(pak_file_count)
    j 2f
     sw $zero, %lo(pak_file_count)($at)
1:
    lui $at, %hi(pak_free_bytes)
    sw $zero, %lo(pak_free_bytes)($at)
2:
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
