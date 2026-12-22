# The plain tricks: one flip, one spin, and the two together, each way round.
# Each is a state of state: the rider flies on while state_timer runs from 0 to a
# quarter turn, and landing before it is nearly there is a fall.

.set noreorder
.set noat
.set nomacro

# @routine 8008F568 TrickFlip
# WHAT IT DOES: A jump with one flip.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x20 a
#   frame. Grabs work meanwhile.
# Entry: the rider. Exit: nothing.
.section .text.TrickFlip, "ax", @progbits
.globl TrickFlip
TrickFlip:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    lw $t5, 0x7C($s0)
    sll $t3, $v0, 12
    bgez $t3, 3f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
3:
    addiu $v1, $t5, 0x20
    slti $at, $v1, 0x401
    sh $t4, 0x6C($s0)
    bne $at, $zero, 4f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
4:
    lw $t8, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t9, $t8, 0x2
    beq $at, $zero, 5f
     sw $t9, 0x2FC($s0)
    lb $t2, 0x14($s0)
    ori $t1, $t9, 0x800
    bne $t2, $zero, 5f
     sw $t1, 0x2FC($s0)
    lui $t3, %hi(frame_counter)
    lh $t3, %lo(frame_counter)($t3)
    lui $a0, %hi(TrickGlintsInit)
    andi $t4, $t3, 0x1
    beq $t4, $zero, 5f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008F6C8 TrickFlipReversed
# WHAT IT DOES: A jump with one flip the other way.
# HOW: As TrickFlip, with the pitch negative.
# Entry: the rider. Exit: nothing.
.section .text.TrickFlipReversed, "ax", @progbits
.globl TrickFlipReversed
TrickFlipReversed:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    subu $at, $zero, $v0
    lw $t5, 0x7C($s0)
    sll $t3, $at, 12
    bgez $t3, 3f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
3:
    addiu $v1, $t5, 0x20
    slti $at, $v1, 0x401
    sh $t4, 0x6C($s0)
    bne $at, $zero, 4f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
4:
    lw $t8, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t9, $t8, 0x2
    beq $at, $zero, 5f
     sw $t9, 0x2FC($s0)
    lb $t2, 0x14($s0)
    ori $t1, $t9, 0x800
    bne $t2, $zero, 5f
     sw $t1, 0x2FC($s0)
    lui $t3, %hi(frame_counter)
    lh $t3, %lo(frame_counter)($t3)
    lui $a0, %hi(TrickGlintsInit)
    andi $t4, $t3, 0x1
    beq $t4, $zero, 5f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008F82C TrickSpin
# WHAT IT DOES: A jump with one spin.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x1E a
#   frame, mirrored for a rider that rides switched. Grabs work meanwhile.
# Entry: the rider. Exit: nothing.
.section .text.TrickSpin, "ax", @progbits
.globl TrickSpin
TrickSpin:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lw $t3, 0x2FC($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    andi $t4, $t3, 0x400
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    beq $t4, $zero, 4f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t5, $v0, 12
    bgez $t5, 3f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
3:
    b 6f
     sh $t6, 0x6E($s0)
4:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t7, $at, 12
    bgez $t7, 5f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
5:
    sh $t8, 0x6E($s0)
6:
    lw $t9, 0x7C($s0)
    nop
    addiu $v0, $t9, 0x1E
    slti $at, $v0, 0x401
    bne $at, $zero, 7f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
7:
    lw $t2, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t3, $t2, 0x2
    beq $at, $zero, 8f
     sw $t3, 0x2FC($s0)
    lb $t6, 0x14($s0)
    ori $t5, $t3, 0x800
    bne $t6, $zero, 8f
     sw $t5, 0x2FC($s0)
    lui $t7, %hi(frame_counter)
    lh $t7, %lo(frame_counter)($t7)
    lui $a0, %hi(TrickGlintsInit)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 8f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008F9CC TrickSpinReversed
# WHAT IT DOES: A jump with one spin the other way.
# HOW: As TrickSpin, with the yaw turned about and one unit slower.
# Entry: the rider. Exit: nothing.
.section .text.TrickSpinReversed, "ax", @progbits
.globl TrickSpinReversed
TrickSpinReversed:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lw $t3, 0x2FC($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    andi $t4, $t3, 0x400
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    beq $t4, $zero, 4f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t5, $at, 12
    bgez $t5, 3f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
3:
    b 6f
     sh $t6, 0x6E($s0)
4:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t7, $v0, 12
    bgez $t7, 5f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
5:
    sh $t8, 0x6E($s0)
6:
    lw $t9, 0x7C($s0)
    nop
    addiu $v0, $t9, 0x1D
    slti $at, $v0, 0x401
    bne $at, $zero, 7f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
7:
    lw $t2, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t3, $t2, 0x2
    beq $at, $zero, 8f
     sw $t3, 0x2FC($s0)
    lb $t6, 0x14($s0)
    ori $t5, $t3, 0x800
    bne $t6, $zero, 8f
     sw $t5, 0x2FC($s0)
    lui $t7, %hi(frame_counter)
    lh $t7, %lo(frame_counter)($t7)
    lui $a0, %hi(TrickGlintsInit)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 8f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008FB6C TrickFlipSpin
# WHAT IT DOES: A jump with a flip and a spin together.
# HOW: Pitch as TrickFlip and yaw as TrickSpin from one quarter sine, 0x1A a
#   frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickFlipSpin, "ax", @progbits
.globl TrickFlipSpin
TrickFlipSpin:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    lw $t5, 0x2FC($s0)
    sll $t3, $v0, 12
    bgez $t3, 3f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
3:
    andi $t6, $t5, 0x400
    beq $t6, $zero, 5f
     sh $t4, 0x6C($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t7, $v0, 12
    bgez $t7, 4f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
4:
    b 7f
     sh $t8, 0x6E($s0)
5:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t9, $at, 12
    bgez $t9, 6f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
6:
    sh $t0, 0x6E($s0)
7:
    lw $t1, 0x7C($s0)
    nop
    addiu $v0, $t1, 0x1A
    slti $at, $v0, 0x401
    bne $at, $zero, 8f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
8:
    lw $t4, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 9f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 9f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(TrickGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 9f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008FD2C TrickFlipSpinReversed
# WHAT IT DOES: A jump with a flip and a spin the other way.
# HOW: Pitch as TrickFlip and yaw as TrickSpinReversed, 0x1A a frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickFlipSpinReversed, "ax", @progbits
.globl TrickFlipSpinReversed
TrickFlipSpinReversed:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    lw $t5, 0x2FC($s0)
    sll $t3, $v0, 12
    bgez $t3, 3f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
3:
    andi $t6, $t5, 0x400
    beq $t6, $zero, 5f
     sh $t4, 0x6C($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t7, $at, 12
    bgez $t7, 4f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
4:
    b 7f
     sh $t8, 0x6E($s0)
5:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t9, $v0, 12
    bgez $t9, 6f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
6:
    sh $t0, 0x6E($s0)
7:
    lw $t1, 0x7C($s0)
    nop
    addiu $v0, $t1, 0x1A
    slti $at, $v0, 0x401
    bne $at, $zero, 8f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
8:
    lw $t4, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 9f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 9f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(TrickGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 9f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008FEEC TrickFlipReversedSpin
# WHAT IT DOES: A jump with a flip the other way and a spin.
# HOW: Pitch as TrickFlipReversed and yaw as TrickSpin, 0x1A a frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickFlipReversedSpin, "ax", @progbits
.globl TrickFlipReversedSpin
TrickFlipReversedSpin:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    subu $at, $zero, $v0
    lw $t5, 0x2FC($s0)
    sll $t3, $at, 12
    bgez $t3, 3f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
3:
    andi $t6, $t5, 0x400
    beq $t6, $zero, 5f
     sh $t4, 0x6C($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t7, $v0, 12
    bgez $t7, 4f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
4:
    b 7f
     sh $t8, 0x6E($s0)
5:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t9, $at, 12
    bgez $t9, 6f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
6:
    sh $t0, 0x6E($s0)
7:
    lw $t1, 0x7C($s0)
    nop
    addiu $v0, $t1, 0x1A
    slti $at, $v0, 0x401
    bne $at, $zero, 8f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
8:
    lw $t4, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 9f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 9f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(TrickGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 9f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800900B0 TrickFlipReversedSpinReversed
# WHAT IT DOES: A jump with both a flip and a spin the other way.
# HOW: Pitch as TrickFlipReversed and yaw as TrickSpinReversed, 0x1A a frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickFlipReversedSpinReversed, "ax", @progbits
.globl TrickFlipReversedSpinReversed
TrickFlipReversedSpinReversed:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
1:
    lh $t1, 0x308($s0)
    nop
    bne $t1, $zero, 2f
     nop
    jal RiderMotionOnce
     move $a0, $s0
2:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lw $t3, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t4, $t2, $t3
    sw $t4, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t7, $t5, $t6
    addu $t9, $t8, $v0
    addu $t2, $t0, $t1
    sw $t7, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    subu $at, $zero, $v0
    lw $t5, 0x2FC($s0)
    sll $t3, $at, 12
    bgez $t3, 3f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
3:
    andi $t6, $t5, 0x400
    beq $t6, $zero, 5f
     sh $t4, 0x6C($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t7, $at, 12
    bgez $t7, 4f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
4:
    b 7f
     sh $t8, 0x6E($s0)
5:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t9, $v0, 12
    bgez $t9, 6f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
6:
    sh $t0, 0x6E($s0)
7:
    lw $t1, 0x7C($s0)
    nop
    addiu $v0, $t1, 0x1A
    slti $at, $v0, 0x401
    bne $at, $zero, 8f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
8:
    lw $t4, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 9f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 9f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(TrickGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 9f
     addiu $a0, $a0, %lo(TrickGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
