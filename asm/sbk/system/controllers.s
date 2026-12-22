# The controllers' own thread: it alone talks to the controller port, for the
# sticks, the Rumble Pak and the Controller Pak. The rest of the game posts it
# a message, a command in the high nibble and a pad in the low bits.

.set noreorder
.set noat
.set nomacro

# @routine 80000450 ControllersInit
# WHAT IT DOES: Sets the controllers up and starts their thread.
# HOW: Makes the three queues, looks which ports hold a controller and counts
#   them up to the first empty port, clears the last readings and marks every
#   Rumble Pak as absent.
# Entry: nothing. Exit: nothing; controller_count the number of controllers.
.section .text.ControllersInit, "ax", @progbits
.globl ControllersInit
ControllersInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    lui $a0, %hi(controllers_events)
    lui $a1, %hi(controllers_event_message)
    addiu $a1, $a1, %lo(controllers_event_message)
    addiu $a0, $a0, %lo(controllers_events)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(controllers_commands)
    lui $a1, %hi(controllers_command_messages)
    addiu $a1, $a1, %lo(controllers_command_messages)
    addiu $a0, $a0, %lo(controllers_commands)
    jal osCreateMesgQueue
     li $a2, 0x8
    lui $a0, %hi(controllers_replies)
    lui $a1, %hi(controllers_reply_message)
    addiu $a1, $a1, %lo(controllers_reply_message)
    addiu $a0, $a0, %lo(controllers_replies)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a1, %hi(controllers_events)
    addiu $a1, $a1, %lo(controllers_events)
    li $a0, 0x5
    jal osSetEventMesg
     li $a2, 0x1
    lui $a0, %hi(controllers_events)
    lui $a1, %hi(controller_ports)
    lui $a2, %hi(controllers_status)
    addiu $a2, $a2, %lo(controllers_status)
    addiu $a1, $a1, %lo(controller_ports)
    jal osContInit
     addiu $a0, $a0, %lo(controllers_events)
    lui $v1, %hi(controller_count)
    addiu $v1, $v1, %lo(controller_count)
    sb $zero, 0x0($v1)
    lui $a0, %hi(controller_ports)
    lui $at, %hi(controllers_reading)
    lbu $a0, %lo(controller_ports)($a0)
    sb $zero, %lo(controllers_reading)($at)
    move $v0, $zero
1:
    srav $t6, $a0, $v0
    andi $t7, $t6, 0x1
    beq $t7, $zero, 2f
     addiu $v0, $v0, 0x1
    lbu $t8, 0x0($v1)
    slti $at, $v0, 0x4
    addiu $t9, $t8, 0x1
    bne $at, $zero, 1b
     sb $t9, 0x0($v1)
2:
    li $t0, 0x9
    lui $at, %hi(controllers_answer)
    sh $t0, %lo(controllers_answer)($at)
    lui $at, %hi(controllers_pads+0x3)
    sh $zero, %lo(controllers_pads)($at)
    sb $zero, %lo(controllers_pads+0x2)($at)
    sb $zero, %lo(controllers_pads+0x3)($at)
    lui $at, %hi(rumble_errors)
    li $t1, 0x1
    sw $t1, %lo(rumble_errors)($at)
    lui $at, %hi(controllers_pads+0x6)
    sh $zero, %lo(controllers_pads+0x6)($at)
    lui $at, %hi(controllers_pads+0x9)
    sb $zero, %lo(controllers_pads+0x8)($at)
    sb $zero, %lo(controllers_pads+0x9)($at)
    lui $at, %hi(rumble_errors+0x4)
    li $t2, 0x1
    sw $t2, %lo(rumble_errors+0x4)($at)
    lui $at, %hi(controllers_pads+0xF)
    sh $zero, %lo(controllers_pads+0xC)($at)
    sb $zero, %lo(controllers_pads+0xE)($at)
    sb $zero, %lo(controllers_pads+0xF)($at)
    lui $at, %hi(rumble_errors+0x8)
    li $t3, 0x1
    sw $t3, %lo(rumble_errors+0x8)($at)
    lui $at, %hi(controllers_pads+0x15)
    sh $zero, %lo(controllers_pads+0x12)($at)
    sb $zero, %lo(controllers_pads+0x14)($at)
    sb $zero, %lo(controllers_pads+0x15)($at)
    lui $a3, %hi(controllers_thread_arg)
    lui $t5, %hi(controllers_commands)
    lui $at, %hi(rumble_errors+0xC)
    li $t4, 0x1
    addiu $t5, $t5, %lo(controllers_commands)
    lw $a3, %lo(controllers_thread_arg)($a3)
    lui $a0, %hi(controllers_thread)
    lui $a2, %hi(ControllersThread)
    li $t6, 0x14
    sw $t4, %lo(rumble_errors+0xC)($at)
    sw $t6, 0x14($sp)
    addiu $a2, $a2, %lo(ControllersThread)
    addiu $a0, $a0, %lo(controllers_thread)
    sw $t5, 0x10($sp)
    jal osCreateThread
     li $a1, 0x4
    lui $a0, %hi(controllers_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(controllers_thread)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800005E4 ControllersThread
# WHAT IT DOES: The controllers' thread: waits for a command and does it.
# HOW: The high nibble says what, the low bits which pad (or which file of the
#   Controller Pak). A reading is answered on the scheduler's queue, a pak's
#   command on the thread's own; the motor's commands are not answered. The
#   motor is only driven while its last state was good.
# Entry: arg, unused. Exit: never.
# @table 800E05A0 ControllersThread_table
.section .text.ControllersThread, "ax", @progbits
.globl ControllersThread
ControllersThread:
    addiu $sp, $sp, -0x50
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s4, 0x28($sp)
    lui $s1, %hi(controllers_answer)
    lui $s2, %hi(controllers_replies)
    lui $s3, %hi(rumble_errors)
    lui $s5, %hi(controllers_events)
    lui $s6, %hi(rumble_paks)
    sw $ra, 0x3C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x50($sp)
    addiu $s6, $s6, %lo(rumble_paks)
    addiu $s5, $s5, %lo(controllers_events)
    addiu $s3, $s3, %lo(rumble_errors)
    addiu $s2, $s2, %lo(controllers_replies)
    addiu $s1, $s1, %lo(controllers_answer)
    li $s4, 0x4
    li $s7, 0x68
    li $fp, 0x1
    sw $zero, 0x4C($sp)
1:
    lui $a0, %hi(controllers_commands)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $sp, 0x4C
    jal osRecvMesg
     move $a2, $fp
    lw $a0, 0x4C($sp)
    nop
    andi $t6, $a0, 0xF0
    addiu $t7, $t6, -0x10
    sltiu $at, $t7, 0xC1
    beq $at, $zero, 1b
     move $v1, $a0
    sll $t7, $t7, 2
    lui $at, %hi(ControllersThread_table)
    addu $at, $at, $t7
    lw $t7, %lo(ControllersThread_table)($at)
    nop
    jr $t7
     nop
2:
    jal osContStartReadData
     move $a0, $s5
    move $a0, $s5
    addiu $a1, $sp, 0x48
    jal osRecvMesg
     move $a2, $fp
    lui $a0, %hi(controllers_new_pads)
    jal osContGetReadData
     addiu $a0, $a0, %lo(controllers_new_pads)
    lui $a0, %hi(pads_queue)
    addiu $a0, $a0, %lo(pads_queue)
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
3:
    move $a0, $v1
    andi $t8, $a0, 0x3
    jal PakCheckDo
     move $a0, $t8
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
4:
    move $a0, $v1
    andi $t9, $a0, 0x3
    jal PakFindGameDo
     move $a0, $t9
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
5:
    move $a0, $v1
    andi $t0, $a0, 0x3
    jal PakLoadGameDo
     move $a0, $t0
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
6:
    move $a0, $v1
    andi $t1, $a0, 0x3
    jal PakSaveGameDo
     move $a0, $t1
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
7:
    move $a0, $v1
    andi $t2, $a0, 0x3
    jal PakRepairDo
     move $a0, $t2
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
8:
    andi $s0, $v1, 0x3
    multu $s0, $s7
    move $a2, $s0
    move $a0, $s5
    mflo $t3
    addu $a1, $s6, $t3
    jal osMotorInit
     nop
    sll $t4, $s0, 2
    addu $t5, $s3, $t4
    sw $v0, 0x0($t5)
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
9:
    andi $s0, $v1, 0x3
    multu $s0, $s7
    move $a2, $s0
    move $a0, $s5
    mflo $t6
    addu $a1, $s6, $t6
    jal osMotorInit
     nop
    sll $t7, $s0, 2
    addu $t8, $s3, $t7
    b 1b
     sw $v0, 0x0($t8)
10:
    andi $t9, $a0, 0x3
    sll $t0, $t9, 2
    addu $t1, $s3, $t0
    lw $v0, 0x0($t1)
    sw $a0, 0x4C($sp)
    beq $fp, $v0, 1b
     li $at, 0xB
    beq $v0, $at, 1b
     sw $a0, 0x4C($sp)
    beq $s4, $v0, 1b
     sw $a0, 0x4C($sp)
    andi $s0, $v1, 0x3
    multu $s0, $s7
    mflo $t2
    addu $a0, $s6, $t2
    jal osMotorStart
     nop
    bne $v0, $s4, 1b
     sll $t3, $s0, 2
    addu $t4, $s3, $t3
    b 1b
     sw $s4, 0x0($t4)
11:
    andi $t5, $a0, 0x3
    sll $t6, $t5, 2
    addu $t7, $s3, $t6
    lw $v0, 0x0($t7)
    sw $a0, 0x4C($sp)
    beq $fp, $v0, 1b
     li $at, 0xB
    beq $v0, $at, 1b
     sw $a0, 0x4C($sp)
    beq $s4, $v0, 1b
     sw $a0, 0x4C($sp)
    andi $s0, $v1, 0x3
    multu $s0, $s7
    mflo $t8
    addu $a0, $s6, $t8
    jal osMotorStop
     nop
    bne $v0, $s4, 1b
     sll $t9, $s0, 2
    addu $t0, $s3, $t9
    b 1b
     sw $s4, 0x0($t0)
12:
    jal PakListFilesDo
     nop
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
13:
    move $a0, $v1
    andi $t1, $a0, 0xF
    jal PakEraseFileDo
     move $a0, $t1
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
14:
    jal PakMeasureDo
     nop
    move $a0, $s2
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    b 1b
     nop
    nop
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
     addiu $sp, $sp, 0x50
.section .rodata.ControllersThread_table, "a", @progbits
ControllersThread_table:
    .word 2b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 3b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 4b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 5b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 6b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 7b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 8b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 10b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 11b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 12b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 13b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 14b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 9b

# @routine 80000960 ControllersReadStart
# WHAT IT DOES: Asks for a reading of the controllers.
# HOW: Only when there is one and no reading is on its way.
# Entry: nothing. Exit: nothing; controllers_reading is 1 until ControllersReadTake.
.section .text.ControllersReadStart, "ax", @progbits
.globl ControllersReadStart
ControllersReadStart:
    lui $t6, %hi(controllers_reading)
    lbu $t6, %lo(controllers_reading)($t6)
    addiu $sp, $sp, -0x18
    bne $t6, $zero, 1f
     sw $ra, 0x14($sp)
    lui $t7, %hi(controller_ports)
    lbu $t7, %lo(controller_ports)($t7)
    lui $a0, %hi(controllers_commands)
    beq $t7, $zero, 1f
     addiu $a0, $a0, %lo(controllers_commands)
    li $a1, 0x10
    jal osSendMesg
     li $a2, 0x1
    li $t8, 0x1
    lui $at, %hi(controllers_reading)
    sb $t8, %lo(controllers_reading)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800009B0 ControllersReadTake
# WHAT IT DOES: Takes over a finished reading of the controllers.
# HOW: Copies each present pad that read without error; a failed one keeps
#   its last reading.
# Entry: nothing. Exit: nothing; controllers_pads the sticks and buttons.
.section .text.ControllersReadTake, "ax", @progbits
.globl ControllersReadTake
ControllersReadTake:
    lui $v1, %hi(controller_ports)
    lui $t0, %hi(controllers_pads)
    lui $a2, %hi(controllers_new_pads)
    lbu $v1, %lo(controller_ports)($v1)
    addiu $a2, $a2, %lo(controllers_new_pads)
    addiu $t0, $t0, %lo(controllers_pads)
    move $v0, $zero
    move $a0, $zero
    li $a3, 0x6
1:
    srav $t6, $v1, $a0
    andi $t7, $t6, 0x1
    beq $t7, $zero, 2f
     nop
    multu $v0, $a3
    mflo $a0
    addu $a1, $a2, $a0
    lbu $t8, 0x4($a1)
    nop
    bne $t8, $zero, 2f
     nop
    lwl $at, 0x0($a1)
    lwr $at, 0x3($a1)
    addu $t9, $t0, $a0
    swl $at, 0x0($t9)
    swr $at, 0x3($t9)
    lhu $at, 0x4($a1)
    nop
    sh $at, 0x4($t9)
2:
    addiu $v0, $v0, 0x1
    andi $a0, $v0, 0xFFFF
    slti $at, $a0, 0x4
    bne $at, $zero, 1b
     move $v0, $a0
    lui $at, %hi(controllers_reading)
    jr $ra
     sb $zero, %lo(controllers_reading)($at)

# @routine 80000A40 RumbleFind
# WHAT IT DOES: Looks for a Rumble Pak in a pad and waits for the answer.
# HOW: Posts the command and sleeps on the reply queue.
# Entry: pad. Exit: nothing; rumble_errors the result, 0 when there is one.
.section .text.RumbleFind, "ax", @progbits
.globl RumbleFind
RumbleFind:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    andi $a3, $a0, 0xFFFF
    sw $ra, 0x14($sp)
    lui $a0, %hi(controllers_commands)
    sw $zero, 0x1C($sp)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0x70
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

# @routine 80000A8C RumbleRun
# WHAT IT DOES: Works a pad's Rumble Pak once a frame.
# HOW: A pak that failed, but is one of those the game uses, is set up again;
#   a good one runs if RumbleAsk asked for it since the last frame and
#   stops if not.
# Entry: pad. Exit: nothing; the request is used up.
.section .text.RumbleRun, "ax", @progbits
.globl RumbleRun
RumbleRun:
    andi $a3, $a0, 0xFFFF
    sll $t6, $a3, 2
    lui $v0, %hi(rumble_errors)
    addu $v0, $v0, $t6
    lw $v0, %lo(rumble_errors)($v0)
    addiu $sp, $sp, -0x20
    li $at, 0x1
    sw $ra, 0x14($sp)
    bne $v0, $at, 1f
     sw $a0, 0x20($sp)
    lui $t8, %hi(rumble_pads)
    lbu $t8, %lo(rumble_pads)($t8)
    li $t9, 0x1
    sll $t7, $a3, 1
    lui $at, %hi(rumble_wanted)
    sllv $t0, $t9, $a3
    addu $at, $at, $t7
    and $t1, $t8, $t0
    beq $t1, $zero, 5f
     sh $zero, %lo(rumble_wanted)($at)
    lui $a0, %hi(controllers_commands)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0xD0
    jal osSendMesg
     li $a2, 0x1
    b 6f
     lw $ra, 0x14($sp)
1:
    li $at, 0xB
    bne $v0, $at, 2f
     sll $t2, $a3, 1
    lui $t3, %hi(rumble_pads)
    lbu $t3, %lo(rumble_pads)($t3)
    li $t4, 0x1
    lui $at, %hi(rumble_wanted)
    sllv $t5, $t4, $a3
    addu $at, $at, $t2
    and $t6, $t3, $t5
    beq $t6, $zero, 5f
     sh $zero, %lo(rumble_wanted)($at)
    lui $a0, %hi(controllers_commands)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0xD0
    jal osSendMesg
     li $a2, 0x1
    b 6f
     lw $ra, 0x14($sp)
2:
    li $at, 0x4
    bne $v0, $at, 3f
     sll $t2, $a3, 1
    lui $t9, %hi(rumble_pads)
    lbu $t9, %lo(rumble_pads)($t9)
    li $t8, 0x1
    sll $t7, $a3, 1
    lui $at, %hi(rumble_wanted)
    sllv $t0, $t8, $a3
    addu $at, $at, $t7
    and $t1, $t9, $t0
    beq $t1, $zero, 5f
     sh $zero, %lo(rumble_wanted)($at)
    lui $a0, %hi(controllers_commands)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0xD0
    jal osSendMesg
     li $a2, 0x1
    b 6f
     lw $ra, 0x14($sp)
3:
    lui $t4, %hi(rumble_wanted)
    addiu $t4, $t4, %lo(rumble_wanted)
    addu $v0, $t2, $t4
    lh $t3, 0x0($v0)
    lui $a0, %hi(controllers_commands)
    bne $t3, $zero, 4f
     addiu $a0, $a0, %lo(controllers_commands)
    lui $a0, %hi(controllers_commands)
    addiu $a0, $a0, %lo(controllers_commands)
    addiu $a1, $a3, 0x90
    li $a2, 0x1
    jal osSendMesg
     sw $v0, 0x1C($sp)
    lw $v0, 0x1C($sp)
    b 5f
     sh $zero, 0x0($v0)
4:
    addiu $a1, $a3, 0x80
    li $a2, 0x1
    jal osSendMesg
     sw $v0, 0x1C($sp)
    lw $v0, 0x1C($sp)
    nop
    sh $zero, 0x0($v0)
5:
    lw $ra, 0x14($sp)
6:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80000C00 RumbleAsk
# WHAT IT DOES: Asks for a pad to rumble this frame.
# HOW: Heeded when rumble is on and the pad has a Rumble Pak.
# Entry: pad. Exit: nothing; rumble_wanted.
.section .text.RumbleAsk, "ax", @progbits
.globl RumbleAsk
RumbleAsk:
    lui $t7, %hi(rumble_on)
    lbu $t7, %lo(rumble_on)($t7)
    sw $a0, 0x0($sp)
    beq $t7, $zero, 1f
     andi $t6, $a0, 0xFFFF
    lui $t8, %hi(rumble_pads)
    lbu $t8, %lo(rumble_pads)($t8)
    li $t9, 0x1
    sllv $t0, $t9, $t6
    and $t1, $t8, $t0
    beq $t1, $zero, 1f
     li $t2, 0x1
    sll $t3, $t6, 1
    lui $at, %hi(rumble_wanted)
    addu $at, $at, $t3
    sh $t2, %lo(rumble_wanted)($at)
1:
    jr $ra
     nop
