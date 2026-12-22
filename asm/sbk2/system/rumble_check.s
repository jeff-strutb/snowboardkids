# The short scene that looks in every player's controller for a Rumble Pak
# before a race.

.set noreorder
.set noat
.set nomacro

# @routine 80033200 RumbleCheckStart
# WHAT IT DOES: Starts the look for Rumble Paks.
# HOW: Nobody has one until it is found; every controller is still to be asked.
# Entry: nothing. Exit: nothing.
.section .text.RumbleCheckStart, "ax", @progbits
.globl RumbleCheckStart
RumbleCheckStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneGetMemory
     li $a0, 0x4
    li $a0, 0x3
    addiu $v1, $v0, 0x3
    li $v0, 0x1
    lui $at, %hi(reset_seen)
    sb $v0, %lo(reset_seen)($at)
    lui $at, %hi(rumble_present)
    sb $zero, %lo(rumble_present)($at)
1:
    sb $zero, 0x0($v1)
    addiu $a0, $a0, -0x1
    bgez $a0, 1b
     addiu $v1, $v1, -0x1
    lui $a0, %hi(RumbleCheckAsk)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RumbleCheckAsk)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80033254 RumbleCheckAsk
# WHAT IT DOES: Asks the players' controllers one after another whether a Rumble Pak is in them.
# HOW: Asks and waits on the spot for the answer; an answer of 0 sets the controller's bit. The scene
#      ends in the first frame that finds all of them known.
# Entry: nothing. Exit: nothing.
.section .text.RumbleCheckAsk, "ax", @progbits
.globl RumbleCheckAsk
RumbleCheckAsk:
    addiu $sp, $sp, -0x40
    sw $ra, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    addu $s3, $zero, $zero
    blez $v1, 7f
     addu $s5, $zero, $zero
    li $s6, 0x1
    li $s4, 0x2
    li $s7, -0x1
    addu $s2, $v0, $zero
1:
    lbu $s0, 0x0($s2)
    beq $s0, $s6, 5f
     slti $v0, $s0, 0x2
    beq $v0, $zero, 2f
     nop
    beq $s0, $zero, 3f
     nop
    j 6f
     nop
2:
    beql $s0, $s4, 6f
     addiu $s5, $s5, 0x1
    j 6f
     nop
3:
    jal RumbleLookAsk
     andi $a0, $s3, 0xFFFF
    sllv $s0, $s6, $s3
    addu $s1, $s2, $zero
4:
    jal RumbleLookAnswer
     nop
    beq $v0, $s7, 4b
     nop
    bnel $v0, $zero, 6f
     sb $s4, 0x0($s1)
    lui $v0, %hi(rumble_present)
    lbu $v0, %lo(rumble_present)($v0)
    or $v0, $v0, $s0
    lui $at, %hi(rumble_present)
    sb $v0, %lo(rumble_present)($at)
    j 6f
     sb $s4, 0x0($s1)
5:
    jal RumbleLookAnswer
     nop
    bltz $v0, 6f
     nop
    bnel $v0, $zero, 6f
     sb $s4, 0x0($s2)
    lui $v0, %hi(rumble_present)
    lbu $v0, %lo(rumble_present)($v0)
    sllv $v1, $s0, $s3
    or $v0, $v0, $v1
    lui $at, %hi(rumble_present)
    sb $v0, %lo(rumble_present)($at)
    sb $s4, 0x0($s2)
6:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1
7:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    bne $s5, $v0, 8f
     nop
    lui $a0, %hi(RumbleCheckEnd)
    jal SceneEnd
     addiu $a0, $a0, %lo(RumbleCheckEnd)
8:
    lw $ra, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800333BC RumbleCheckEnd
# WHAT IT DOES: Tells the scene that asked for the look that it is over.
# HOW: Hands 1 to the parent.
# Entry: nothing. Exit: nothing.
.section .text.RumbleCheckEnd, "ax", @progbits
.globl RumbleCheckEnd
RumbleCheckEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
