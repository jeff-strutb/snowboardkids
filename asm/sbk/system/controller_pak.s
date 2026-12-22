# The Controller Pak: loading and saving a player's game, and listing, erasing
# and counting the files on a pak. Each job comes twice: a call that posts the
# command and waits, and the work itself, done by the controllers' thread.

.set noreorder
.set noat
.set nomacro

# @routine 80000C48 PakCheck
# WHAT IT DOES: Has a pad's Controller Pak looked at and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: pad. Exit: nothing; pak_findings what it is.
.section .text.PakCheck, "ax", @progbits
.globl PakCheck
PakCheck:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    andi $a3, $a0, 0xFFFF
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0x20
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80000C94 PakCheckDo
# WHAT IT DOES: Looks what is in a pad's slot.
# HOW: Sets the pak up, once more when it was changed, and turns the answer
#   into what the loading screen shows. A pak without a file system may be a
#   Rumble Pak.
# Entry: pad. Exit: nothing; pak_findings, and pak_done counts up when the pad
#   needs no more looking at.
.section .text.PakCheckDo, "ax", @progbits
.globl PakCheckDo
PakCheckDo:
    andi $a2, $a0, 0xFFFF
    sll $t6, $a2, 2
    subu $t6, $t6, $a2
    addiu $sp, $sp, -0x28
    sll $t6, $t6, 2
    addu $t6, $t6, $a2
    lui $t7, %hi(controller_paks)
    sw $a0, 0x28($sp)
    addiu $t7, $t7, %lo(controller_paks)
    sll $t6, $t6, 3
    sw $ra, 0x14($sp)
    addu $a1, $t6, $t7
    lui $a0, %hi(controllers_events)
    addiu $a0, $a0, %lo(controllers_events)
    sw $a1, 0x20($sp)
    sh $a2, 0x2A($sp)
    jal osPfsInitPak
     sw $a2, 0x1C($sp)
    lw $a1, 0x20($sp)
    lw $a2, 0x1C($sp)
    lhu $a3, 0x2A($sp)
    li $at, 0x2
    bne $v0, $at, 1f
     lui $a0, %hi(controllers_events)
    addiu $a0, $a0, %lo(controllers_events)
    jal osPfsInitPak
     sh $a3, 0x2A($sp)
    lhu $a3, 0x2A($sp)
    nop
1:
    bne $v0, $zero, 2f
     li $t8, 0x1
    sll $t9, $a3, 1
    lui $at, %hi(pak_findings)
    addu $at, $at, $t9
    sh $t8, %lo(pak_findings)($at)
2:
    li $at, 0x1
    beq $v0, $at, 3f
     li $t0, 0xA
    li $at, 0xB
    bne $v0, $at, 4f
3:
     sll $t1, $a3, 1
    lui $at, %hi(pak_findings)
    addu $at, $at, $t1
    sh $t0, %lo(pak_findings)($at)
4:
    li $at, 0xA
    bne $v0, $at, 6f
     sll $t2, $a3, 1
    lui $t4, %hi(pad_has_rumble)
    addu $t4, $t4, $a3
    lbu $t4, %lo(pad_has_rumble)($t4)
    lui $t3, %hi(pak_findings)
    addiu $t3, $t3, %lo(pak_findings)
    li $at, 0x1
    bne $t4, $at, 5f
     addu $v1, $t2, $t3
    li $t5, 0x10
    b 6f
     sh $t5, 0x0($v1)
5:
    li $t6, 0x7
    sh $t6, 0x0($v1)
6:
    beq $v0, $zero, 7f
     lui $t7, %hi(pak_done)
    addiu $t7, $t7, %lo(pak_done)
    addu $v0, $a3, $t7
    lbu $t8, 0x0($v0)
    nop
    addiu $t9, $t8, 0x1
    sb $t9, 0x0($v0)
7:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80000DB4 PakFindGame
# WHAT IT DOES: Has the game's file looked for on a pad's pak and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: pad. Exit: nothing; pak_findings what was found.
.section .text.PakFindGame, "ax", @progbits
.globl PakFindGame
PakFindGame:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    andi $a3, $a0, 0xFFFF
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0x30
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80000E00 PakFindGameDo
# WHAT IT DOES: Looks for the game's file on a pad's pak.
# HOW: When it is not there, looks whether one could be made: a free note and
#   enough free blocks.
# Entry: pad. Exit: nothing; pak_findings, save_file_numbers the file's number, and
#   pak_done counts up when there is no file.
.section .text.PakFindGameDo, "ax", @progbits
.globl PakFindGameDo
PakFindGameDo:
    addiu $sp, $sp, -0x48
    lui $t0, %hi(save_file_state)
    addiu $t0, $t0, %lo(save_file_state)
    sw $s0, 0x20($sp)
    andi $s0, $a0, 0xFFFF
    sw $a0, 0x48($sp)
    lui $t7, 0x4E53                      # 0x4E534B45
    li $t6, 0x7900
    ori $t7, $t7, 0x4B45
    li $t8, 0x4542
    lui $a0, %hi(D_800B3108)
    lui $v0, %hi(save_file_state)
    lui $v1, %hi(save_file_ext)
    sw $ra, 0x24($sp)
    sw $t6, 0x0($t0)
    sw $t7, 0x4($t0)
    sh $t8, 0x8($t0)
    addiu $v1, $v1, %lo(save_file_ext)
    addiu $v0, $v0, %lo(save_file_state)
    addiu $a0, $a0, %lo(D_800B3108)
1:
    lbu $t9, 0x0($v1)
    addiu $v1, $v1, 0x1
    sltu $at, $v1, $a0
    addiu $v0, $v0, 0x1
    bne $at, $zero, 1b
     sb $t9, 0x9($v0)
    lui $v0, %hi(save_file_state)
    lui $v1, %hi(save_file_name)
    lui $a0, %hi(save_file_ext)
    addiu $a0, $a0, %lo(save_file_ext)
    addiu $v1, $v1, %lo(save_file_name)
    addiu $v0, $v0, %lo(save_file_state)
2:
    lbu $t1, 0x0($v1)
    lbu $t2, 0x1($v1)
    lbu $t3, 0x2($v1)
    lbu $t4, 0x3($v1)
    addiu $v1, $v1, 0x4
    addiu $v0, $v0, 0x4
    sb $t1, 0xA($v0)
    sb $t2, 0xB($v0)
    sb $t3, 0xC($v0)
    bne $v1, $a0, 2b
     sb $t4, 0xD($v0)
    sll $t5, $s0, 2
    subu $t5, $t5, $s0
    sll $t5, $t5, 2
    addu $t5, $t5, $s0
    lui $t6, %hi(controller_paks)
    addiu $t6, $t6, %lo(controller_paks)
    sll $t5, $t5, 3
    addu $a1, $t5, $t6
    lui $a0, %hi(controllers_events)
    addiu $a0, $a0, %lo(controllers_events)
    sw $a1, 0x30($sp)
    jal osPfsInitPak
     move $a2, $s0
    lui $t0, %hi(save_file_state)
    addiu $t0, $t0, %lo(save_file_state)
    lui $t9, %hi(save_file_numbers)
    addiu $t9, $t9, %lo(save_file_numbers)
    lui $t7, %hi(save_file_state+0xA)
    sll $t8, $s0, 2
    addu $t1, $t8, $t9
    addiu $t7, $t7, %lo(save_file_state+0xA)
    lhu $a1, 0x8($t0)
    lw $a2, 0x4($t0)
    lw $a0, 0x30($sp)
    lui $a3, %hi(save_file_state+0xE)
    addiu $a3, $a3, %lo(save_file_state+0xE)
    sw $t7, 0x10($sp)
    jal osPfsFindFile
     sw $t1, 0x14($sp)
    bne $v0, $zero, 3f
     move $a3, $v0
    sll $t3, $s0, 1
    lui $at, %hi(pak_findings)
    addu $at, $at, $t3
    li $t2, 0x2
    b 7f
     sh $t2, %lo(pak_findings)($at)
3:
    lw $a0, 0x30($sp)
    addiu $a1, $sp, 0x40
    addiu $a2, $sp, 0x3C
    jal osPfsNumFiles
     sw $a3, 0x44($sp)
    lw $t4, 0x3C($sp)
    lw $a3, 0x44($sp)
    li $at, 0x10
    bne $t4, $at, 4f
     addiu $a1, $sp, 0x38
    sll $t6, $s0, 1
    lui $at, %hi(pak_findings)
    addu $at, $at, $t6
    li $t5, 0xC
    b 7f
     sh $t5, %lo(pak_findings)($at)
4:
    lw $a0, 0x30($sp)
    jal osPfsFreeBlocks
     sw $a3, 0x44($sp)
    lw $v1, 0x38($sp)
    lw $a3, 0x44($sp)
    bgez $v1, 5f
     sra $t7, $v1, 8
    addiu $at, $v1, 0xFF
    sra $t7, $at, 8
5:
    slti $at, $t7, 0x79
    beq $at, $zero, 6f
     li $t8, 0xB
    sll $t9, $s0, 1
    lui $at, %hi(pak_findings)
    addu $at, $at, $t9
    b 7f
     sh $t8, %lo(pak_findings)($at)
6:
    li $at, 0x5
    bne $a3, $at, 7f
     li $t1, 0x9
    sll $t2, $s0, 1
    lui $at, %hi(pak_findings)
    addu $at, $at, $t2
    sh $t1, %lo(pak_findings)($at)
7:
    beq $a3, $zero, 8f
     lui $t3, %hi(pak_done)
    addiu $t3, $t3, %lo(pak_done)
    addu $v0, $s0, $t3
    lbu $t4, 0x0($v0)
    nop
    addiu $t5, $t4, 0x1
    sb $t5, 0x0($v0)
8:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80001010 PakLoadGame
# WHAT IT DOES: Has a player's game loaded from the pak and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: pad. Exit: nothing; pak_tries is 0 when it was read well.
.section .text.PakLoadGame, "ax", @progbits
.globl PakLoadGame
PakLoadGame:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    andi $a3, $a0, 0xFFFF
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0x40
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8000105C PakLoadGameDo
# WHAT IT DOES: Loads a player's game from the pak.
# HOW: Reads the file, adds its bytes up against the sum it starts with and
#   has the records looked over. When the sum is right but a record is not,
#   the count of failed tries stays as it is.
# Entry: pad. Exit: nothing; pak_tries is 0 after a good load and counts the
#   failed tries; pak_done counts up after a good one or the third bad one.
.section .text.PakLoadGameDo, "ax", @progbits
.globl PakLoadGameDo
PakLoadGameDo:
    addiu $sp, $sp, -0x50
    sw $s0, 0x20($sp)
    andi $s0, $a0, 0xFFFF
    sll $t6, $s0, 2
    subu $t6, $t6, $s0
    sll $t6, $t6, 2
    addu $t6, $t6, $s0
    lui $t7, %hi(controller_paks)
    sw $a0, 0x50($sp)
    addiu $t7, $t7, %lo(controller_paks)
    sll $t6, $t6, 3
    sw $ra, 0x24($sp)
    addu $a1, $t6, $t7
    lui $a0, %hi(controllers_events)
    sh $zero, 0x42($sp)
    addiu $a0, $a0, %lo(controllers_events)
    sw $a1, 0x34($sp)
    move $a2, $s0
    jal osPfsInitPak
     sw $s0, 0x30($sp)
    lui $t0, %hi(save_file_state)
    addiu $t0, $t0, %lo(save_file_state)
    lui $t8, 0x4E53                      # 0x4E534B45
    ori $t8, $t8, 0x4B45
    li $t9, 0x4542
    lui $v1, %hi(save_file_state)
    lui $a0, %hi(save_file_ext)
    lui $v0, %hi(D_800B3108)
    sw $t8, 0x4($t0)
    sh $t9, 0x8($t0)
    addiu $v0, $v0, %lo(D_800B3108)
    addiu $a0, $a0, %lo(save_file_ext)
    addiu $v1, $v1, %lo(save_file_state)
1:
    lbu $t1, 0x0($a0)
    addiu $a0, $a0, 0x1
    sltu $at, $a0, $v0
    addiu $v1, $v1, 0x1
    bne $at, $zero, 1b
     sb $t1, 0x9($v1)
    lui $v1, %hi(save_file_state)
    lui $v0, %hi(save_file_name)
    lui $a0, %hi(save_file_ext)
    addiu $a0, $a0, %lo(save_file_ext)
    addiu $v0, $v0, %lo(save_file_name)
    addiu $v1, $v1, %lo(save_file_state)
2:
    lbu $t2, 0x0($v0)
    addiu $v0, $v0, 0x1
    sltu $at, $v0, $a0
    addiu $v1, $v1, 0x1
    bne $at, $zero, 2b
     sb $t2, 0xD($v1)
    lui $t5, %hi(save_file_numbers)
    addiu $t5, $t5, %lo(save_file_numbers)
    lui $t3, %hi(save_file_state+0xA)
    sll $t4, $s0, 2
    addu $v1, $t4, $t5
    addiu $t3, $t3, %lo(save_file_state+0xA)
    lw $a0, 0x34($sp)
    lhu $a1, 0x8($t0)
    lw $a2, 0x4($t0)
    lui $a3, %hi(save_file_state+0xE)
    addiu $a3, $a3, %lo(save_file_state+0xE)
    sw $t3, 0x10($sp)
    sw $v1, 0x14($sp)
    jal osPfsFindFile
     sw $v1, 0x2C($sp)
    sll $t7, $s0, 4
    subu $t7, $t7, $s0
    sll $t7, $t7, 3
    addu $t7, $t7, $s0
    sll $t7, $t7, 5
    lw $v1, 0x2C($sp)
    subu $t7, $t7, $s0
    lui $t8, %hi(save_records)
    addiu $t8, $t8, %lo(save_records)
    sll $t7, $t7, 3
    addu $t0, $t7, $t8
    lw $a0, 0x34($sp)
    li $t6, 0x78E0
    lw $a1, 0x0($v1)
    sw $t6, 0x10($sp)
    sw $t0, 0x14($sp)
    sw $t0, 0x28($sp)
    move $a2, $zero
    jal osPfsReadWriteFile
     move $a3, $zero
    lw $t0, 0x28($sp)
    bne $v0, $zero, 7f
     move $a2, $v0
    move $v1, $zero
    addiu $v0, $t0, 0x4
    li $a1, 0x4
    li $a0, 0x78E0
3:
    lbu $t9, 0x0($v0)
    lbu $t1, 0x1($v0)
    lbu $t2, 0x2($v0)
    addu $v1, $v1, $t9
    lbu $t3, 0x3($v0)
    addu $v1, $v1, $t1
    addiu $a1, $a1, 0x4
    addu $v1, $v1, $t2
    addiu $v0, $v0, 0x4
    bne $a1, $a0, 3b
     addu $v1, $v1, $t3
    lw $t4, 0x0($t0)
    li $t5, 0x1
    beq $v1, $t4, 4f
     lui $t8, %hi(pak_tries)
    sh $t5, 0x42($sp)
4:
    lhu $t6, 0x42($sp)
    addiu $t8, $t8, %lo(pak_tries)
    bne $t6, $zero, 6f
     addu $v0, $s0, $t8
    lw $a0, 0x30($sp)
    jal SaveValuesLookOver
     sw $a2, 0x44($sp)
    lw $a2, 0x44($sp)
    bne $v0, $zero, 5f
     lui $t7, %hi(pak_tries)
    lui $at, %hi(pak_tries)
    addu $at, $at, $s0
    sb $zero, %lo(pak_tries)($at)
5:
    addiu $t7, $t7, %lo(pak_tries)
    b 8f
     addu $v0, $s0, $t7
6:
    lbu $t9, 0x0($v0)
    nop
    addiu $t1, $t9, 0x1
    b 8f
     sb $t1, 0x0($v0)
7:
    lui $t2, %hi(pak_tries)
    addiu $t2, $t2, %lo(pak_tries)
    addu $v0, $s0, $t2
    lbu $t3, 0x0($v0)
    nop
    addiu $t4, $t3, 0x1
    sb $t4, 0x0($v0)
8:
    bne $a2, $zero, 9f
     lui $t7, %hi(pak_done)
    lbu $t5, 0x0($v0)
    nop
    beq $t5, $zero, 10f
     nop
9:
    lbu $t6, 0x0($v0)
    li $at, 0x3
    bne $t6, $at, 11f
10:
     addiu $t7, $t7, %lo(pak_done)
    addu $v0, $s0, $t7
    lbu $t8, 0x0($v0)
    nop
    addiu $t9, $t8, 0x1
    sb $t9, 0x0($v0)
11:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 800012CC PakSaveGame
# WHAT IT DOES: Has a player's game saved on the pak and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: pad. Exit: nothing; pak_tries is 0 when it was written well.
.section .text.PakSaveGame, "ax", @progbits
.globl PakSaveGame
PakSaveGame:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    andi $a3, $a0, 0xFFFF
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0x50
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80001318 PakSaveGameDo
# WHAT IT DOES: Saves a player's game on the pak.
# HOW: Finds the file, or makes it, puts the sum of all bytes in front and
#   writes it.
# Entry: pad. Exit: nothing; pak_tries is 0 when it went well, else one more.
.section .text.PakSaveGameDo, "ax", @progbits
.globl PakSaveGameDo
PakSaveGameDo:
    addiu $sp, $sp, -0x50
    lui $t0, %hi(save_file_state)
    addiu $t0, $t0, %lo(save_file_state)
    sw $s0, 0x28($sp)
    andi $s0, $a0, 0xFFFF
    sw $a0, 0x50($sp)
    lui $t7, 0x4E53                      # 0x4E534B45
    li $t6, 0x7900
    ori $t7, $t7, 0x4B45
    li $t8, 0x4542
    lui $a0, %hi(D_800B3108)
    lui $v0, %hi(save_file_state)
    lui $v1, %hi(save_file_ext)
    sw $ra, 0x2C($sp)
    sw $t6, 0x0($t0)
    sw $t7, 0x4($t0)
    sh $t8, 0x8($t0)
    addiu $v1, $v1, %lo(save_file_ext)
    addiu $v0, $v0, %lo(save_file_state)
    addiu $a0, $a0, %lo(D_800B3108)
1:
    lbu $t9, 0x0($v1)
    addiu $v1, $v1, 0x1
    sltu $at, $v1, $a0
    addiu $v0, $v0, 0x1
    bne $at, $zero, 1b
     sb $t9, 0x9($v0)
    lui $v0, %hi(save_file_state)
    lui $v1, %hi(save_file_name)
    lui $a0, %hi(save_file_ext)
    addiu $a0, $a0, %lo(save_file_ext)
    addiu $v1, $v1, %lo(save_file_name)
    addiu $v0, $v0, %lo(save_file_state)
2:
    lbu $t1, 0x0($v1)
    addiu $v1, $v1, 0x1
    sltu $at, $v1, $a0
    addiu $v0, $v0, 0x1
    bne $at, $zero, 2b
     sb $t1, 0xD($v0)
    sll $t2, $s0, 2
    subu $t2, $t2, $s0
    sll $t2, $t2, 2
    addu $t2, $t2, $s0
    lui $t3, %hi(controller_paks)
    addiu $t3, $t3, %lo(controller_paks)
    sll $t2, $t2, 3
    addu $a1, $t2, $t3
    lui $a0, %hi(controllers_events)
    addiu $a0, $a0, %lo(controllers_events)
    sw $a1, 0x34($sp)
    jal osPfsInitPak
     move $a2, $s0
    lui $t0, %hi(save_file_state)
    addiu $t0, $t0, %lo(save_file_state)
    lui $t6, %hi(save_file_numbers)
    addiu $t6, $t6, %lo(save_file_numbers)
    lui $t4, %hi(save_file_state+0xA)
    sll $t5, $s0, 2
    addu $v1, $t5, $t6
    addiu $t4, $t4, %lo(save_file_state+0xA)
    lhu $a1, 0x8($t0)
    lw $a2, 0x4($t0)
    lw $a0, 0x34($sp)
    lui $a3, %hi(save_file_state+0xE)
    addiu $a3, $a3, %lo(save_file_state+0xE)
    sw $t4, 0x10($sp)
    sw $v1, 0x14($sp)
    jal osPfsFindFile
     sw $v1, 0x30($sp)
    lui $t0, %hi(save_file_state)
    li $at, 0x5
    bne $v0, $at, 3f
     addiu $t0, $t0, %lo(save_file_state)
    lw $t9, 0x30($sp)
    lui $t7, %hi(save_file_state+0xA)
    addiu $t7, $t7, %lo(save_file_state+0xA)
    lw $a0, 0x34($sp)
    lhu $a1, 0x8($t0)
    lw $a2, 0x4($t0)
    lui $a3, %hi(save_file_state+0xE)
    li $t8, 0x7900
    sw $t8, 0x14($sp)
    addiu $a3, $a3, %lo(save_file_state+0xE)
    sw $t7, 0x10($sp)
    jal osPfsAllocateFile
     sw $t9, 0x18($sp)
3:
    sll $t1, $s0, 4
    subu $t1, $t1, $s0
    sll $t1, $t1, 3
    addu $t1, $t1, $s0
    sll $t1, $t1, 5
    subu $t1, $t1, $s0
    lui $t2, %hi(save_records)
    addiu $t2, $t2, %lo(save_records)
    sll $t1, $t1, 3
    addu $t0, $t1, $t2
    move $v1, $zero
    addiu $v0, $t0, 0x4
    li $a1, 0x4
    li $a0, 0x78E0
4:
    lbu $t3, 0x0($v0)
    lbu $t4, 0x1($v0)
    lbu $t5, 0x2($v0)
    addu $v1, $v1, $t3
    lbu $t6, 0x3($v0)
    addu $v1, $v1, $t4
    addiu $a1, $a1, 0x4
    addu $v1, $v1, $t5
    addiu $v0, $v0, 0x4
    bne $a1, $a0, 4b
     addu $v1, $v1, $t6
    lw $t7, 0x30($sp)
    sw $v1, 0x0($t0)
    lw $a1, 0x0($t7)
    lw $a0, 0x34($sp)
    li $t8, 0x78E0
    sw $t8, 0x10($sp)
    sw $t0, 0x14($sp)
    li $a2, 0x1
    jal osPfsReadWriteFile
     move $a3, $zero
    bne $v0, $zero, 5f
     lui $t9, %hi(pak_tries)
    lui $at, %hi(pak_tries)
    addu $at, $at, $s0
    b 6f
     sb $zero, %lo(pak_tries)($at)
5:
    addiu $t9, $t9, %lo(pak_tries)
    addu $v0, $s0, $t9
    lbu $t1, 0x0($v0)
    nop
    addiu $t2, $t1, 0x1
    sb $t2, 0x0($v0)
6:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80001538 PakRepair
# WHAT IT DOES: Has a pad's broken pak repaired and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: pad. Exit: nothing; pak_tries counts up when it failed.
.section .text.PakRepair, "ax", @progbits
.globl PakRepair
PakRepair:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    andi $a3, $a0, 0xFFFF
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0x60
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80001584 PakRepairDo
# WHAT IT DOES: Repairs a pad's pak whose file system cannot be read.
# HOW: Sets it up, whatever that says, and lets the library write a new ID.
# Entry: pad. Exit: nothing; pak_tries counts up when that failed.
.section .text.PakRepairDo, "ax", @progbits
.globl PakRepairDo
PakRepairDo:
    andi $a2, $a0, 0xFFFF
    sll $t6, $a2, 2
    subu $t6, $t6, $a2
    sll $t6, $t6, 2
    addiu $sp, $sp, -0x20
    addu $t6, $t6, $a2
    lui $t7, %hi(controller_paks)
    sw $a0, 0x20($sp)
    addiu $t7, $t7, %lo(controller_paks)
    sll $t6, $t6, 3
    sw $ra, 0x14($sp)
    addu $a1, $t6, $t7
    lui $a0, %hi(controllers_events)
    addiu $a0, $a0, %lo(controllers_events)
    sw $a1, 0x18($sp)
    jal osPfsInitPak
     sh $a2, 0x22($sp)
    lw $a0, 0x18($sp)
    jal osPfsRepairId
     nop
    li $at, 0x4
    beq $v0, $at, 1f
     lui $t9, %hi(pak_tries)
    li $at, 0xA
    bne $v0, $at, 2f
     lw $ra, 0x14($sp)
1:
    lhu $t8, 0x22($sp)
    addiu $t9, $t9, %lo(pak_tries)
    addu $v0, $t8, $t9
    lbu $t0, 0x0($v0)
    nop
    addiu $t1, $t0, 0x1
    sb $t1, 0x0($v0)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80001618 PakListFiles
# WHAT IT DOES: Has the files on the first pad's pak listed and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: nothing. Exit: nothing; pak_notes the files.
.section .text.PakListFiles, "ax", @progbits
.globl PakListFiles
PakListFiles:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    li $a1, 0xA0
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8000165C PakListFilesDo
# WHAT IT DOES: Lists the files on the first pad's pak.
# HOW: Asks for the state of each of the 16 notes.
# Entry: nothing. Exit: nothing; pak_notes.
.section .text.PakListFilesDo, "ax", @progbits
.globl PakListFilesDo
PakListFilesDo:
    addiu $sp, $sp, -0x28
    sw $s2, 0x1C($sp)
    lui $s2, %hi(controller_paks)
    addiu $s2, $s2, %lo(controller_paks)
    sw $ra, 0x24($sp)
    lui $a0, %hi(controllers_events)
    sw $s3, 0x20($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    addiu $a0, $a0, %lo(controllers_events)
    move $a1, $s2
    jal osPfsInitPak
     move $a2, $zero
    lui $s1, %hi(pak_notes)
    addiu $s1, $s1, %lo(pak_notes)
    move $s0, $zero
    li $s3, 0x10
1:
    move $a0, $s2
    move $a1, $s0
    jal osPfsFileState
     move $a2, $s1
    addiu $s0, $s0, 0x1
    bne $s0, $s3, 1b
     addiu $s1, $s1, 0x20
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800016D8 PakEraseFile
# WHAT IT DOES: Has a file on the first pad's pak erased and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: file. Exit: nothing; pak_tries is 0 when it is gone.
.section .text.PakEraseFile, "ax", @progbits
.globl PakEraseFile
PakEraseFile:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    andi $a3, $a0, 0xFFFF
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0xB0
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80001724 PakEraseFileDo
# WHAT IT DOES: Erases a file on the first pad's pak.
# HOW: Takes the codes and names from the list PakListFilesDo made and tries up
#   to three times.
# Entry: file, its place in the list. Exit: nothing; pak_tries is 0 when it
#   is gone, else counts the failed tries.
.section .text.PakEraseFileDo, "ax", @progbits
.globl PakEraseFileDo
PakEraseFileDo:
    addiu $sp, $sp, -0x78
    sw $s7, 0x38($sp)
    sw $s1, 0x20($sp)
    andi $s1, $a0, 0xFFFF
    lui $s7, %hi(controller_paks)
    sw $a0, 0x78($sp)
    addiu $s7, $s7, %lo(controller_paks)
    sw $ra, 0x3C($sp)
    lui $a0, %hi(controllers_events)
    sw $s6, 0x34($sp)
    sw $s5, 0x30($sp)
    sw $s4, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s0, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_events)
    move $a1, $s7
    jal osPfsInitPak
     move $a2, $zero
    lui $t7, %hi(pak_notes)
    addiu $t7, $t7, %lo(pak_notes)
    sll $t6, $s1, 5
    addu $a1, $t6, $t7
    sll $t8, $s1, 5
    addu $a2, $t8, $t7
    lhu $s5, 0x8($a1)
    lw $s6, 0x4($a1)
    move $v1, $a2
    addiu $a0, $sp, 0x58
    addiu $v0, $sp, 0x68
1:
    lbu $t9, 0xE($v1)
    addiu $a0, $a0, 0x1
    sltu $at, $a0, $v0
    addiu $v1, $v1, 0x1
    bne $at, $zero, 1b
     sb $t9, -0x1($a0)
    move $v1, $a2
    addiu $v0, $sp, 0x54
    addiu $a0, $sp, 0x58
2:
    lbu $t0, 0xA($v1)
    addiu $v0, $v0, 0x1
    sltu $at, $v0, $a0
    addiu $v1, $v1, 0x1
    bne $at, $zero, 2b
     sb $t0, -0x1($v0)
    lui $s1, %hi(pak_tries)
    addiu $s1, $s1, %lo(pak_tries)
    move $s0, $zero
    li $s4, 0x3
    addiu $s3, $sp, 0x54
    addiu $s2, $sp, 0x58
3:
    move $a0, $s7
    andi $a1, $s5, 0xFFFF
    move $a2, $s6
    move $a3, $s2
    jal osPfsDeleteFile
     sw $s3, 0x10($sp)
    bne $v0, $zero, 4f
     nop
    b 5f
     sb $zero, 0x0($s1)
4:
    lbu $t1, 0x0($s1)
    addiu $s0, $s0, 0x1
    addiu $t2, $t1, 0x1
    bne $s0, $s4, 3b
     sb $t2, 0x0($s1)
5:
    lw $ra, 0x3C($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    lw $s6, 0x34($sp)
    lw $s7, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 80001858 PakMeasure
# WHAT IT DOES: Has the first pad's pak measured and waits for it.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: nothing. Exit: nothing; pak_free_bytes and pak_free_notes.
.section .text.PakMeasure, "ax", @progbits
.globl PakMeasure
PakMeasure:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    li $a1, 0xC0
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_replies)
    addiu $a0, $a0, %lo(controllers_replies)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8000189C PakMeasureDo
# WHAT IT DOES: Measures the room on the first pad's pak.
# HOW: Free bytes, and the notes it can hold less those in use.
# Entry: nothing. Exit: nothing; pak_free_bytes free bytes, pak_free_notes free notes.
.section .text.PakMeasureDo, "ax", @progbits
.globl PakMeasureDo
PakMeasureDo:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_events)
    lui $a1, %hi(controller_paks)
    addiu $a1, $a1, %lo(controller_paks)
    addiu $a0, $a0, %lo(controllers_events)
    jal osPfsInitPak
     move $a2, $zero
    lui $a0, %hi(controller_paks)
    lui $a1, %hi(pak_free_bytes)
    addiu $a1, $a1, %lo(pak_free_bytes)
    jal osPfsFreeBlocks
     addiu $a0, $a0, %lo(controller_paks)
    lui $a0, %hi(controller_paks)
    addiu $a0, $a0, %lo(controller_paks)
    addiu $a1, $sp, 0x20
    jal osPfsNumFiles
     addiu $a2, $sp, 0x1C
    lw $t6, 0x20($sp)
    lw $t7, 0x1C($sp)
    lw $ra, 0x14($sp)
    lui $at, %hi(pak_free_notes)
    subu $t8, $t6, $t7
    sw $t8, %lo(pak_free_notes)($at)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80001904 SaveValuesLookOver
# WHAT IT DOES: Looks a loaded game over for values the game never writes.
# HOW: Checks the money, the prize records, the best places, the boards, the hidden
#   rider and the open courses, but drops what it finds, so a wrong value there
#   goes unseen. That hides two mistakes: it takes 100 or more coins in a prize
#   record for wrong, though the game counts them to 99999, and a best place of
#   2 or 3, though the game saves both. Only the walk is left in the ROM. Then
#   has the records looked over.
# Entry: pad. Exit: 1 when a record is wrong, else 0.
.section .text.SaveValuesLookOver, "ax", @progbits
.globl SaveValuesLookOver
SaveValuesLookOver:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    lw $t9, 0x18($sp)
    lui $t2, %hi(save_records)
    sll $t1, $t9, 4
    subu $t1, $t1, $t9
    sll $t1, $t1, 3
    addu $t1, $t1, $t9
    sll $t1, $t1, 5
    subu $t1, $t1, $t9
    sll $t1, $t1, 3
    addiu $t2, $t2, %lo(save_records)
    addu $a3, $t1, $t2
    sw $ra, 0x14($sp)
    move $a2, $a3
    move $v1, $a3
    move $a1, $zero
1:
    addiu $a1, $a1, 0x4
    slti $at, $a1, 0x2C
    addiu $a2, $a2, 0x4
    bne $at, $zero, 1b
     addiu $v1, $v1, 0x1
    move $a0, $zero
    move $v1, $a3
    li $a2, 0xC
2:
    addiu $a0, $a0, 0x1
    bne $a0, $a2, 2b
     addiu $v1, $v1, 0x1
    lw $a0, 0x18($sp)
    jal SaveRecordsLookOver
     nop
    lw $ra, 0x14($sp)
    andi $t3, $v0, 0xFFFF
    move $v0, $t3
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80001994 SaveRecordsLookOver
# WHAT IT DOES: Looks the records of a loaded game over.
# HOW: For every place on every course: times below 100 minutes, 60 seconds
#   and 99 hundredths, one of six riders and one of fifteen boards beside each
#   record, counts of at most 60 (30 on the tenth course), points below 10000.
#   Goes on to the end after a wrong one.
# Entry: pad. Exit: 1 when a value is out of its range, else 0.
.section .text.SaveRecordsLookOver, "ax", @progbits
.globl SaveRecordsLookOver
SaveRecordsLookOver:
    sll $t6, $a0, 4
    subu $t6, $t6, $a0
    sll $t6, $t6, 3
    addu $t6, $t6, $a0
    sll $t6, $t6, 5
    subu $t6, $t6, $a0
    lui $t7, %hi(save_records)
    addiu $t7, $t7, %lo(save_records)
    sll $t6, $t6, 3
    addu $t2, $t6, $t7
    addiu $sp, $sp, -0x10
    sw $s0, 0x4($sp)
    move $v1, $zero
    move $t3, $t2
    move $t4, $t2
    move $t5, $t2
    move $a3, $zero
    li $t1, 0xA
    li $t0, 0x24
1:
    sw $zero, 0x8($sp)
    move $v0, $t3
    move $a0, $t4
    move $a1, $zero
    move $a2, $t5
2:
    lb $s0, 0x4E($v0)
    addiu $a1, $a1, 0x2
    bltz $s0, 3f
     slti $at, $s0, 0x64
    bne $at, $zero, 4f
     nop
3:
    li $v1, 0x1
4:
    lb $s0, 0x4F($v0)
    nop
    bltz $s0, 5f
     slti $at, $s0, 0x3C
    bne $at, $zero, 6f
     nop
5:
    li $v1, 0x1
6:
    lh $s0, 0x50($v0)
    nop
    bltz $s0, 7f
     slti $at, $s0, 0x6301
    bne $at, $zero, 8f
     nop
7:
    li $v1, 0x1
8:
    lbu $s0, 0x77FB($a0)
    nop
    andi $t8, $s0, 0x7
    slti $at, $t8, 0x6
    bne $at, $zero, 9f
     sra $t9, $s0, 3
    li $v1, 0x1
9:
    andi $t6, $t9, 0xF
    slti $at, $t6, 0xF
    bne $at, $zero, 10f
     nop
    li $v1, 0x1
10:
    lb $s0, 0x156($v0)
    nop
    bltz $s0, 11f
     slti $at, $s0, 0x64
    bne $at, $zero, 12f
     nop
11:
    li $v1, 0x1
12:
    lb $s0, 0x157($v0)
    nop
    bltz $s0, 13f
     slti $at, $s0, 0x3C
    bne $at, $zero, 14f
     nop
13:
    li $v1, 0x1
14:
    lh $s0, 0x158($v0)
    addiu $v0, $v0, 0x4
    bltz $s0, 15f
     slti $at, $s0, 0x6301
    bne $at, $zero, 16f
     nop
15:
    li $v1, 0x1
16:
    lbu $s0, 0x78A0($a0)
    nop
    andi $t7, $s0, 0x7
    slti $at, $t7, 0x6
    bne $at, $zero, 17f
     sra $t8, $s0, 3
    li $v1, 0x1
17:
    andi $t9, $t8, 0xF
    slti $at, $t9, 0xF
    bne $at, $zero, 18f
     nop
    li $v1, 0x1
18:
    bne $a3, $t0, 19f
     nop
    lbu $t6, 0x7832($a0)
    nop
    slti $at, $t6, 0x1F
    bne $at, $zero, 20f
     nop
    b 20f
     li $v1, 0x1
19:
    lbu $t7, 0x7832($a0)
    nop
    slti $at, $t7, 0x3D
    bne $at, $zero, 20f
     nop
    li $v1, 0x1
20:
    lbu $s0, 0x7869($a0)
    nop
    andi $t8, $s0, 0x7
    slti $at, $t8, 0x6
    bne $at, $zero, 21f
     sra $t9, $s0, 3
    li $v1, 0x1
21:
    andi $t6, $t9, 0xF
    slti $at, $t6, 0xF
    bne $at, $zero, 22f
     nop
    li $v1, 0x1
22:
    lhu $t7, 0x7756($a2)
    addiu $a2, $a2, 0x2
    slti $at, $t7, 0x2710
    bne $at, $zero, 23f
     nop
    li $v1, 0x1
23:
    lbu $s0, 0x77C4($a0)
    nop
    andi $t8, $s0, 0x7
    slti $at, $t8, 0x6
    bne $at, $zero, 24f
     sra $t9, $s0, 3
    li $v1, 0x1
24:
    andi $t6, $t9, 0xF
    slti $at, $t6, 0xF
    bne $at, $zero, 25f
     nop
    li $v1, 0x1
25:
    bne $a1, $t1, 2b
     addiu $a0, $a0, 0x1
    lb $v0, 0x12A($t2)
    addiu $t3, $t3, 0x14
    bltz $v0, 26f
     addiu $t4, $t4, 0x5
    slti $at, $v0, 0x64
    bne $at, $zero, 27f
     nop
26:
    li $v1, 0x1
27:
    lb $v0, 0x12B($t2)
    addiu $t5, $t5, 0xA
    bltz $v0, 28f
     addiu $a3, $a3, 0x4
    slti $at, $v0, 0x3C
    bne $at, $zero, 29f
     nop
28:
    li $v1, 0x1
29:
    lh $v0, 0x12C($t2)
    nop
    bltz $v0, 30f
     slti $at, $v0, 0x6301
    bne $at, $zero, 31f
     li $at, 0x2C
30:
    li $v1, 0x1
    li $at, 0x2C
31:
    bne $a3, $at, 1b
     addiu $t2, $t2, 0x4
    lw $s0, 0x4($sp)
    addiu $sp, $sp, 0x10
    jr $ra
     move $v0, $v1
