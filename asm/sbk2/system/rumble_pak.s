# The Rumble Paks: once a frame each pad's motor is switched on or off as was
# asked for since the frame before.

.set noreorder
.set noat
.set nomacro

# @routine 8003AC30 RumbleEmpty
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty.
# Entry: nothing. Exit: nothing.
.section .text.RumbleEmpty, "ax", @progbits
.globl RumbleEmpty
RumbleEmpty:
    jr $ra
     nop

# @routine 8003AC38 RumbleFrame
# WHAT IT DOES: Works the Rumble Paks for a frame.
# HOW: Hands their record on.
# Entry: nothing. Exit: nothing.
.section .text.RumbleFrame, "ax", @progbits
.globl RumbleFrame
RumbleFrame:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(rumble_state)
    jal RumblePadsRun
     addiu $a0, $a0, %lo(rumble_state)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003AC58 RumblePadsRun
# WHAT IT DOES: Works every pad's Rumble Pak for a frame.
# HOW: A pak that was asked for since the last frame is switched on; one that was not is switched off,
#      five frames running in case a command is lost. A pak to be set up again is, and then kept off for
#      five frames.
# Entry: the paks' record. Exit: nothing; what was asked for is used up.
.section .text.RumblePadsRun, "ax", @progbits
.globl RumblePadsRun
RumblePadsRun:
    addiu $sp, $sp, -0x38
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s7, 0x2C($sp)
    li $s7, 0x2
    sw $s5, 0x24($sp)
    lui $s5, %hi(pads_command_list)
    addiu $s5, $s5, %lo(pads_command_list)
    sw $s6, 0x28($sp)
    li $s6, 0x5
    sw $s4, 0x20($sp)
    li $s4, 0xB0
    sw $s3, 0x1C($sp)
    addu $s3, $s2, $zero
    sw $ra, 0x30($sp)
    sw $s0, 0x10($sp)
1:
    addu $s0, $s2, $s1
    lbu $v1, 0x18($s0)
    li $v0, 0x1
    beq $v1, $v0, 7f
     slti $v0, $v1, 0x2
    beq $v0, $zero, 2f
     nop
    beq $v1, $zero, 3f
     nop
    j 12f
     addiu $s4, $s4, 0x1
2:
    beq $v1, $s7, 9f
     li $a2, 0x1
    j 12f
     addiu $s4, $s4, 0x1
3:
    lui $v0, %hi(reset_seen)
    lbu $v0, %lo(reset_seen)($v0)
    bnel $v0, $zero, 12f
     addiu $s4, $s4, 0x1
    lui $v0, %hi(rumble_present)
    lbu $v0, %lo(rumble_present)($v0)
    srav $v0, $v0, $s1
    andi $v0, $v0, 0x1
    beql $v0, $zero, 12f
     addiu $s4, $s4, 0x1
    lh $v0, 0x0($s3)
    bne $v0, $zero, 5f
     li $a2, 0x1
    lbu $v0, 0x20($s0)
    beql $v0, $zero, 11f
     sh $zero, 0x0($s3)
    lui $v0, %hi(pads_next_command)
    lh $v0, %lo(pads_next_command)($v0)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    sll $v0, $v0, 3
    lui $at, %hi(pads_command_list)
    addu $at, $at, $v0
    sh $s4, %lo(pads_command_list)($at)
    lui $at, %hi(pads_command_list+0x4)
    addu $at, $at, $v0
    sw $s2, %lo(pads_command_list+0x4)($at)
    jal osSendMesg
     addu $a1, $v0, $s5
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bne $v0, $zero, 4f
     nop
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
4:
    lbu $v0, 0x20($s0)
    addiu $v0, $v0, -0x1
    j 6f
     sb $v0, 0x20($s0)
5:
    lui $v1, %hi(pads_next_command)
    lh $v1, %lo(pads_next_command)($v1)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    addiu $v0, $s1, 0xA0
    sll $v1, $v1, 3
    lui $at, %hi(pads_command_list)
    addu $at, $at, $v1
    sh $v0, %lo(pads_command_list)($at)
    lui $at, %hi(pads_command_list+0x4)
    addu $at, $at, $v1
    sw $s2, %lo(pads_command_list+0x4)($at)
    jal osSendMesg
     addu $a1, $v1, $s5
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bnel $v0, $zero, 6f
     sb $s6, 0x20($s0)
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
    sb $s6, 0x20($s0)
6:
    j 11f
     sh $zero, 0x0($s3)
7:
    lui $v1, %hi(pads_next_command)
    lh $v1, %lo(pads_next_command)($v1)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    li $a2, 0x1
    addiu $v0, $s1, 0x90
    sll $v1, $v1, 3
    lui $at, %hi(pads_command_list)
    addu $at, $at, $v1
    sh $v0, %lo(pads_command_list)($at)
    lui $at, %hi(pads_command_list+0x4)
    addu $at, $at, $v1
    sw $s2, %lo(pads_command_list+0x4)($at)
    jal osSendMesg
     addu $a1, $v1, $s5
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bnel $v0, $zero, 8f
     sb $s6, 0x20($s0)
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
    sb $s6, 0x20($s0)
8:
    j 11f
     sb $s7, 0x18($s0)
9:
    lui $v0, %hi(pads_next_command)
    lh $v0, %lo(pads_next_command)($v0)
    lui $a0, %hi(pads_commands)
    addiu $a0, $a0, %lo(pads_commands)
    sll $v0, $v0, 3
    lui $at, %hi(pads_command_list)
    addu $at, $at, $v0
    sh $s4, %lo(pads_command_list)($at)
    lui $at, %hi(pads_command_list+0x4)
    addu $at, $at, $v0
    sw $s2, %lo(pads_command_list+0x4)($at)
    jal osSendMesg
     addu $a1, $v0, $s5
    lui $v0, %hi(pads_next_command)
    lhu $v0, %lo(pads_next_command)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $v0, %lo(pads_next_command)($at)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bne $v0, $zero, 10f
     nop
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
10:
    lbu $v0, 0x20($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x20($s0)
    andi $v0, $v0, 0xFF
    beql $v0, $zero, 11f
     sb $zero, 0x18($s0)
11:
    addiu $s4, $s4, 0x1
12:
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s3, $s3, 0x2
    lw $ra, 0x30($sp)
    lw $s7, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8003AF38 RumbleAsk
# WHAT IT DOES: Asks for a pad to rumble this frame.
# HOW: Heeded when a Rumble Pak is in it.
# Entry: the pad. Exit: nothing.
.section .text.RumbleAsk, "ax", @progbits
.globl RumbleAsk
RumbleAsk:
    lui $v0, %hi(rumble_present)
    lbu $v0, %lo(rumble_present)($v0)
    andi $v1, $a0, 0xFFFF
    srav $v0, $v0, $v1
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     sll $v1, $v1, 1
    li $v0, 0x1
    lui $at, %hi(rumble_state)
    addu $at, $at, $v1
    sh $v0, %lo(rumble_state)($at)
1:
    jr $ra
     nop

# @routine 8003AF6C RumbleStopAll
# WHAT IT DOES: Has every Rumble Pak set up again and stopped.
# HOW: A pak this is happening to already is left alone.
# Entry: nothing. Exit: nothing.
.section .text.RumbleStopAll, "ax", @progbits
.globl RumbleStopAll
RumbleStopAll:
    li $a1, 0x1
    lui $v1, %hi(rumble_state+0x18)
    addiu $v1, $v1, %lo(rumble_state+0x18)
    addiu $a0, $v1, 0x4
1:
    lbu $v0, 0x0($v1)
    beql $v0, $zero, 2f
     sb $a1, 0x0($v1)
2:
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a0
    bne $v0, $zero, 1b
     nop
    jr $ra
     nop

# @routine 8003AFA0 RumbleClear
# WHAT IT DOES: Clears the Rumble Paks' record.
# HOW: Every pak counts as absent until it is looked for.
# Entry: nothing. Exit: nothing.
.section .text.RumbleClear, "ax", @progbits
.globl RumbleClear
RumbleClear:
    addu $v1, $zero, $zero
    li $a2, 0x1
    lui $v0, %hi(rumble_state+0x8)
    addiu $v0, $v0, %lo(rumble_state+0x8)
    addiu $a1, $v0, -0x8
    addu $a0, $v0, $zero
1:
    lui $at, %hi(rumble_state+0x18)
    addu $at, $at, $v1
    sb $zero, %lo(rumble_state+0x18)($at)
    sw $a2, 0x0($a0)
    sh $zero, 0x0($a1)
    addiu $a1, $a1, 0x2
    lui $at, %hi(rumble_state+0x1C)
    addu $at, $at, $v1
    sb $zero, %lo(rumble_state+0x1C)($at)
    lui $at, %hi(rumble_state+0x20)
    addu $at, $at, $v1
    sb $zero, %lo(rumble_state+0x20)($at)
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x4
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x4
    jr $ra
     nop

# @routine 8003B000 RumbleLookAsk
# WHAT IT DOES: Has a pad looked at for a Rumble Pak.
# HOW: Posts the command; RumbleLookAnswer gives the answer.
# Entry: the pad. Exit: nothing.
.section .text.RumbleLookAsk, "ax", @progbits
.globl RumbleLookAsk
RumbleLookAsk:
    addiu $sp, $sp, -0x18
    lui $a1, %hi(pads_next_command)
    lh $a1, %lo(pads_next_command)($a1)
    addiu $a0, $a0, 0x80
    lui $v0, %hi(rumble_state)
    addiu $v0, $v0, %lo(rumble_state)
    li $a2, 0x1
    sw $ra, 0x10($sp)
    sll $a1, $a1, 3
    lui $at, %hi(pads_command_list+0x4)
    addu $at, $at, $a1
    sw $v0, %lo(pads_command_list+0x4)($at)
    lui $v0, %hi(pads_command_list)
    addiu $v0, $v0, %lo(pads_command_list)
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
     li $v0, 0x1
    lui $at, %hi(pads_next_command)
    sh $zero, %lo(pads_next_command)($at)
1:
    lui $at, %hi(pads_command_running)
    sb $v0, %lo(pads_command_running)($at)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003B098 RumbleLookAnswer
# WHAT IT DOES: Says how the look for a Rumble Pak went.
# HOW: Takes the answer if it has come.
# Entry: nothing. Exit: -1 while there is no answer, 0 for a Rumble Pak, else the library's error.
.section .text.RumbleLookAnswer, "ax", @progbits
.globl RumbleLookAnswer
RumbleLookAnswer:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $s0, -0x1
    lui $a0, %hi(rumble_answers)
    addiu $a0, $a0, %lo(rumble_answers)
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
