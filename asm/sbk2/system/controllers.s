# The controllers' own thread: it alone talks to the controller port, for the
# sticks, the Rumble Pak, the Controller Pak and the cartridge's EEPROM. The
# rest of the game posts it commands.

.set noreorder
.set noat
.set nomacro

# @routine 800395F0 PadsInit
# WHAT IT DOES: Sets the controllers up and starts their thread.
# HOW: Makes the queues and looks which ports hold a controller, up to four times until that works.
#      Then marks the ports up to the first empty one, clears the readings and starts the thread. If
#      it never works there is no thread.
# Entry: nothing. Exit: nothing.
.section .text.PadsInit, "ax", @progbits
.globl PadsInit
PadsInit:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    lui $s0, %hi(pads_port_events)
    addiu $s0, $s0, %lo(pads_port_events)
    addu $a0, $s0, $zero
    lui $a1, %hi(pads_port_buffer)
    addiu $a1, $a1, %lo(pads_port_buffer)
    li $a2, 0x1
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal osCreateMesgQueue
     sw $s1, 0x1C($sp)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    lui $a1, %hi(pads_commands_buffer)
    addiu $a1, $a1, %lo(pads_commands_buffer)
    jal osCreateMesgQueue
     li $a2, 0xC
    lui $a0, %hi(pads_read_done)
    addiu $a0, $a0, %lo(pads_read_done)
    lui $a1, %hi(pads_read_done_buffer)
    addiu $a1, $a1, %lo(pads_read_done_buffer)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(pads_save_answers)
    addiu $a0, $a0, %lo(pads_save_answers)
    lui $a1, %hi(pads_save_answers_buffer)
    addiu $a1, $a1, %lo(pads_save_answers_buffer)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(rumble_answers)
    addiu $a0, $a0, %lo(rumble_answers)
    lui $a1, %hi(rumble_answers_buffer)
    addiu $a1, $a1, %lo(rumble_answers_buffer)
    jal osCreateMesgQueue
     li $a2, 0x1
    li $a0, 0x5
    addu $a1, $s0, $zero
    jal osSetEventMesg
     li $a2, 0x1
    addu $s0, $zero, $zero
    li $s1, 0x1
    lui $s2, %hi(pads_thread)
    addiu $s2, $s2, %lo(pads_thread)
1:
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    lui $a1, %hi(pads_connected)
    addiu $a1, $a1, %lo(pads_connected)
    lui $a2, %hi(pads_status)
    jal osContInit
     addiu $a2, $a2, %lo(pads_status)
    lui $at, %hi(pads_present)
    sb $zero, %lo(pads_present)($at)
    bne $v0, $zero, 5f
     addiu $s0, $s0, 0x1
    addu $s0, $zero, $zero
    lui $a0, %hi(pads_connected)
    lbu $a0, %lo(pads_connected)($a0)
    srav $v0, $a0, $s0
2:
    andi $v0, $v0, 0x1
    beql $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $v0, %hi(pads_present)
    lbu $v0, %lo(pads_present)($v0)
    sllv $v1, $s1, $s0
    addiu $s0, $s0, 0x1
    or $v0, $v0, $v1
    lui $at, %hi(pads_present)
    sb $v0, %lo(pads_present)($at)
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     srav $v0, $a0, $s0
    addu $s0, $zero, $zero
3:
    addu $v1, $zero, $zero
4:
    lui $at, %hi(pads_raw)
    addu $at, $at, $v1
    sh $zero, %lo(pads_raw)($at)
    lui $at, %hi(pads_raw+0x2)
    addu $at, $at, $v1
    sb $zero, %lo(pads_raw+0x2)($at)
    lui $at, %hi(pads_raw+0x3)
    addu $at, $at, $v1
    sb $zero, %lo(pads_raw+0x3)($at)
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addiu $v1, $v1, 0x6
    lui $at, %hi(pads_reading)
    jal RumbleClear
     sb $zero, %lo(pads_reading)($at)
    addu $a0, $s2, $zero
    li $a1, 0x6
    lui $a2, %hi(PadsThread)
    addiu $a2, $a2, %lo(PadsThread)
    lui $v0, %hi(pads_commands)
    addiu $v0, $v0, %lo(pads_commands)
    sw $v0, 0x10($sp)
    li $v0, 0x3
    addu $a3, $zero, $zero
    lui $at, %hi(reset_seen)
    sb $s1, %lo(reset_seen)($at)
    jal osCreateThread
     sw $v0, 0x14($sp)
    jal osStartThread
     addu $a0, $s2, $zero
    j 6f
     nop
5:
    slti $v0, $s0, 0x4
    lui $at, %hi(pads_reading)
    sb $zero, %lo(pads_reading)($at)
    lui $at, %hi(reset_seen)
    bne $v0, $zero, 1b
     sb $s1, %lo(reset_seen)($at)
6:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800397CC PadsThread
# WHAT IT DOES: The controllers' thread: waits for a command and does it.
# HOW: The command's low bits are the pad, or the slot of the EEPROM; the rest say what. A reading is
#      answered on a queue of its own, as is the look for a Rumble Pak. A Rumble Pak that failed is set
#      up again instead of being switched.
# Entry: arg, unused. Exit: never.
.section .text.PadsThread, "ax", @progbits
.globl PadsThread
PadsThread:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    lui $s1, %hi(rumble_paks)
    addiu $s1, $s1, %lo(rumble_paks)
    sw $ra, 0x20($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x10($sp)
1:
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $a0, 0x10($sp)
    lhu $a3, 0x0($a0)
    li $v0, 0x80
    andi $v1, $a3, 0x1F0
    beq $v1, $v0, 17f
     slti $v0, $v1, 0x81
    beq $v0, $zero, 5f
     li $v0, 0x40
    beq $v1, $v0, 12f
     slti $v0, $v1, 0x41
    beq $v0, $zero, 3f
     li $v0, 0x20
    beq $v1, $v0, 10f
     slti $v0, $v1, 0x21
    beq $v0, $zero, 2f
     li $v0, 0x10
    beq $v1, $v0, 9f
     nop
    j 1b
     nop
2:
    li $v0, 0x30
    beq $v1, $v0, 11f
     nop
    j 1b
     nop
3:
    li $v0, 0x60
    beq $v1, $v0, 14f
     slti $v0, $v1, 0x61
    beq $v0, $zero, 4f
     li $v0, 0x50
    beq $v1, $v0, 13f
     nop
    j 1b
     nop
4:
    li $v0, 0x70
    beq $v1, $v0, 16f
     nop
    j 1b
     nop
5:
    li $v0, 0xC0
    beq $v1, $v0, 15f
     slti $v0, $v1, 0xC1
    beq $v0, $zero, 7f
     li $v0, 0xA0
    beq $v1, $v0, 19f
     slti $v0, $v1, 0xA1
    beq $v0, $zero, 6f
     li $v0, 0x90
    beq $v1, $v0, 18f
     nop
    j 1b
     nop
6:
    li $v0, 0xB0
    beq $v1, $v0, 20f
     andi $a2, $a3, 0x3
    j 1b
     nop
7:
    li $v0, 0xE0
    beq $v1, $v0, 25f
     slti $v0, $v1, 0xE1
    beq $v0, $zero, 8f
     li $v0, 0xD0
    beq $v1, $v0, 24f
     nop
    j 1b
     nop
8:
    li $v0, 0xF0
    beq $v1, $v0, 26f
     li $v0, 0x140
    beq $v1, $v0, 27f
     nop
    j 1b
     nop
9:
    lui $s0, %hi(pads_port_events)
    addiu $s0, $s0, %lo(pads_port_events)
    jal osContStartReadData
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x14
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, %hi(pads_raw)
    jal osContGetReadData
     addiu $a0, $a0, %lo(pads_raw)
    lui $a0, %hi(pads_read_done)
    addiu $a0, $a0, %lo(pads_read_done)
    li $a1, 0x1
    jal osSendMesg
     addu $a2, $zero, $zero
    j 1b
     nop
10:
    jal PakSetup
     andi $a0, $a3, 0x3
    j 1b
     nop
11:
    lw $a1, 0x4($a0)
    jal PakLoad
     andi $a0, $a3, 0x3
    j 1b
     nop
12:
    lw $a1, 0x4($a0)
    jal PakSave
     andi $a0, $a3, 0x3
    j 1b
     nop
13:
    lw $a1, 0x4($a0)
    jal PakList
     andi $a0, $a3, 0x3
    j 1b
     nop
14:
    lhu $a1, 0x2($a0)
    lw $a2, 0x4($a0)
    jal PakEraseListed
     andi $a0, $a3, 0x3
    j 1b
     nop
15:
    lw $a1, 0x4($a0)
    jal PakErase
     andi $a0, $a3, 0x3
    j 1b
     nop
16:
    jal PakMeasure
     andi $a0, $a3, 0x3
    j 1b
     nop
17:
    lw $s0, 0x4($a0)
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    andi $a2, $a3, 0x3
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    sll $a1, $a1, 2
    addu $a1, $a1, $a2
    sll $a1, $a1, 3
    jal osMotorInit
     addu $a1, $a1, $s1
    lw $a0, 0x10($sp)
    lhu $v1, 0x0($a0)
    andi $v1, $v1, 0x3
    sll $v1, $v1, 2
    addu $v1, $v1, $s0
    sw $v0, 0x8($v1)
    lhu $v0, 0x0($a0)
    andi $v0, $v0, 0x3
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $a1, 0x8($v0)
    lui $a0, %hi(rumble_answers)
    addiu $a0, $a0, %lo(rumble_answers)
    jal osSendMesg
     addu $a2, $zero, $zero
    j 1b
     nop
18:
    lw $s0, 0x4($a0)
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
    j 22f
     andi $a2, $a3, 0x3
19:
    lw $s0, 0x4($a0)
    andi $a2, $a3, 0x3
    sll $v0, $a2, 2
    addu $v0, $v0, $s0
    lw $v0, 0x8($v0)
    bne $v0, $zero, 21f
     sll $a0, $a2, 1
    addu $a0, $a0, $a2
    sll $a0, $a0, 2
    addu $a0, $a0, $a2
    sll $a0, $a0, 3
    addu $a0, $a0, $s1
    jal __osMotorAccess
     li $a1, 0x1
    j 23f
     nop
20:
    lw $s0, 0x4($a0)
    sll $v0, $a2, 2
    addu $v0, $v0, $s0
    lw $v0, 0x8($v0)
    bne $v0, $zero, 21f
     sll $a0, $a2, 1
    addu $a0, $a0, $a2
    sll $a0, $a0, 2
    addu $a0, $a0, $a2
    sll $a0, $a0, 3
    addu $a0, $a0, $s1
    jal __osMotorAccess
     addu $a1, $zero, $zero
    j 23f
     nop
21:
    lui $a0, %hi(pads_port_events)
    addiu $a0, $a0, %lo(pads_port_events)
22:
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    sll $a1, $a1, 2
    addu $a1, $a1, $a2
    sll $a1, $a1, 3
    jal osMotorInit
     addu $a1, $a1, $s1
23:
    lw $v1, 0x10($sp)
    lhu $v1, 0x0($v1)
    andi $v1, $v1, 0x3
    sll $v1, $v1, 2
    addu $v1, $v1, $s0
    j 1b
     sw $v0, 0x8($v1)
24:
    jal EepromLook
     nop
    j 1b
     nop
25:
    lw $a1, 0x4($a0)
    jal EepromRead
     andi $a0, $a3, 0x3
    j 1b
     nop
26:
    jal EepromSave
     andi $a0, $a3, 0x3
    j 1b
     nop
27:
    jal EepromWriteAll
     lw $a0, 0x4($a0)
    j 1b
     nop
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80039B88 PadsAskRead
# WHAT IT DOES: Asks for a reading of the controllers.
# HOW: Only when there is one, no reading is on its way and no pak is being worked on.
# Entry: nothing. Exit: nothing.
.section .text.PadsAskRead, "ax", @progbits
.globl PadsAskRead
PadsAskRead:
    lui $v0, %hi(pads_command_running)
    lbu $v0, %lo(pads_command_running)($v0)
    addiu $sp, $sp, -0x18
    bne $v0, $zero, 2f
     sw $ra, 0x10($sp)
    lui $v0, %hi(pads_reading)
    lbu $v0, %lo(pads_reading)($v0)
    bne $v0, $zero, 2f
     nop
    lui $v0, %hi(pads_connected)
    lbu $v0, %lo(pads_connected)($v0)
    beq $v0, $zero, 2f
     li $v0, 0x10
    lui $a1, %hi(pads_next_command)
    lh $a1, %lo(pads_next_command)($a1)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    li $a2, 0x1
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
     li $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
1:
    lui $at, %hi(pads_reading)
    sb $v0, %lo(pads_reading)($at)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80039C34 PadsTakeRead
# WHAT IT DOES: Takes over a finished reading of the controllers and works out what was pressed.
# HOW: A stick's way is cut to a dead middle and 31 steps each side. Pushed far enough it also counts
#      as one of four buttons, which it stays until it is nearly back. A button held gives itself again
#      after five frames and then every second one. When no reading came the buttons held stay held.
# Entry: nothing. Exit: nothing.
.section .text.PadsTakeRead, "ax", @progbits
.globl PadsTakeRead
PadsTakeRead:
    addiu $sp, $sp, -0x30
    lui $a0, %hi(pads_read_done)
    addiu $a0, $a0, %lo(pads_read_done)
    addiu $a1, $sp, 0x10
    addu $a2, $zero, $zero
    sw $ra, 0x28($sp)
    jal osRecvMesg
     sw $zero, 0x10($sp)
    bne $v0, $zero, 33f
     addu $t0, $zero, $zero
    lui $t2, 0x94F                       # 0x094F2095
    ori $t2, $t2, 0x2095
    lui $t3, %hi(pads_held_before)
    addiu $t3, $t3, %lo(pads_held_before)
    lui $t1, %hi(pads_held)
    addiu $t1, $t1, %lo(pads_held)
    lui $t8, 0x4                         # 0x00040000
    lui $t7, 0x8                         # 0x00080000
    lui $t6, 0x2                         # 0x00020000
    lui $t5, 0x1                         # 0x00010000
    lui $t4, %hi(pads_repeated)
    addiu $t4, $t4, %lo(pads_repeated)
1:
    lui $v0, %hi(pads_connected)
    lbu $v0, %lo(pads_connected)($v0)
    andi $v1, $t0, 0xFFFF
    srav $v0, $v0, $v1
    andi $v0, $v0, 0x1
    beq $v0, $zero, 31f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v1, $v0, 1
    lui $v0, %hi(pads_raw+0x4)
    addu $v0, $v0, $v1
    lbu $v0, %lo(pads_raw+0x4)($v0)
    bnel $v0, $zero, 32f
     addiu $t0, $t0, 0x1
    lui $v0, %hi(pads_raw+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(pads_raw+0x2)($v0)
    sll $v0, $v0, 24
    sra $a0, $v0, 24
    sra $v0, $v0, 24
    blez $v0, 5f
     slti $v0, $v0, 0x8
    beq $v0, $zero, 2f
     addiu $v0, $a0, -0x7
    j 4f
     addu $a0, $zero, $zero
2:
    addu $a0, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x38
    beql $v0, $zero, 3f
     li $a0, 0x37
3:
    sll $v1, $a0, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 1
    mult $v0, $t2
    sra $v0, $v0, 31
    mfhi $t9
    sra $v1, $t9, 1
    subu $v1, $v1, $v0
    addiu $a0, $v1, 0x1
4:
    andi $v0, $t0, 0xFFFF
    lui $at, %hi(pads_stick_x)
    addu $at, $at, $v0
    sb $a0, %lo(pads_stick_x)($at)
    j 8f
     sll $v1, $v0, 1
5:
    subu $v1, $zero, $a0
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x8
    bne $v0, $zero, 7f
     addu $a0, $zero, $zero
    addiu $v0, $v1, -0x7
    addu $a0, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x38
    beql $v0, $zero, 6f
     li $a0, 0x37
6:
    sll $v1, $a0, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 1
    mult $v0, $t2
    sra $v0, $v0, 31
    mfhi $t9
    sra $v1, $t9, 1
    subu $v1, $v1, $v0
    addiu $a0, $v1, 0x1
7:
    andi $v1, $t0, 0xFFFF
    subu $v0, $zero, $a0
    lui $at, %hi(pads_stick_x)
    addu $at, $at, $v1
    sb $v0, %lo(pads_stick_x)($at)
    andi $v0, $t0, 0xFFFF
    sll $v1, $v0, 1
8:
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    lui $v0, %hi(pads_raw+0x3)
    addu $v0, $v0, $v1
    lbu $v0, %lo(pads_raw+0x3)($v0)
    sll $v0, $v0, 24
    sra $a0, $v0, 24
    sra $v0, $v0, 24
    blez $v0, 12f
     slti $v0, $v0, 0x8
    beq $v0, $zero, 9f
     addiu $v0, $a0, -0x7
    j 11f
     addu $a0, $zero, $zero
9:
    addu $a0, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x38
    beql $v0, $zero, 10f
     li $a0, 0x37
10:
    sll $v1, $a0, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 1
    mult $v0, $t2
    sra $v0, $v0, 31
    mfhi $t9
    sra $v1, $t9, 1
    subu $v1, $v1, $v0
    addiu $a0, $v1, 0x1
11:
    andi $v0, $t0, 0xFFFF
    lui $at, %hi(pads_stick_y)
    addu $at, $at, $v0
    sb $a0, %lo(pads_stick_y)($at)
    j 15f
     andi $a0, $t0, 0xFFFF
12:
    subu $v1, $zero, $a0
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x8
    bne $v0, $zero, 14f
     addu $a0, $zero, $zero
    addiu $v0, $v1, -0x7
    addu $a0, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x38
    beql $v0, $zero, 13f
     li $a0, 0x37
13:
    sll $v1, $a0, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 1
    mult $v0, $t2
    sra $v0, $v0, 31
    mfhi $t9
    sra $v1, $t9, 1
    subu $v1, $v1, $v0
    addiu $a0, $v1, 0x1
14:
    andi $v1, $t0, 0xFFFF
    subu $v0, $zero, $a0
    lui $at, %hi(pads_stick_y)
    addu $at, $at, $v1
    sb $v0, %lo(pads_stick_y)($at)
    andi $a0, $t0, 0xFFFF
15:
    sll $v1, $a0, 2
    addu $a2, $v1, $t1
    lw $v0, 0x0($a2)
    addu $v1, $v1, $t3
    sw $v0, 0x0($v1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    sw $zero, 0x0($a2)
    lui $a1, %hi(pads_raw)
    addu $a1, $a1, $v0
    lhu $a1, %lo(pads_raw)($a1)
    sw $a1, 0x0($a2)
    lw $v0, 0x0($v1)
    and $v0, $v0, $t8
    beq $v0, $zero, 16f
     nop
    lui $v0, %hi(pads_stick_x)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_x)($v0)
    j 17f
     slti $v0, $v0, 0xB
16:
    lui $v0, %hi(pads_stick_x)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_x)($v0)
    slti $v0, $v0, 0x15
17:
    bne $v0, $zero, 18f
     andi $a0, $t0, 0xFFFF
    or $v0, $a1, $t8
    sw $v0, 0x0($a2)
18:
    sll $v1, $a0, 2
    addu $v0, $v1, $t3
    lw $v0, 0x0($v0)
    and $v0, $v0, $t7
    beq $v0, $zero, 19f
     nop
    lui $v0, %hi(pads_stick_x)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_x)($v0)
    j 20f
     slti $v0, $v0, -0xA
19:
    lui $v0, %hi(pads_stick_x)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_x)($v0)
    slti $v0, $v0, -0x14
20:
    beq $v0, $zero, 21f
     addu $v1, $v1, $t1
    lw $v0, 0x0($v1)
    or $v0, $v0, $t7
    sw $v0, 0x0($v1)
21:
    andi $a0, $t0, 0xFFFF
    sll $v1, $a0, 2
    addu $v0, $v1, $t3
    lw $v0, 0x0($v0)
    and $v0, $v0, $t6
    beq $v0, $zero, 22f
     nop
    lui $v0, %hi(pads_stick_y)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_y)($v0)
    j 23f
     slti $v0, $v0, -0xA
22:
    lui $v0, %hi(pads_stick_y)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_y)($v0)
    slti $v0, $v0, -0x14
23:
    beq $v0, $zero, 24f
     addu $v1, $v1, $t1
    lw $v0, 0x0($v1)
    or $v0, $v0, $t6
    sw $v0, 0x0($v1)
24:
    andi $a0, $t0, 0xFFFF
    sll $v1, $a0, 2
    addu $v0, $v1, $t3
    lw $v0, 0x0($v0)
    and $v0, $v0, $t5
    beq $v0, $zero, 25f
     nop
    lui $v0, %hi(pads_stick_y)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_y)($v0)
    j 26f
     slti $v0, $v0, 0xB
25:
    lui $v0, %hi(pads_stick_y)
    addu $v0, $v0, $a0
    lb $v0, %lo(pads_stick_y)($v0)
    slti $v0, $v0, 0x15
26:
    bne $v0, $zero, 27f
     andi $a1, $t0, 0xFFFF
    addu $v1, $v1, $t1
    lw $v0, 0x0($v1)
    or $v0, $v0, $t5
    sw $v0, 0x0($v1)
27:
    lui $a0, %hi(pads_pressed)
    addiu $a0, $a0, %lo(pads_pressed)
    sll $a2, $a1, 2
    addu $a3, $a2, $t1
    addu $v0, $a2, $t3
    lw $v0, 0x0($v0)
    lw $v1, 0x0($a3)
    addu $a0, $a2, $a0
    nor $v0, $zero, $v0
    and $v1, $v1, $v0
    sw $v1, 0x0($a0)
    lw $v0, 0x0($a3)
    bne $v0, $zero, 28f
     addu $v0, $a2, $t4
    lui $at, %hi(pads_hold_time)
    addu $at, $at, $a1
    sb $zero, %lo(pads_hold_time)($at)
    j 30f
     lw $v1, 0x0($a3)
28:
    lui $v1, %hi(pads_hold_time)
    addu $v1, $v1, $a1
    lbu $v1, %lo(pads_hold_time)($v1)
    sltiu $v0, $v1, 0x5
    bne $v0, $zero, 29f
     addiu $v0, $v1, 0x1
    li $v0, 0x3
    lui $at, %hi(pads_hold_time)
    addu $at, $at, $a1
    sb $v0, %lo(pads_hold_time)($at)
    lw $v1, 0x0($a3)
    j 30f
     addu $v0, $a2, $t4
29:
    lui $at, %hi(pads_hold_time)
    addu $at, $at, $a1
    sb $v0, %lo(pads_hold_time)($at)
    lw $v1, 0x0($a0)
    addu $v0, $a2, $t4
30:
    sw $v1, 0x0($v0)
31:
    addiu $t0, $t0, 0x1
32:
    andi $v0, $t0, 0xFFFF
    sltiu $v0, $v0, 0x4
    bne $v0, $zero, 1b
     nop
    lui $at, %hi(pads_reading)
    j 38f
     sb $zero, %lo(pads_reading)($at)
33:
    lui $t5, %hi(pads_held_before)
    addiu $t5, $t5, %lo(pads_held_before)
    lui $t4, %hi(pads_held)
    addiu $t4, $t4, %lo(pads_held)
    lui $t3, %hi(pads_pressed)
    addiu $t3, $t3, %lo(pads_pressed)
    lui $t1, %hi(pads_repeated)
    addiu $t1, $t1, %lo(pads_repeated)
    li $t2, 0x3
    andi $a1, $t0, 0xFFFF
34:
    sll $a2, $a1, 2
    addu $a0, $a2, $t4
    lw $v1, 0x0($a0)
    addu $v0, $a2, $t5
    sw $v1, 0x0($v0)
    lw $v0, 0x0($a0)
    addu $a3, $a2, $t3
    nor $v1, $zero, $v1
    and $v0, $v0, $v1
    sw $v0, 0x0($a3)
    lw $v0, 0x0($a0)
    bne $v0, $zero, 35f
     addu $v0, $a2, $t1
    lui $at, %hi(pads_hold_time)
    addu $at, $at, $a1
    sb $zero, %lo(pads_hold_time)($at)
    j 37f
     lw $v1, 0x0($a0)
35:
    lui $v1, %hi(pads_hold_time)
    addu $v1, $v1, $a1
    lbu $v1, %lo(pads_hold_time)($v1)
    sltiu $v0, $v1, 0x5
    bne $v0, $zero, 36f
     addiu $v0, $v1, 0x1
    lui $at, %hi(pads_hold_time)
    addu $at, $at, $a1
    sb $t2, %lo(pads_hold_time)($at)
    lw $v1, 0x0($a0)
    j 37f
     addu $v0, $a2, $t1
36:
    lui $at, %hi(pads_hold_time)
    addu $at, $at, $a1
    sb $v0, %lo(pads_hold_time)($at)
    lw $v1, 0x0($a3)
    addu $v0, $a2, $t1
37:
    sw $v1, 0x0($v0)
    addiu $t0, $t0, 0x1
    andi $v0, $t0, 0xFFFF
    sltiu $v0, $v0, 0x4
    bne $v0, $zero, 34b
     andi $a1, $t0, 0xFFFF
38:
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
