# The saved games in the cartridge's EEPROM. Each job comes in three: a call
# that posts the command, one that takes the answer, and the work itself, done
# by the controllers' thread.

.set noreorder
.set noat
.set nomacro

# @routine 8003B0E8 EepromLookAsk
# WHAT IT DOES: Has the EEPROM looked for.
# HOW: Posts the command; EepromLookAnswer gives the answer.
# Entry: nothing. Exit: nothing.
.section .text.EepromLookAsk, "ax", @progbits
.globl EepromLookAsk
EepromLookAsk:
    lui $a1, %hi(pads_next_command)
    lh $a1, %lo(pads_next_command)($a1)
    addiu $sp, $sp, -0x18
    li $v0, 0x1
    lui $at, %hi(pads_command_running)
    sb $v0, %lo(pads_command_running)($at)
    li $v0, 0xD0
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    li $a2, 0x1
    sw $ra, 0x10($sp)
    sll $a1, $a1, 3
    lui $at, %hi(pads_command_list)
    addu $at, $at, $a1
    sh $v0, %lo(pads_command_list)($at)
    lui $v0, %hi(pads_command_list)
    addiu $v0, $v0, %lo(pads_command_list)
    jal osSendMesg
     addu $a1, $a1, $v0
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B170 EepromLookAnswer
# WHAT IT DOES: Says whether an EEPROM was found.
# HOW: Takes the answer if it has come.
# Entry: nothing. Exit: -1 while there is no answer, 0 for none, else its kind.
.section .text.EepromLookAnswer, "ax", @progbits
.globl EepromLookAnswer
EepromLookAnswer:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $s0, -0x1
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addiu $a1, $sp, 0x10
    addu $a2, $zero, $zero
    sw $ra, 0x1C($sp)
    jal osRecvMesg
     sw $zero, 0x10($sp)
    bne $v0, $zero, 1f
     addu $v0, $s0, $zero
    lw $s0, 0x10($sp)
    lui $at, %hi(pads_command_running)
    sb $zero, %lo(pads_command_running)($at)
    addu $v0, $s0, $zero
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003B1C0 EepromLook
# WHAT IT DOES: Looks for the EEPROM.
# HOW: Posts what the library says.
# Entry: nothing. Exit: nothing.
.section .text.EepromLook, "ax", @progbits
.globl EepromLook
EepromLook:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(pads_port_events)
    jal osEepromProbe
     addiu $a0, $a0, %lo(pads_port_events)
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B1F4 EepromReadAsk
# WHAT IT DOES: Has a saved game read.
# HOW: Posts the command; EepromReadAnswer gives the answer.
# Entry: its slot, where it goes. Exit: nothing.
.section .text.EepromReadAsk, "ax", @progbits
.globl EepromReadAsk
EepromReadAsk:
    addiu $sp, $sp, -0x18
    lui $v1, %hi(pads_next_command)
    lh $v1, %lo(pads_next_command)($v1)
    li $v0, 0x1
    andi $a0, $a0, 0xFF
    addiu $a0, $a0, 0xE0
    li $a2, 0x1
    sw $ra, 0x10($sp)
    lui $at, %hi(pads_command_running)
    sb $v0, %lo(pads_command_running)($at)
    sll $v1, $v1, 3
    lui $at, %hi(pads_command_list+0x4)
    addu $at, $at, $v1
    sw $a1, %lo(pads_command_list+0x4)($at)
    lui $a1, %hi(pads_command_list)
    addiu $a1, $a1, %lo(pads_command_list)
    lui $at, %hi(pads_command_list)
    addu $at, $at, $v1
    sh $a0, %lo(pads_command_list)($at)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    jal osSendMesg
     addu $a1, $v1, $a1
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B28C EepromReadAnswer
# WHAT IT DOES: Says how the reading went.
# HOW: Takes the answer if it has come.
# Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else the library's error.
.section .text.EepromReadAnswer, "ax", @progbits
.globl EepromReadAnswer
EepromReadAnswer:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $s0, -0x1
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addiu $a1, $sp, 0x10
    addu $a2, $zero, $zero
    sw $ra, 0x1C($sp)
    jal osRecvMesg
     sw $zero, 0x10($sp)
    bne $v0, $zero, 1f
     addu $v0, $s0, $zero
    lw $s0, 0x10($sp)
    lui $at, %hi(pads_command_running)
    sb $zero, %lo(pads_command_running)($at)
    addu $v0, $s0, $zero
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003B2DC EepromRead
# WHAT IT DOES: Reads a saved game.
# HOW: The games lie 16 blocks apart. Posts what the library says.
# Entry: its slot, where it goes. Exit: nothing.
.section .text.EepromRead, "ax", @progbits
.globl EepromRead
EepromRead:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a2, $a1, $zero
    andi $a1, $a0, 0xFF
    sll $a1, $a1, 4
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    andi $a1, $a1, 0xF0
    jal osEepromLongRead
     li $a3, 0x58
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B324 EepromSaveAsk
# WHAT IT DOES: Has the game being played saved.
# HOW: Posts the command; EepromSaveAnswer gives the answer.
# Entry: the slot. Exit: nothing.
.section .text.EepromSaveAsk, "ax", @progbits
.globl EepromSaveAsk
EepromSaveAsk:
    addiu $sp, $sp, -0x18
    lui $a1, %hi(pads_next_command)
    lh $a1, %lo(pads_next_command)($a1)
    li $v0, 0x1
    andi $a0, $a0, 0xFF
    addiu $a0, $a0, 0xF0
    lui $at, %hi(pads_command_running)
    sb $v0, %lo(pads_command_running)($at)
    lui $v0, %hi(pads_command_list)
    addiu $v0, $v0, %lo(pads_command_list)
    li $a2, 0x1
    sw $ra, 0x10($sp)
    sll $a1, $a1, 3
    lui $at, %hi(pads_command_list)
    addu $at, $at, $a1
    sh $a0, %lo(pads_command_list)($at)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    jal osSendMesg
     addu $a1, $a1, $v0
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B3B0 EepromSaveAnswer
# WHAT IT DOES: Says how the saving went.
# HOW: Takes the answer if it has come.
# Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else the library's error.
.section .text.EepromSaveAnswer, "ax", @progbits
.globl EepromSaveAnswer
EepromSaveAnswer:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $s0, -0x1
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addiu $a1, $sp, 0x10
    addu $a2, $zero, $zero
    sw $ra, 0x1C($sp)
    jal osRecvMesg
     sw $zero, 0x10($sp)
    bne $v0, $zero, 1f
     addu $v0, $s0, $zero
    lw $s0, 0x10($sp)
    lui $at, %hi(pads_command_running)
    sb $zero, %lo(pads_command_running)($at)
    addu $v0, $s0, $zero
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003B400 EepromSave
# WHAT IT DOES: Saves the game being played.
# HOW: Adds its bytes up with the sum at 0, puts the sum in and writes it. Posts what the library says.
# Entry: the slot. Exit: nothing.
.section .text.EepromSave, "ax", @progbits
.globl EepromSave
EepromSave:
    addiu $sp, $sp, -0x18
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $a3, 0x58
    addu $t0, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x10($sp)
    sw $zero, 0x8($v1)
1:
    lbu $v0, 0x0($v1)
    addiu $a2, $a2, 0x1
    addu $t0, $t0, $v0
    slt $v0, $a2, $a3
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x1
    andi $a1, $a0, 0xFF
    sll $a1, $a1, 4
    lui $a2, %hi(saved_game)
    lw $a2, %lo(saved_game)($a2)
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    andi $a1, $a1, 0xF0
    jal osEepromLongWrite
     sw $t0, 0x8($a2)
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B47C EepromWriteAllAsk
# WHAT IT DOES: Has the whole EEPROM written.
# HOW: Posts the command; EepromWriteAllAnswer gives the answer.
# Entry: what to write. Exit: nothing.
.section .text.EepromWriteAllAsk, "ax", @progbits
.globl EepromWriteAllAsk
EepromWriteAllAsk:
    lui $a1, %hi(pads_next_command)
    lh $a1, %lo(pads_next_command)($a1)
    addiu $sp, $sp, -0x18
    li $v0, 0x1
    lui $at, %hi(pads_command_running)
    sb $v0, %lo(pads_command_running)($at)
    li $v0, 0x140
    li $a2, 0x1
    sw $ra, 0x10($sp)
    sll $a1, $a1, 3
    lui $at, %hi(pads_command_list)
    addu $at, $at, $a1
    sh $v0, %lo(pads_command_list)($at)
    lui $v0, %hi(pads_command_list)
    addiu $v0, $v0, %lo(pads_command_list)
    lui $at, %hi(pads_command_list+0x4)
    addu $at, $at, $a1
    sw $a0, %lo(pads_command_list+0x4)($at)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    jal osSendMesg
     addu $a1, $a1, $v0
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bne $v0, $zero, 1f
     nop
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B510 EepromWriteAllAnswer
# WHAT IT DOES: Says how writing the whole EEPROM went.
# HOW: Takes the answer if it has come.
# Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else the library's error.
.section .text.EepromWriteAllAnswer, "ax", @progbits
.globl EepromWriteAllAnswer
EepromWriteAllAnswer:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $s0, -0x1
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addiu $a1, $sp, 0x10
    addu $a2, $zero, $zero
    sw $ra, 0x1C($sp)
    jal osRecvMesg
     sw $zero, 0x10($sp)
    bne $v0, $zero, 1f
     addu $v0, $s0, $zero
    lw $s0, 0x10($sp)
    lui $at, %hi(pads_command_running)
    sb $zero, %lo(pads_command_running)($at)
    addu $v0, $s0, $zero
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003B560 EepromWriteAll
# WHAT IT DOES: Writes the whole EEPROM.
# HOW: Posts what the library says.
# Entry: what to write. Exit: nothing.
.section .text.EepromWriteAll, "ax", @progbits
.globl EepromWriteAll
EepromWriteAll:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a2, $a0, $zero
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    addu $a1, $zero, $zero
    jal osEepromLongWrite
     li $a3, 0x200
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    addu $a1, $v0, $zero
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
