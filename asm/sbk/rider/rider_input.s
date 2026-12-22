# What a rider's buttons and stick say this frame: read from the controller or
# played back from a recording, and recorded on the way.

.set noreorder
.set noat
.set nomacro

# @routine 80083D80 RiderDemoRecord
# WHAT IT DOES: Records a rider's frame of a demo.
# HOW: The stick as it is, seven buttons packed in a byte. Stops after
#   DEMO_FRAMES.
# Entry: the rider. Exit: nothing.
.section .text.RiderDemoRecord, "ax", @progbits
.globl RiderDemoRecord
RiderDemoRecord:
    move $a1, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(run_tape)
    sw $ra, 0x14($sp)
    lh $a0, %lo(run_tape)($a0)
    jal MemoryAddress
     sw $a1, 0x18($sp)
    lw $a1, 0x18($sp)
    li $a2, 0x3
    lh $v1, 0x60A($a1)
    nop
    slti $at, $v1, 0x960
    beq $at, $zero, 8f
     lw $ra, 0x14($sp)
    multu $v1, $a2
    lhu $t7, 0x0($a1)
    lb $t6, 0x90($a1)
    sll $t8, $t7, 3
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t9, $v0, $t8
    mflo $t0
    addu $t1, $t9, $t0
    sb $t6, 0x1($t1)
    lh $t7, 0x60A($a1)
    lhu $t3, 0x0($a1)
    multu $t7, $a2
    sll $t4, $t3, 3
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 5
    lb $t2, 0x91($a1)
    addu $t5, $v0, $t4
    mflo $t8
    addu $t9, $t5, $t8
    sb $t2, 0x2($t9)
    lh $t3, 0x60A($a1)
    lhu $t0, 0x0($a1)
    multu $t3, $a2
    sll $t6, $t0, 3
    subu $t6, $t6, $t0
    sll $t6, $t6, 5
    addu $t6, $t6, $t0
    sll $t6, $t6, 5
    addu $t1, $v0, $t6
    mflo $t4
    addu $t7, $t1, $t4
    sb $zero, 0x0($t7)
    lw $a0, 0x84($a1)
    nop
    andi $t5, $a0, 0x8
    beq $t5, $zero, 1f
     andi $t4, $a0, 0x4
    lh $t0, 0x60A($a1)
    lhu $t8, 0x0($a1)
    multu $t0, $a2
    sll $t2, $t8, 3
    subu $t2, $t2, $t8
    sll $t2, $t2, 5
    addu $t2, $t2, $t8
    sll $t2, $t2, 5
    addu $t9, $v0, $t2
    mflo $t6
    addu $v1, $t9, $t6
    lbu $t3, 0x0($v1)
    nop
    ori $t1, $t3, 0x1
    sb $t1, 0x0($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t4, $a0, 0x4
1:
    beq $t4, $zero, 2f
     andi $t3, $a0, 0x1
    lh $t2, 0x60A($a1)
    lhu $t7, 0x0($a1)
    multu $t2, $a2
    sll $t5, $t7, 3
    subu $t5, $t5, $t7
    sll $t5, $t5, 5
    addu $t5, $t5, $t7
    sll $t5, $t5, 5
    addu $t8, $v0, $t5
    mflo $t0
    addu $v1, $t8, $t0
    lbu $t9, 0x0($v1)
    nop
    ori $t6, $t9, 0x2
    sb $t6, 0x0($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t3, $a0, 0x1
2:
    beq $t3, $zero, 3f
     andi $t9, $a0, 0x2
    lh $t5, 0x60A($a1)
    lhu $t1, 0x0($a1)
    multu $t5, $a2
    sll $t4, $t1, 3
    subu $t4, $t4, $t1
    sll $t4, $t4, 5
    addu $t4, $t4, $t1
    sll $t4, $t4, 5
    addu $t7, $v0, $t4
    mflo $t2
    addu $v1, $t7, $t2
    lbu $t8, 0x0($v1)
    nop
    ori $t0, $t8, 0x8
    sb $t0, 0x0($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t9, $a0, 0x2
3:
    beq $t9, $zero, 4f
     andi $t8, $a0, 0x8000
    lh $t4, 0x60A($a1)
    lhu $t6, 0x0($a1)
    multu $t4, $a2
    sll $t3, $t6, 3
    subu $t3, $t3, $t6
    sll $t3, $t3, 5
    addu $t3, $t3, $t6
    sll $t3, $t3, 5
    addu $t1, $v0, $t3
    mflo $t5
    addu $v1, $t1, $t5
    lbu $t7, 0x0($v1)
    nop
    ori $t2, $t7, 0x4
    sb $t2, 0x0($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t8, $a0, 0x8000
4:
    beq $t8, $zero, 5f
     andi $t7, $a0, 0x4000
    lh $t3, 0x60A($a1)
    lhu $t0, 0x0($a1)
    multu $t3, $a2
    sll $t9, $t0, 3
    subu $t9, $t9, $t0
    sll $t9, $t9, 5
    addu $t9, $t9, $t0
    sll $t9, $t9, 5
    addu $t6, $v0, $t9
    mflo $t4
    addu $v1, $t6, $t4
    lbu $t1, 0x0($v1)
    nop
    ori $t5, $t1, 0x10
    sb $t5, 0x0($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t7, $a0, 0x4000
5:
    beq $t7, $zero, 6f
     andi $t1, $a0, 0x2000
    lh $t9, 0x60A($a1)
    lhu $t2, 0x0($a1)
    multu $t9, $a2
    sll $t8, $t2, 3
    subu $t8, $t8, $t2
    sll $t8, $t8, 5
    addu $t8, $t8, $t2
    sll $t8, $t8, 5
    addu $t0, $v0, $t8
    mflo $t3
    addu $v1, $t0, $t3
    lbu $t6, 0x0($v1)
    nop
    ori $t4, $t6, 0x20
    sb $t4, 0x0($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t1, $a0, 0x2000
6:
    beq $t1, $zero, 7f
     nop
    lh $t8, 0x60A($a1)
    lhu $t5, 0x0($a1)
    multu $t8, $a2
    sll $t7, $t5, 3
    subu $t7, $t7, $t5
    sll $t7, $t7, 5
    addu $t7, $t7, $t5
    sll $t7, $t7, 5
    addu $t2, $v0, $t7
    mflo $t9
    addu $v1, $t2, $t9
    lbu $t0, 0x0($v1)
    nop
    ori $t3, $t0, 0x40
    sb $t3, 0x0($v1)
7:
    lh $t6, 0x60A($a1)
    nop
    addiu $t4, $t6, 0x1
    sh $t4, 0x60A($a1)
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8008409C RiderDemoPlay
# WHAT IT DOES: Plays back a rider's frame of a demo.
# HOW: The other way round from RiderDemoRecord. After the last frame the
#   controller is at rest.
# Entry: the rider. Exit: nothing.
.section .text.RiderDemoPlay, "ax", @progbits
.globl RiderDemoPlay
RiderDemoPlay:
    move $a1, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(run_tape)
    sw $ra, 0x14($sp)
    lh $a0, %lo(run_tape)($a0)
    jal MemoryAddress
     sw $a1, 0x18($sp)
    lw $a1, 0x18($sp)
    nop
    lh $a2, 0x60A($a1)
    nop
    slti $at, $a2, 0x960
    beq $at, $zero, 8f
     sll $t9, $a2, 2
    lhu $t6, 0x0($a1)
    subu $t9, $t9, $a2
    sll $t7, $t6, 3
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t8, $v0, $t7
    addu $v1, $t8, $t9
    lb $t0, 0x1($v1)
    ori $t4, $zero, 0x8
    sb $t0, 0x90($a1)
    lb $t1, 0x2($v1)
    sw $zero, 0x84($a1)
    sb $t1, 0x91($a1)
    lbu $a0, 0x0($v1)
    nop
    andi $t2, $a0, 0x1
    beq $t2, $zero, 1f
     andi $t0, $a0, 0x2
    lhu $t5, 0x0($a1)
    lh $a2, 0x60A($a1)
    sll $t6, $t5, 3
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 5
    sll $t8, $a2, 2
    addu $t7, $v0, $t6
    subu $t8, $t8, $a2
    addu $t9, $t7, $t8
    sw $t4, 0x84($a1)
    lbu $a0, 0x0($t9)
    nop
    andi $t0, $a0, 0x2
1:
    beq $t0, $zero, 2f
     andi $t8, $a0, 0x8
    lhu $t3, 0x0($a1)
    lh $a2, 0x60A($a1)
    sll $t4, $t3, 3
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    lw $t1, 0x84($a1)
    addu $t4, $t4, $t3
    sll $t4, $t4, 5
    sll $t6, $a2, 2
    addu $t5, $v0, $t4
    subu $t6, $t6, $a2
    ori $t2, $t1, 0x4
    sw $t2, 0x84($a1)
    addu $t7, $t5, $t6
    lbu $a0, 0x0($t7)
    nop
    andi $t8, $a0, 0x8
2:
    beq $t8, $zero, 3f
     andi $t6, $a0, 0x4
    lhu $t1, 0x0($a1)
    lh $a2, 0x60A($a1)
    sll $t2, $t1, 3
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    lw $t9, 0x84($a1)
    addu $t2, $t2, $t1
    sll $t2, $t2, 5
    sll $t4, $a2, 2
    addu $t3, $v0, $t2
    subu $t4, $t4, $a2
    ori $t0, $t9, 0x1
    sw $t0, 0x84($a1)
    addu $t5, $t3, $t4
    lbu $a0, 0x0($t5)
    nop
    andi $t6, $a0, 0x4
3:
    beq $t6, $zero, 4f
     andi $t4, $a0, 0x10
    lhu $t9, 0x0($a1)
    lh $a2, 0x60A($a1)
    sll $t0, $t9, 3
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    lw $t7, 0x84($a1)
    addu $t0, $t0, $t9
    sll $t0, $t0, 5
    sll $t2, $a2, 2
    addu $t1, $v0, $t0
    subu $t2, $t2, $a2
    ori $t8, $t7, 0x2
    sw $t8, 0x84($a1)
    addu $t3, $t1, $t2
    lbu $a0, 0x0($t3)
    nop
    andi $t4, $a0, 0x10
4:
    beq $t4, $zero, 5f
     andi $t2, $a0, 0x20
    lhu $t7, 0x0($a1)
    lh $a2, 0x60A($a1)
    sll $t8, $t7, 3
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    lw $t5, 0x84($a1)
    addu $t8, $t8, $t7
    sll $t8, $t8, 5
    sll $t0, $a2, 2
    addu $t9, $v0, $t8
    subu $t0, $t0, $a2
    ori $t6, $t5, 0x8000
    sw $t6, 0x84($a1)
    addu $t1, $t9, $t0
    lbu $a0, 0x0($t1)
    nop
    andi $t2, $a0, 0x20
5:
    beq $t2, $zero, 6f
     andi $t0, $a0, 0x40
    lhu $t5, 0x0($a1)
    lh $a2, 0x60A($a1)
    sll $t6, $t5, 3
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    lw $t3, 0x84($a1)
    addu $t6, $t6, $t5
    sll $t6, $t6, 5
    sll $t8, $a2, 2
    addu $t7, $v0, $t6
    subu $t8, $t8, $a2
    ori $t4, $t3, 0x4000
    sw $t4, 0x84($a1)
    addu $t9, $t7, $t8
    lbu $a0, 0x0($t9)
    nop
    andi $t0, $a0, 0x40
6:
    beq $t0, $zero, 7f
     addiu $t3, $a2, 0x1
    lw $t1, 0x84($a1)
    lh $a2, 0x60A($a1)
    ori $t2, $t1, 0x2000
    sw $t2, 0x84($a1)
    addiu $t3, $a2, 0x1
7:
    b 9f
     sh $t3, 0x60A($a1)
8:
    sb $zero, 0x90($a1)
    sb $zero, 0x91($a1)
    sw $zero, 0x84($a1)
9:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8008431C RiderInputRecord
# WHAT IT DOES: Records a rider's frame, of a demo or of a run to be kept.
# HOW: run_recording 5 is a demo. A run that goes on past RUN_FRAMES is marked bad.
# Entry: the rider. Exit: nothing.
.section .text.RiderInputRecord, "ax", @progbits
.globl RiderInputRecord
RiderInputRecord:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lb $t6, 0x15($a0)
    li $at, 0x5
    bne $t6, $at, 1f
     move $a1, $a0
    jal RiderDemoRecord
     nop
    b 11f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(run_tape)
    lh $a0, %lo(run_tape)($a0)
    jal MemoryAddress
     sw $a1, 0x18($sp)
    lw $v1, 0x0($v0)
    lw $a1, 0x18($sp)
    slti $at, $v1, 0x1194
    bne $at, $zero, 2f
     nop
    b 10f
     sb $zero, 0x8($v0)
2:
    lb $t7, 0x90($a1)
    addu $t8, $v0, $v1
    sb $t7, 0xD($t8)
    lw $t0, 0x0($v0)
    lb $t9, 0x91($a1)
    addu $t1, $v0, $t0
    sb $t9, 0x11A1($t1)
    lw $t2, 0x0($v0)
    nop
    addu $t3, $v0, $t2
    sb $zero, 0x2335($t3)
    lw $a0, 0x84($a1)
    nop
    andi $t4, $a0, 0x8
    beq $t4, $zero, 3f
     andi $t8, $a0, 0x4
    lw $t5, 0x0($v0)
    nop
    addu $v1, $v0, $t5
    lbu $t6, 0x2335($v1)
    nop
    ori $t7, $t6, 0x1
    sb $t7, 0x2335($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t8, $a0, 0x4
3:
    beq $t8, $zero, 4f
     andi $t2, $a0, 0x1
    lw $t0, 0x0($v0)
    nop
    addu $v1, $v0, $t0
    lbu $t9, 0x2335($v1)
    nop
    ori $t1, $t9, 0x2
    sb $t1, 0x2335($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t2, $a0, 0x1
4:
    beq $t2, $zero, 5f
     andi $t6, $a0, 0x2
    lw $t3, 0x0($v0)
    nop
    addu $v1, $v0, $t3
    lbu $t4, 0x2335($v1)
    nop
    ori $t5, $t4, 0x8
    sb $t5, 0x2335($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t6, $a0, 0x2
5:
    beq $t6, $zero, 6f
     andi $t9, $a0, 0x8000
    lw $t7, 0x0($v0)
    nop
    addu $v1, $v0, $t7
    lbu $t8, 0x2335($v1)
    nop
    ori $t0, $t8, 0x4
    sb $t0, 0x2335($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t9, $a0, 0x8000
6:
    beq $t9, $zero, 7f
     andi $t4, $a0, 0x4000
    lw $t1, 0x0($v0)
    nop
    addu $v1, $v0, $t1
    lbu $t2, 0x2335($v1)
    nop
    ori $t3, $t2, 0x10
    sb $t3, 0x2335($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t4, $a0, 0x4000
7:
    beq $t4, $zero, 8f
     andi $t8, $a0, 0x2000
    lw $t5, 0x0($v0)
    nop
    addu $v1, $v0, $t5
    lbu $t6, 0x2335($v1)
    nop
    ori $t7, $t6, 0x20
    sb $t7, 0x2335($v1)
    lw $a0, 0x84($a1)
    nop
    andi $t8, $a0, 0x2000
8:
    beq $t8, $zero, 9f
     nop
    lw $t0, 0x0($v0)
    nop
    addu $v1, $v0, $t0
    lbu $t9, 0x2335($v1)
    nop
    ori $t1, $t9, 0x40
    sb $t1, 0x2335($v1)
9:
    lw $t2, 0x0($v0)
    nop
    addiu $t3, $t2, 0x1
    sw $t3, 0x0($v0)
    sw $t3, 0x4($v0)
10:
    lw $ra, 0x14($sp)
11:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80084510 RiderInputPlay
# WHAT IT DOES: Plays back a rider's frame, of a demo or of a kept run.
# HOW: run_playing 5 is a demo, 1 the run read from a pak, 2 the one just recorded; any other value
#   leaves the tape unset. Past the end nothing changes, so the last frame
#   stays.
# Entry: the rider. Exit: nothing.
.section .text.RiderInputPlay, "ax", @progbits
.globl RiderInputPlay
RiderInputPlay:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    lb $a2, 0x16($a0)
    li $at, 0x5
    bne $a2, $at, 1f
     move $a1, $a0
    jal RiderDemoPlay
     nop
    b 12f
     lw $ra, 0x14($sp)
1:
    li $at, 0x1
    bne $a2, $at, 2f
     lui $a0, %hi(pak_run_tape)
    lh $a0, %lo(pak_run_tape)($a0)
    jal MemoryAddress
     sw $a1, 0x20($sp)
    lw $a1, 0x20($sp)
    nop
    lb $a2, 0x16($a1)
    sw $v0, 0x1C($sp)
2:
    lw $v1, 0x1C($sp)
    li $at, 0x2
    bne $a2, $at, 3f
     lui $a0, %hi(run_tape)
    lh $a0, %lo(run_tape)($a0)
    jal MemoryAddress
     sw $a1, 0x20($sp)
    lw $a1, 0x20($sp)
    move $v1, $v0
3:
    lb $t6, 0x8($v1)
    nop
    beq $t6, $zero, 12f
     lw $ra, 0x14($sp)
    lw $v0, 0x0($v1)
    nop
    slti $at, $v0, 0x1194
    beq $at, $zero, 11f
     addu $t7, $v1, $v0
    lb $t8, 0xD($t7)
    ori $t5, $zero, 0x8
    sb $t8, 0x90($a1)
    lw $t9, 0x0($v1)
    nop
    addu $t0, $v1, $t9
    lb $t1, 0x11A1($t0)
    sw $zero, 0x84($a1)
    sb $t1, 0x91($a1)
    lw $v0, 0x0($v1)
    nop
    addu $t2, $v1, $v0
    lbu $a0, 0x2335($t2)
    nop
    andi $t3, $a0, 0x1
    beq $t3, $zero, 4f
     andi $t7, $a0, 0x2
    sw $t5, 0x84($a1)
    lw $v0, 0x0($v1)
    nop
    addu $t6, $v1, $v0
    lbu $a0, 0x2335($t6)
    nop
    andi $t7, $a0, 0x2
4:
    beq $t7, $zero, 5f
     andi $t1, $a0, 0x8
    lw $t8, 0x84($a1)
    nop
    ori $t9, $t8, 0x4
    sw $t9, 0x84($a1)
    lw $v0, 0x0($v1)
    nop
    addu $t0, $v1, $v0
    lbu $a0, 0x2335($t0)
    nop
    andi $t1, $a0, 0x8
5:
    beq $t1, $zero, 6f
     andi $t5, $a0, 0x4
    lw $t2, 0x84($a1)
    nop
    ori $t3, $t2, 0x1
    sw $t3, 0x84($a1)
    lw $v0, 0x0($v1)
    nop
    addu $t4, $v1, $v0
    lbu $a0, 0x2335($t4)
    nop
    andi $t5, $a0, 0x4
6:
    beq $t5, $zero, 7f
     andi $t9, $a0, 0x10
    lw $t6, 0x84($a1)
    nop
    ori $t7, $t6, 0x2
    sw $t7, 0x84($a1)
    lw $v0, 0x0($v1)
    nop
    addu $t8, $v1, $v0
    lbu $a0, 0x2335($t8)
    nop
    andi $t9, $a0, 0x10
7:
    beq $t9, $zero, 8f
     andi $t3, $a0, 0x20
    lw $t0, 0x84($a1)
    nop
    ori $t1, $t0, 0x8000
    sw $t1, 0x84($a1)
    lw $v0, 0x0($v1)
    nop
    addu $t2, $v1, $v0
    lbu $a0, 0x2335($t2)
    nop
    andi $t3, $a0, 0x20
8:
    beq $t3, $zero, 9f
     andi $t7, $a0, 0x40
    lw $t4, 0x84($a1)
    nop
    ori $t5, $t4, 0x4000
    sw $t5, 0x84($a1)
    lw $v0, 0x0($v1)
    nop
    addu $t6, $v1, $v0
    lbu $a0, 0x2335($t6)
    nop
    andi $t7, $a0, 0x40
9:
    beq $t7, $zero, 10f
     addiu $t0, $v0, 0x1
    lw $t8, 0x84($a1)
    nop
    ori $t9, $t8, 0x2000
    sw $t9, 0x84($a1)
    lw $v0, 0x0($v1)
    nop
    addiu $t0, $v0, 0x1
10:
    sw $t0, 0x0($v1)
11:
    lw $ra, 0x14($sp)
12:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80084730 RiderInputRead
# WHAT IT DOES: Reads a rider's controls for this frame.
# HOW: From the controller, recorded if run_recording says so, or from a recording if
#   run_playing does. The stick tipped far enough counts as one of four more buttons;
#   the clearing of those near the middle does nothing, all four were cleared
#   before. Before the start and after the finish nothing is pressed.
# Entry: the rider. Exit: nothing; pad_held is what is held, pad_pressed what was just
#   pressed, pad_before what was held the frame before.
.section .text.RiderInputRead, "ax", @progbits
.globl RiderInputRead
RiderInputRead:
    lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x1
    bne $t7, $zero, 12f
     sw $ra, 0x14($sp)
    lw $t8, 0x2FC($a0)
    lui $t1, %hi(riders+0x84)
    andi $t9, $t8, 0x40
    bne $t9, $zero, 12f
     nop
    lhu $v0, 0x0($a0)
    lb $t2, 0x16($a0)
    sll $t0, $v0, 2
    subu $t0, $t0, $v0
    sll $t0, $t0, 5
    addu $t0, $t0, $v0
    sll $t0, $t0, 2
    subu $t0, $t0, $v0
    sll $t0, $t0, 2
    addu $t1, $t1, $t0
    lw $t1, %lo(riders+0x84)($t1)
    bne $t2, $zero, 1f
     sw $t1, 0x8C($a0)
    sll $t3, $v0, 2
    lui $t4, %hi(buttons_held)
    addu $t4, $t4, $t3
    lw $t4, %lo(buttons_held)($t4)
    lui $t5, %hi(pad_stick_x)
    addu $t5, $t5, $v0
    sw $t4, 0x84($a0)
    lb $t5, %lo(pad_stick_x)($t5)
    lui $t6, %hi(pad_stick_y)
    addu $t6, $t6, $v0
    sb $t5, 0x90($a0)
    lb $t6, %lo(pad_stick_y)($t6)
    lb $t7, 0x15($a0)
    sb $t6, 0x91($a0)
    beq $t7, $zero, 2f
     nop
    jal RiderInputRecord
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    b 3f
     lw $t8, 0x84($a0)
1:
    jal RiderInputPlay
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
2:
    lw $t8, 0x84($a0)
3:
    lui $at, 0xFFF0                      # 0xFFF0FFFF
    lb $v0, 0x90($a0)
    ori $at, $at, 0xFFFF
    and $t9, $t8, $at
    slti $at, $v0, 0x1B
    bne $at, $zero, 4f
     sw $t9, 0x84($a0)
    lui $at, 0x4                         # 0x00040000
    or $t1, $t9, $at
    lb $v0, 0x90($a0)
    sw $t1, 0x84($a0)
4:
    slti $at, $v0, -0x1A
    beq $at, $zero, 5f
     nop
    lw $t2, 0x84($a0)
    lui $at, 0x8                         # 0x00080000
    or $t3, $t2, $at
    sw $t3, 0x84($a0)
5:
    lb $v0, 0x91($a0)
    nop
    slti $at, $v0, 0x1B
    bne $at, $zero, 6f
     slti $at, $v0, -0x1A
    lw $t4, 0x84($a0)
    lui $at, 0x1                         # 0x00010000
    or $t5, $t4, $at
    lb $v0, 0x91($a0)
    sw $t5, 0x84($a0)
    slti $at, $v0, -0x1A
6:
    beq $at, $zero, 7f
     nop
    lw $t6, 0x84($a0)
    lui $at, 0x2                         # 0x00020000
    or $t7, $t6, $at
    sw $t7, 0x84($a0)
7:
    lb $v0, 0x90($a0)
    nop
    slti $at, $v0, 0x8
    beq $at, $zero, 8f
     slti $at, $v0, -0x7
    lw $t8, 0x84($a0)
    lui $at, 0xFFFB                      # 0xFFFBFFFF
    ori $at, $at, 0xFFFF
    and $t9, $t8, $at
    lb $v0, 0x90($a0)
    sw $t9, 0x84($a0)
    slti $at, $v0, -0x7
8:
    bne $at, $zero, 9f
     nop
    lw $t0, 0x84($a0)
    lui $at, 0xFFF7                      # 0xFFF7FFFF
    ori $at, $at, 0xFFFF
    and $t1, $t0, $at
    sw $t1, 0x84($a0)
9:
    lb $v0, 0x91($a0)
    nop
    slti $at, $v0, 0x8
    beq $at, $zero, 10f
     slti $at, $v0, -0x7
    lw $t2, 0x84($a0)
    lui $at, 0xFFFE                      # 0xFFFEFFFF
    ori $at, $at, 0xFFFF
    and $t3, $t2, $at
    lb $v0, 0x91($a0)
    sw $t3, 0x84($a0)
    slti $at, $v0, -0x7
10:
    bne $at, $zero, 11f
     nop
    lw $t4, 0x84($a0)
    lui $at, 0xFFFD                      # 0xFFFDFFFF
    ori $at, $at, 0xFFFF
    and $t5, $t4, $at
    sw $t5, 0x84($a0)
11:
    lw $t7, 0x8C($a0)
    lw $t6, 0x84($a0)
    nor $t8, $t7, $zero
    and $t9, $t6, $t8
    b 13f
     sw $t9, 0x88($a0)
12:
    sw $zero, 0x8C($a0)
    sw $zero, 0x84($a0)
    sw $zero, 0x88($a0)
    sb $zero, 0x90($a0)
    sb $zero, 0x91($a0)
13:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80084958 RiderStruggleCount
# WHAT IT DOES: Counts what a rider newly presses this frame, for the states he
#   gets out of by struggling.
# HOW: One for a new tip of the stick, one for A or B. A computer rider gets
#   one a quarter of the time, and else goes by his buttons as well.
# Entry: the rider. Exit: 0 to 2.
.section .text.RiderStruggleCount, "ax", @progbits
.globl RiderStruggleCount
RiderStruggleCount:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    lbu $t6, 0x4($a0)
    move $v1, $zero
    beq $t6, $zero, 1f
     nop
    sw $zero, 0x18($sp)
    jal RandomDraw
     sw $a0, 0x20($sp)
    lw $v1, 0x18($sp)
    lw $a0, 0x20($sp)
    andi $t7, $v0, 0x3
    bne $t7, $zero, 1f
     nop
    b 3f
     li $v0, 0x1
1:
    lw $t9, 0x8C($a0)
    lw $t8, 0x84($a0)
    nor $t0, $t9, $zero
    lui $at, 0xF                         # 0x000F0000
    and $v0, $t8, $t0
    and $t1, $v0, $at
    beq $t1, $zero, 2f
     andi $t2, $v0, 0xC000
    li $v1, 0x1
2:
    beq $t2, $zero, 3f
     move $v0, $v1
    addiu $v1, $v1, 0x1
    move $v0, $v1
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop
