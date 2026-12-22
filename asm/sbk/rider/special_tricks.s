# The special tricks: more turns, with grabs of their own. Each is a state of
# state that runs until the rider lands; landing while it is still busy is
# a fall.

.set noreorder
.set noat
.set nomacro

# @routine 80090274 TrickDoubleSpinGrabRightDown
# WHAT IT DOES: A special trick: two spins with a grab right, then one down.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
#   frame, mirrored for a rider that rides switched. state_part counts frames and starts
#   the grabs by itself.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleSpinGrabRightDown, "ax", @progbits
.globl TrickDoubleSpinGrabRightDown
TrickDoubleSpinGrabRightDown:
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
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 13
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 13
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lh $t0, 0x304($s0)
    lw $t8, 0x7C($s0)
    addiu $t1, $t0, 0x1
    sh $t1, 0x304($s0)
    lh $v0, 0x304($s0)
    li $at, 0x8
    addiu $t9, $t8, 0x16
    bne $v0, $at, 6f
     sw $t9, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0xF
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1B
    lh $v0, 0x304($s0)
    nop
7:
    li $at, 0x1E
    bne $v0, $at, 8f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1C
8:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 9f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
9:
    lw $t3, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t4, $t3, 0x2
    beq $at, $zero, 10f
     sw $t4, 0x2FC($s0)
    lb $t7, 0x14($s0)
    ori $t6, $t4, 0x800
    bne $t7, $zero, 10f
     sw $t6, 0x2FC($s0)
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lui $a0, %hi(SecondGlintsInit)
    andi $t9, $t8, 0x1
    beq $t9, $zero, 10f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
10:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80090470 TrickDoubleFlip
# WHAT IT DOES: A special trick: two flips.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x14 a
#   frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleFlip, "ax", @progbits
.globl TrickDoubleFlip
TrickDoubleFlip:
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
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    lw $t4, 0x7C($s0)
    sll $t2, $v0, 13
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    addiu $v1, $t4, 0x14
    slti $at, $v1, 0x401
    sh $t3, 0x6C($s0)
    bne $at, $zero, 3f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
3:
    lw $t7, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t8, $t7, 0x2
    beq $at, $zero, 4f
     sw $t8, 0x2FC($s0)
    lb $t1, 0x14($s0)
    ori $t0, $t8, 0x800
    bne $t1, $zero, 4f
     sw $t0, 0x2FC($s0)
    lui $t2, %hi(frame_counter)
    lh $t2, %lo(frame_counter)($t2)
    lui $a0, %hi(SecondGlintsInit)
    andi $t3, $t2, 0x1
    beq $t3, $zero, 4f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800905BC TrickDoubleRoll
# WHAT IT DOES: A special trick: two rolls.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x14 a
#   frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleRoll, "ax", @progbits
.globl TrickDoubleRoll
TrickDoubleRoll:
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
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    lw $t4, 0x7C($s0)
    sll $t2, $v0, 13
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    addiu $v1, $t4, 0x14
    slti $at, $v1, 0x401
    sh $t3, 0x70($s0)
    bne $at, $zero, 3f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
3:
    lw $t7, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t8, $t7, 0x2
    beq $at, $zero, 4f
     sw $t8, 0x2FC($s0)
    lb $t1, 0x14($s0)
    ori $t0, $t8, 0x800
    bne $t1, $zero, 4f
     sw $t0, 0x2FC($s0)
    lui $t2, %hi(frame_counter)
    lh $t2, %lo(frame_counter)($t2)
    lui $a0, %hi(SecondGlintsInit)
    andi $t3, $t2, 0x1
    beq $t3, $zero, 4f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80090708 TrickQuadSpinLyingBack
# WHAT IT DOES: A special trick: four spins, lying back.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x14 a
#   frame. state_part counts frames: the first eight tip the rider over by 0x80 each, and
#   from the 35th on it comes up again by 0x40 each.
# Entry: the rider. Exit: nothing.
.section .text.TrickQuadSpinLyingBack, "ax", @progbits
.globl TrickQuadSpinLyingBack
TrickQuadSpinLyingBack:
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
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lh $v1, 0x304($s0)
    addiu $a0, $s0, 0x40
    slti $at, $v1, 0x8
    beq $at, $zero, 2f
     subu $t1, $zero, $v1
    sll $t2, $t1, 7
    sh $t2, 0x2EA($s0)
2:
    slti $at, $v1, 0x23
    bne $at, $zero, 3f
     subu $t3, $zero, $v1
    subu $t4, $zero, $t3
    sll $t5, $t4, 6
    addiu $t6, $t5, -0xC80
    sh $t6, 0x2EA($s0)
3:
    slti $at, $v1, 0x32
    beq $at, $zero, 4f
     addiu $t7, $v1, 0x1
    sh $t7, 0x304($s0)
4:
    lw $t8, 0x44($s0)
    lw $t9, 0x264($s0)
    move $a1, $s0
    subu $t0, $t8, $t9
    jal RiderLimitSpeed
     sw $t0, 0x44($s0)
    lw $v0, 0x44($s0)
    lw $t1, 0x1C($s0)
    lw $t2, 0x40($s0)
    lw $t4, 0x20($s0)
    lw $t6, 0x24($s0)
    lw $t7, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t3, $t1, $t2
    addu $t5, $t4, $v0
    addu $t8, $t6, $t7
    sw $t3, 0x1C($s0)
    sw $t5, 0x20($s0)
    sw $t8, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    lw $t1, 0x7C($s0)
    sll $t9, $v0, 14
    bgez $t9, 5f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
5:
    addiu $v1, $t1, 0x14
    slti $at, $v1, 0x401
    sh $t0, 0x6E($s0)
    bne $at, $zero, 6f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
6:
    lw $t4, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 7f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 7f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(SecondGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 7f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
7:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80090898 TrickPoseEarlier
# WHAT IT DOES: A special trick: a pose held in the air, without turning.
# HOW: Plays animation 0x28 once; landing before it has played out is a fall.
# Entry: the rider. Exit: nothing.
.section .text.TrickPoseEarlier, "ax", @progbits
.globl TrickPoseEarlier
TrickPoseEarlier:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x28
    lw $t7, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x304($s0)
1:
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    move $a0, $s0
    jal RiderMotionOnce
     sw $v0, 0x74($s0)
    bne $v0, $zero, 3f
     lw $ra, 0x1C($sp)
    lw $t0, 0x2FC($s0)
    lb $t2, 0x14($s0)
    ori $t1, $t0, 0x800
    bne $t2, $zero, 2f
     sw $t1, 0x2FC($s0)
    lui $t3, %hi(frame_counter)
    lh $t3, %lo(frame_counter)($t3)
    lui $a0, %hi(SecondGlintsInit)
    andi $t4, $t3, 0x1
    beq $t4, $zero, 2f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
2:
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80090998 TrickTripleFlipOneSpin
# WHAT IT DOES: A special trick: three flips the other way with one slow spin.
# HOW: The pitch follows a quarter sine, 0x11 a frame. The yaw grows evenly, by 0x80
#   a frame to one turn in state_part, mirrored for a rider that rides switched.
# Entry: the rider. Exit: nothing.
.section .text.TrickTripleFlipOneSpin, "ax", @progbits
.globl TrickTripleFlipOneSpin
TrickTripleFlipOneSpin:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x23
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    subu $at, $zero, $v0
    sll $t2, $at, 2
    subu $t2, $t2, $at
    lw $t4, 0x2FC($s0)
    sll $t2, $t2, 12
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    andi $t5, $t4, 0x400
    beq $t5, $zero, 3f
     sh $t3, 0x6C($s0)
    lh $v0, 0x304($s0)
    nop
    subu $t6, $zero, $v0
    b 4f
     sh $t6, 0x6E($s0)
3:
    lh $v0, 0x304($s0)
    nop
    sh $v0, 0x6E($s0)
4:
    li $at, 0x1000
    beq $v0, $at, 5f
     addiu $t7, $v0, 0x80
    sh $t7, 0x304($s0)
5:
    lw $t8, 0x7C($s0)
    nop
    addiu $v0, $t8, 0x11
    slti $at, $v0, 0x401
    bne $at, $zero, 6f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
6:
    lw $t1, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t2, $t1, 0x2
    beq $at, $zero, 7f
     sw $t2, 0x2FC($s0)
    lb $t5, 0x14($s0)
    ori $t4, $t2, 0x800
    bne $t5, $zero, 7f
     sw $t4, 0x2FC($s0)
    lui $t6, %hi(frame_counter)
    lh $t6, %lo(frame_counter)($t6)
    lui $a0, %hi(SecondGlintsInit)
    andi $t7, $t6, 0x1
    beq $t7, $zero, 7f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
7:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80090B30 TrickQuadSpinOneFlip
# WHAT IT DOES: A special trick: four spins in one even flip.
# HOW: The yaw follows a quarter sine, 0x15 a frame, mirrored for a rider that rides
#   switched; the pitch is state_timer itself times four.
# Entry: the rider. Exit: nothing.
.section .text.TrickQuadSpinOneFlip, "ax", @progbits
.globl TrickQuadSpinOneFlip
TrickQuadSpinOneFlip:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x302($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x23
    lh $t7, 0x302($s0)
    lw $t9, 0x2FC($s0)
    addiu $t8, $t7, 0x1
    ori $t0, $t9, 0x200
    sh $t8, 0x302($s0)
    sw $t0, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $v0, 0x44($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $v1, 0x7C($s0)
    lw $t3, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    sll $t2, $v1, 2
    andi $t4, $t3, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    sh $t2, 0x6C($s0)
    beq $t4, $zero, 3f
     sw $v0, 0x74($s0)
    sll $a0, $v1, 16
    sra $t5, $a0, 16
    jal Sine
     move $a0, $t5
    subu $at, $zero, $v0
    sll $t6, $at, 14
    bgez $t6, 2f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
2:
    b 5f
     sh $t7, 0x6E($s0)
3:
    sll $a0, $v1, 16
    sra $t8, $a0, 16
    jal Sine
     move $a0, $t8
    sll $t9, $v0, 14
    bgez $t9, 4f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
4:
    sh $t0, 0x6E($s0)
5:
    lw $t1, 0x7C($s0)
    nop
    addiu $v1, $t1, 0x15
    slti $at, $v1, 0x401
    bne $at, $zero, 6f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
6:
    lw $t4, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 7f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 7f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(SecondGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 7f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
7:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80090CD0 TrickDoubleSpinGrabLeftUp
# WHAT IT DOES: A special trick: two spins with a grab left, then one up.
# HOW: As TrickDoubleSpinGrabRightDown, with the other grabs.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleSpinGrabLeftUp, "ax", @progbits
.globl TrickDoubleSpinGrabLeftUp
TrickDoubleSpinGrabLeftUp:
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
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x17
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 13
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 13
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lh $t0, 0x304($s0)
    lw $t8, 0x7C($s0)
    addiu $t1, $t0, 0x1
    sh $t1, 0x304($s0)
    lh $v0, 0x304($s0)
    li $at, 0x8
    addiu $t9, $t8, 0x16
    bne $v0, $at, 6f
     sw $t9, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x18
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0xF
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x19
    lh $v0, 0x304($s0)
    nop
7:
    li $at, 0x1E
    bne $v0, $at, 8f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1A
8:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 9f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
9:
    lw $t3, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t4, $t3, 0x2
    beq $at, $zero, 10f
     sw $t4, 0x2FC($s0)
    lb $t7, 0x14($s0)
    ori $t6, $t4, 0x800
    bne $t7, $zero, 10f
     sw $t6, 0x2FC($s0)
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lui $a0, %hi(SecondGlintsInit)
    andi $t9, $t8, 0x1
    beq $t9, $zero, 10f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
10:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80090ECC TrickDoubleFlipSwingOut
# WHAT IT DOES: A special trick: two flips while the board swings out and back.
# HOW: The pitch follows a quarter sine to two turns, 0x14 a frame. The yaw follows
#   the same value to one turn and then back to nothing, mirrored for a rider that
#   rides switched.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleFlipSwingOut, "ax", @progbits
.globl TrickDoubleFlipSwingOut
TrickDoubleFlipSwingOut:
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
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    sll $t2, $v0, 13
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    sh $t3, 0x304($s0)
    lh $v1, 0x304($s0)
    li $t4, 0x2000
    slti $at, $v1, 0x1001
    bne $at, $zero, 3f
     subu $t5, $t4, $v1
    b 4f
     sh $t5, 0x6E($s0)
3:
    sh $v1, 0x6E($s0)
4:
    lw $t6, 0x2FC($s0)
    nop
    andi $t7, $t6, 0x400
    beq $t7, $zero, 5f
     nop
    lh $t8, 0x6E($s0)
    nop
    subu $t9, $zero, $t8
    sh $t9, 0x6E($s0)
5:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    lw $t2, 0x7C($s0)
    sll $t0, $v0, 13
    bgez $t0, 6f
     sra $t1, $t0, 12
    addiu $at, $t0, 0xFFF
    sra $t1, $at, 12
6:
    addiu $v1, $t2, 0x14
    slti $at, $v1, 0x401
    sh $t1, 0x6C($s0)
    bne $at, $zero, 7f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
7:
    lw $t5, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t6, $t5, 0x2
    beq $at, $zero, 8f
     sw $t6, 0x2FC($s0)
    lb $t9, 0x14($s0)
    ori $t8, $t6, 0x800
    bne $t9, $zero, 8f
     sw $t8, 0x2FC($s0)
    lui $t0, %hi(frame_counter)
    lh $t0, %lo(frame_counter)($t0)
    lui $a0, %hi(SecondGlintsInit)
    andi $t1, $t0, 0x1
    beq $t1, $zero, 8f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009107C TrickFiveSpinsGrabDown
# WHAT IT DOES: A special trick: five spins with a long grab down.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x12 a
#   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
#   after 40.
# Entry: the rider. Exit: nothing.
.section .text.TrickFiveSpinsGrabDown, "ax", @progbits
.globl TrickFiveSpinsGrabDown
TrickFiveSpinsGrabDown:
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
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1B
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 2
    addu $t4, $t4, $at
    sll $t4, $t4, 12
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 2
    addu $t6, $t6, $v0
    sll $t6, $t6, 12
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lh $t0, 0x304($s0)
    lw $t8, 0x7C($s0)
    addiu $t1, $t0, 0x1
    sh $t1, 0x304($s0)
    lh $t2, 0x304($s0)
    li $at, 0x28
    addiu $t9, $t8, 0x12
    bne $t2, $at, 6f
     sw $t9, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1C
6:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 7f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
7:
    lw $t4, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 8f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 8f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(SecondGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 8f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80091250 TrickDoubleRollGrabRight
# WHAT IT DOES: A special trick: two rolls with a long grab right.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
#   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
#   after 30.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleRollGrabRight, "ax", @progbits
.globl TrickDoubleRollGrabRight
TrickDoubleRollGrabRight:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    sh $t6, 0x302($a0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($a0)
    jal GrabReset
     sw $zero, 0x7C($a0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    lw $t0, 0x2FC($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    andi $t1, $t0, 0x400
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    beq $t1, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t2, $at, 13
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    b 5f
     sh $t3, 0x70($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t4, $v0, 13
    bgez $t4, 4f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
4:
    sh $t5, 0x70($s0)
5:
    lh $t8, 0x304($s0)
    lw $t6, 0x7C($s0)
    addiu $t9, $t8, 0x1
    sh $t9, 0x304($s0)
    lh $t0, 0x304($s0)
    li $at, 0x1E
    addiu $t7, $t6, 0x16
    bne $t0, $at, 6f
     sw $t7, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
6:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 7f
     nop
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
    lui $a0, %hi(SecondGlintsInit)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 8f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80091400 TrickTripleSpinGrabRight
# WHAT IT DOES: A special trick: three spins with a long grab right.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x15 a
#   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
#   after 30.
# Entry: the rider. Exit: nothing.
.section .text.TrickTripleSpinGrabRight, "ax", @progbits
.globl TrickTripleSpinGrabRight
TrickTripleSpinGrabRight:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    sh $t6, 0x302($a0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($a0)
    jal GrabReset
     sw $zero, 0x7C($a0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    lw $t0, 0x2FC($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    andi $t1, $t0, 0x400
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    beq $t1, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t2, $at, 2
    subu $t2, $t2, $at
    sll $t2, $t2, 12
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    b 5f
     sh $t3, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t4, $v0, 2
    subu $t4, $t4, $v0
    sll $t4, $t4, 12
    bgez $t4, 4f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
4:
    sh $t5, 0x6E($s0)
5:
    lh $t8, 0x304($s0)
    lw $t6, 0x7C($s0)
    addiu $t9, $t8, 0x1
    sh $t9, 0x304($s0)
    lh $t0, 0x304($s0)
    li $at, 0x1E
    addiu $t7, $t6, 0x15
    bne $t0, $at, 6f
     sw $t7, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
6:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 7f
     nop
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
    lui $a0, %hi(SecondGlintsInit)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 8f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800915C0 TrickDoubleSpinGrabUpRight
# WHAT IT DOES: A special trick: two spins with a grab up, then one right.
# HOW: As TrickDoubleSpinGrabRightDown, with the other grabs.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleSpinGrabUpRight, "ax", @progbits
.globl TrickDoubleSpinGrabUpRight
TrickDoubleSpinGrabUpRight:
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
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x19
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 13
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 13
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lh $t0, 0x304($s0)
    lw $t8, 0x7C($s0)
    addiu $t1, $t0, 0x1
    sh $t1, 0x304($s0)
    lh $v0, 0x304($s0)
    li $at, 0x8
    addiu $t9, $t8, 0x16
    bne $v0, $at, 6f
     sw $t9, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1A
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0xF
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    lh $v0, 0x304($s0)
    nop
7:
    li $at, 0x1E
    bne $v0, $at, 8f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
8:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 9f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
9:
    lw $t3, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t4, $t3, 0x2
    beq $at, $zero, 10f
     sw $t4, 0x2FC($s0)
    lb $t7, 0x14($s0)
    ori $t6, $t4, 0x800
    bne $t7, $zero, 10f
     sw $t6, 0x2FC($s0)
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lui $a0, %hi(SecondGlintsInit)
    andi $t9, $t8, 0x1
    beq $t9, $zero, 10f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
10:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800917BC TrickTripleRollOneSpin
# WHAT IT DOES: A special trick: three rolls in one even spin, with a long grab
#   right.
# HOW: The roll follows a quarter sine, 0x16 a frame, mirrored for a rider that rides
#   switched. state_part counts 45 frames: it lets go after 30 and shares one spin out
#   over all of them.
# Entry: the rider. Exit: nothing.
.section .text.TrickTripleRollOneSpin, "ax", @progbits
.globl TrickTripleRollOneSpin
TrickTripleRollOneSpin:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    sh $t6, 0x302($a0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($a0)
    jal GrabReset
     sw $zero, 0x7C($a0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    lw $t0, 0x2FC($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    andi $t1, $t0, 0x400
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    beq $t1, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t2, $v0, 2
    subu $t2, $t2, $v0
    sll $t2, $t2, 12
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    b 5f
     sh $t3, 0x70($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 2
    subu $t4, $t4, $at
    sll $t4, $t4, 12
    bgez $t4, 4f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
4:
    sh $t5, 0x70($s0)
5:
    lw $t6, 0x7C($s0)
    lh $v0, 0x304($s0)
    addiu $t7, $t6, 0x16
    slti $at, $v0, 0x2D
    beq $at, $zero, 6f
     sw $t7, 0x7C($s0)
    addiu $t8, $v0, 0x1
    sh $t8, 0x304($s0)
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0x1E
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
    lh $v0, 0x304($s0)
    nop
7:
    sll $t9, $v0, 12
    li $at, 0x2D
    div $zero, $t9, $at
    lw $v1, 0x7C($s0)
    nop
    slti $at, $v1, 0x401
    mflo $t0
    sh $t0, 0x6E($s0)
    bne $at, $zero, 8f
     nop
    li $v1, 0x400
    sw $v1, 0x7C($s0)
8:
    lw $t2, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t3, $t2, 0x2
    beq $at, $zero, 9f
     sw $t3, 0x2FC($s0)
    lb $t6, 0x14($s0)
    ori $t5, $t3, 0x800
    bne $t6, $zero, 9f
     sw $t5, 0x2FC($s0)
    lui $t7, %hi(frame_counter)
    lh $t7, %lo(frame_counter)($t7)
    lui $a0, %hi(SecondGlintsInit)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 9f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800919A4 TrickTripleFlip
# WHAT IT DOES: A special trick: three flips the other way.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x12 a
#   frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickTripleFlip, "ax", @progbits
.globl TrickTripleFlip
TrickTripleFlip:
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
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lh $a0, 0x7E($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    jal Sine
     sw $v0, 0x74($s0)
    subu $at, $zero, $v0
    sll $t2, $at, 2
    subu $t2, $t2, $at
    lw $t4, 0x7C($s0)
    sll $t2, $t2, 12
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    addiu $v1, $t4, 0x12
    slti $at, $v1, 0x401
    sh $t3, 0x6C($s0)
    bne $at, $zero, 3f
     sw $v1, 0x7C($s0)
    li $v1, 0x400
    sw $v1, 0x7C($s0)
3:
    lw $t7, 0x2FC($s0)
    slti $at, $v1, 0x3D0
    ori $t8, $t7, 0x2
    beq $at, $zero, 4f
     sw $t8, 0x2FC($s0)
    lb $t1, 0x14($s0)
    ori $t0, $t8, 0x800
    bne $t1, $zero, 4f
     sw $t0, 0x2FC($s0)
    lui $t2, %hi(frame_counter)
    lh $t2, %lo(frame_counter)($t2)
    lui $a0, %hi(SecondGlintsInit)
    andi $t3, $t2, 0x1
    beq $t3, $zero, 4f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80091AF8 TrickDoubleRollAsideGrabRight
# WHAT IT DOES: A special trick: two rolls, the board turned a quarter aside, with a
#   grab right.
# HOW: The roll follows a quarter sine, 0x16 a frame; state_turn swings the yaw to a
#   quarter turn after frame 9 and back after frame 30. All of it is mirrored for a
#   rider that rides switched.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleRollAsideGrabRight, "ax", @progbits
.globl TrickDoubleRollAsideGrabRight
TrickDoubleRollAsideGrabRight:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x23
    lw $t7, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x304($s0)
    sh $zero, 0x306($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    lw $t0, 0x2FC($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    andi $t1, $t0, 0x400
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    beq $t1, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t2, $at, 13
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    b 5f
     sh $t3, 0x70($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t4, $v0, 13
    bgez $t4, 4f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
4:
    sh $t5, 0x70($s0)
5:
    lh $t8, 0x304($s0)
    lw $t6, 0x7C($s0)
    addiu $t9, $t8, 0x1
    sh $t9, 0x304($s0)
    lh $v0, 0x304($s0)
    li $at, 0xC
    addiu $t7, $t6, 0x16
    bne $v0, $at, 6f
     sw $t7, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0x1E
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
    lh $v0, 0x304($s0)
    nop
7:
    slti $at, $v0, 0x9
    bne $at, $zero, 8f
     slti $at, $v0, 0x14
    beq $at, $zero, 8f
     nop
    lh $v1, 0x306($s0)
    li $at, -0x400
    beq $v1, $at, 8f
     addiu $t0, $v1, -0x80
    lh $v0, 0x304($s0)
    sh $t0, 0x306($s0)
8:
    lh $v1, 0x306($s0)
    slti $at, $v0, 0x1F
    bne $at, $zero, 9f
     nop
    beq $v1, $zero, 9f
     addiu $t1, $v1, 0x80
    sh $t1, 0x306($s0)
    lh $v1, 0x306($s0)
    nop
9:
    lw $t2, 0x2FC($s0)
    subu $t4, $zero, $v1
    andi $t3, $t2, 0x400
    beq $t3, $zero, 10f
     nop
    b 11f
     sh $t4, 0x6E($s0)
10:
    sh $v1, 0x6E($s0)
11:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 12f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
12:
    lw $t6, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t7, $t6, 0x2
    beq $at, $zero, 13f
     sw $t7, 0x2FC($s0)
    lb $t0, 0x14($s0)
    ori $t9, $t7, 0x800
    bne $t0, $zero, 13f
     sw $t9, 0x2FC($s0)
    lui $t1, %hi(frame_counter)
    lh $t1, %lo(frame_counter)($t1)
    lui $a0, %hi(SecondGlintsInit)
    andi $t2, $t1, 0x1
    beq $t2, $zero, 13f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
13:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80091D40 TrickDoubleSpinGrabUpLeft
# WHAT IT DOES: A special trick: two spins with a grab up, then one left.
# HOW: As TrickDoubleSpinGrabRightDown, with the other grabs.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleSpinGrabUpLeft, "ax", @progbits
.globl TrickDoubleSpinGrabUpLeft
TrickDoubleSpinGrabUpLeft:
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
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x19
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 13
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 13
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lh $t0, 0x304($s0)
    lw $t8, 0x7C($s0)
    addiu $t1, $t0, 0x1
    sh $t1, 0x304($s0)
    lh $v0, 0x304($s0)
    li $at, 0x8
    addiu $t9, $t8, 0x16
    bne $v0, $at, 6f
     sw $t9, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1A
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0xF
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x17
    lh $v0, 0x304($s0)
    nop
7:
    li $at, 0x1E
    bne $v0, $at, 8f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x18
8:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 9f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
9:
    lw $t3, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t4, $t3, 0x2
    beq $at, $zero, 10f
     sw $t4, 0x2FC($s0)
    lb $t7, 0x14($s0)
    ori $t6, $t4, 0x800
    bne $t7, $zero, 10f
     sw $t6, 0x2FC($s0)
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lui $a0, %hi(SecondGlintsInit)
    andi $t9, $t8, 0x1
    beq $t9, $zero, 10f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
10:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80091F3C TrickTripleRollAsideGrabRight
# WHAT IT DOES: A special trick: three rolls, the board turned a quarter aside, with
#   a grab right.
# HOW: As TrickDoubleRollAsideGrabRight, with roll and yaw turned about, one roll more, and 0x14 a
#   frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickTripleRollAsideGrabRight, "ax", @progbits
.globl TrickTripleRollAsideGrabRight
TrickTripleRollAsideGrabRight:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x23
    lw $t7, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x304($s0)
    sh $zero, 0x306($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    lw $t0, 0x2FC($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    andi $t1, $t0, 0x400
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    beq $t1, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t2, $v0, 2
    subu $t2, $t2, $v0
    sll $t2, $t2, 12
    bgez $t2, 2f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
2:
    b 5f
     sh $t3, 0x70($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 2
    subu $t4, $t4, $at
    sll $t4, $t4, 12
    bgez $t4, 4f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
4:
    sh $t5, 0x70($s0)
5:
    lh $t8, 0x304($s0)
    lw $t6, 0x7C($s0)
    addiu $t9, $t8, 0x1
    sh $t9, 0x304($s0)
    lh $v0, 0x304($s0)
    li $at, 0xC
    addiu $t7, $t6, 0x14
    bne $v0, $at, 6f
     sw $t7, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0x1E
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
    lh $v0, 0x304($s0)
    nop
7:
    slti $at, $v0, 0x9
    bne $at, $zero, 8f
     slti $at, $v0, 0x14
    beq $at, $zero, 8f
     nop
    lh $v1, 0x306($s0)
    li $at, 0x400
    beq $v1, $at, 8f
     addiu $t0, $v1, 0x80
    lh $v0, 0x304($s0)
    sh $t0, 0x306($s0)
8:
    lh $v1, 0x306($s0)
    slti $at, $v0, 0x1F
    bne $at, $zero, 9f
     nop
    beq $v1, $zero, 9f
     addiu $t1, $v1, -0x80
    sh $t1, 0x306($s0)
    lh $v1, 0x306($s0)
    nop
9:
    lw $t2, 0x2FC($s0)
    subu $t4, $zero, $v1
    andi $t3, $t2, 0x400
    beq $t3, $zero, 10f
     nop
    b 11f
     sh $t4, 0x6E($s0)
10:
    sh $v1, 0x6E($s0)
11:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 12f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
12:
    lw $t6, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t7, $t6, 0x2
    beq $at, $zero, 13f
     sw $t7, 0x2FC($s0)
    lb $t0, 0x14($s0)
    ori $t9, $t7, 0x800
    bne $t0, $zero, 13f
     sw $t9, 0x2FC($s0)
    lui $t1, %hi(frame_counter)
    lh $t1, %lo(frame_counter)($t1)
    lui $a0, %hi(SecondGlintsInit)
    andi $t2, $t1, 0x1
    beq $t2, $zero, 13f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
13:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80092194 TrickTripleSpinGrabDown
# WHAT IT DOES: A special trick: three spins with a long grab down.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
#   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
#   after 30.
# Entry: the rider. Exit: nothing.
.section .text.TrickTripleSpinGrabDown, "ax", @progbits
.globl TrickTripleSpinGrabDown
TrickTripleSpinGrabDown:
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
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1B
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 2
    subu $t4, $t4, $at
    sll $t4, $t4, 12
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 2
    subu $t6, $t6, $v0
    sll $t6, $t6, 12
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lh $t0, 0x304($s0)
    lw $t8, 0x7C($s0)
    addiu $t1, $t0, 0x1
    sh $t1, 0x304($s0)
    lh $t2, 0x304($s0)
    li $at, 0x1E
    addiu $t9, $t8, 0x16
    bne $t2, $at, 6f
     sw $t9, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1C
6:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 7f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
7:
    lw $t4, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t5, $t4, 0x2
    beq $at, $zero, 8f
     sw $t5, 0x2FC($s0)
    lb $t8, 0x14($s0)
    ori $t7, $t5, 0x800
    bne $t8, $zero, 8f
     sw $t7, 0x2FC($s0)
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $a0, %hi(SecondGlintsInit)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 8f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80092368 TrickPoseTucked
# WHAT IT DOES: A special trick: a pose held in the air, without turning.
# HOW: Plays animation 0x23 once; landing before it has played out is a fall.
# Entry: the rider. Exit: nothing.
.section .text.TrickPoseTucked, "ax", @progbits
.globl TrickPoseTucked
TrickPoseTucked:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x23
    lw $t7, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x304($s0)
1:
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    move $a0, $s0
    jal RiderMotionOnce
     sw $v0, 0x74($s0)
    bne $v0, $zero, 3f
     lw $ra, 0x1C($sp)
    lw $t0, 0x2FC($s0)
    lb $t2, 0x14($s0)
    ori $t1, $t0, 0x800
    bne $t2, $zero, 2f
     sw $t1, 0x2FC($s0)
    lui $t3, %hi(frame_counter)
    lh $t3, %lo(frame_counter)($t3)
    lui $a0, %hi(SecondGlintsInit)
    andi $t4, $t3, 0x1
    beq $t4, $zero, 2f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
2:
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80092468 TrickSpinAndHalfGrabUpDown
# WHAT IT DOES: A special trick: one spin and a half with a grab up, then one down.
# HOW: As TrickDoubleSpinGrabRightDown, with the other grabs and less turning, so the rider ends
#   facing back.
# Entry: the rider. Exit: nothing.
.section .text.TrickSpinAndHalfGrabUpDown, "ax", @progbits
.globl TrickSpinAndHalfGrabUpDown
TrickSpinAndHalfGrabUpDown:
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
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x19
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 2
    subu $t4, $t4, $at
    sll $t4, $t4, 11
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 2
    subu $t6, $t6, $v0
    sll $t6, $t6, 11
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lh $t0, 0x304($s0)
    lw $t8, 0x7C($s0)
    addiu $t1, $t0, 0x1
    sh $t1, 0x304($s0)
    lh $v0, 0x304($s0)
    li $at, 0x8
    addiu $t9, $t8, 0x16
    bne $v0, $at, 6f
     sw $t9, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1A
    lh $v0, 0x304($s0)
    nop
6:
    li $at, 0xF
    bne $v0, $at, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1B
    lh $v0, 0x304($s0)
    nop
7:
    li $at, 0x1E
    bne $v0, $at, 8f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1C
8:
    lw $v0, 0x7C($s0)
    nop
    slti $at, $v0, 0x401
    bne $at, $zero, 9f
     nop
    li $v0, 0x400
    sw $v0, 0x7C($s0)
9:
    lw $t3, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t4, $t3, 0x2
    beq $at, $zero, 10f
     sw $t4, 0x2FC($s0)
    lb $t7, 0x14($s0)
    ori $t6, $t4, 0x800
    bne $t7, $zero, 10f
     sw $t6, 0x2FC($s0)
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lui $a0, %hi(SecondGlintsInit)
    andi $t9, $t8, 0x1
    beq $t9, $zero, 10f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
10:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80092674 TrickPoseLater
# WHAT IT DOES: A special trick: a pose held in the air, without turning.
# HOW: Plays animation 0x28 once; landing before it has played out is a fall. The
#   same code as TrickPoseEarlier, for another trick number.
# Entry: the rider. Exit: nothing.
.section .text.TrickPoseLater, "ax", @progbits
.globl TrickPoseLater
TrickPoseLater:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x28
    lw $t7, 0x2FC($s0)
    sw $zero, 0x7C($s0)
    ori $t8, $t7, 0x200
    sw $t8, 0x2FC($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x304($s0)
1:
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t2, 0x1C($s0)
    lw $t3, 0x40($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    addu $t4, $t2, $t3
    addu $t6, $t5, $v0
    addu $t9, $t7, $t8
    sw $t4, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    move $a0, $s0
    jal RiderMotionOnce
     sw $v0, 0x74($s0)
    bne $v0, $zero, 3f
     lw $ra, 0x1C($sp)
    lw $t0, 0x2FC($s0)
    lb $t2, 0x14($s0)
    ori $t1, $t0, 0x800
    bne $t2, $zero, 2f
     sw $t1, 0x2FC($s0)
    lui $t3, %hi(frame_counter)
    lh $t3, %lo(frame_counter)($t3)
    lui $a0, %hi(SecondGlintsInit)
    andi $t4, $t3, 0x1
    beq $t4, $zero, 2f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
2:
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80092774 TrickFlipThenDoubleSpin
# WHAT IT DOES: A special trick: a quick flip, then two spins with a flip back.
# HOW: state_part is the part. The first flips once, 0x33 a frame. The second spins on a
#   quarter sine, 0x20 a frame, mirrored for a rider that rides switched, while state_turn
#   turns the pitch back evenly by 0x80 a frame.
# Entry: the rider. Exit: nothing.
.section .text.TrickFlipThenDoubleSpin, "ax", @progbits
.globl TrickFlipThenDoubleSpin
TrickFlipThenDoubleSpin:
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
    sh $zero, 0x304($s0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lh $v1, 0x304($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $v1, $zero, 2f
     sw $v0, 0x74($s0)
    li $at, 0x1
    beq $v1, $at, 5f
     nop
    b 13f
     lw $t2, 0x2FC($s0)
2:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    lw $t4, 0x7C($s0)
    sll $t2, $v0, 12
    bgez $t2, 3f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
3:
    addiu $t5, $t4, 0x33
    slti $at, $t5, 0x401
    sh $t3, 0x6C($s0)
    bne $at, $zero, 4f
     sw $t5, 0x7C($s0)
    lh $t7, 0x304($s0)
    sw $zero, 0x7C($s0)
    addiu $t8, $t7, 0x1
    sh $t8, 0x304($s0)
    sh $zero, 0x306($s0)
4:
    lw $t9, 0x2FC($s0)
    lb $t1, 0x14($s0)
    ori $t0, $t9, 0x800
    bne $t1, $zero, 12f
     sw $t0, 0x2FC($s0)
    lui $t2, %hi(frame_counter)
    lh $t2, %lo(frame_counter)($t2)
    lui $a0, %hi(SecondGlintsInit)
    andi $t3, $t2, 0x1
    beq $t3, $zero, 12f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
    b 13f
     lw $t2, 0x2FC($s0)
5:
    lw $t4, 0x2FC($s0)
    nop
    andi $t5, $t4, 0x400
    beq $t5, $zero, 7f
     nop
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t6, $at, 13
    bgez $t6, 6f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
6:
    b 9f
     sh $t7, 0x6E($s0)
7:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t8, $v0, 13
    bgez $t8, 8f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
8:
    sh $t9, 0x6E($s0)
9:
    lw $t1, 0x7C($s0)
    lh $v0, 0x306($s0)
    addiu $t2, $t1, 0x20
    slti $at, $t2, 0x401
    subu $t0, $zero, $v0
    sh $t0, 0x6C($s0)
    bne $at, $zero, 10f
     sw $t2, 0x7C($s0)
    li $t4, 0x400
    lh $v0, 0x306($s0)
    sw $t4, 0x7C($s0)
10:
    li $at, 0x1000
    beq $v0, $at, 11f
     addiu $t5, $v0, 0x80
    sh $t5, 0x306($s0)
11:
    lw $t6, 0x7C($s0)
    nop
    slti $at, $t6, 0x3D0
    beq $at, $zero, 12f
     nop
    lw $t7, 0x2FC($s0)
    lb $t9, 0x14($s0)
    ori $t8, $t7, 0x800
    bne $t9, $zero, 12f
     sw $t8, 0x2FC($s0)
    lui $t0, %hi(frame_counter)
    lh $t0, %lo(frame_counter)($t0)
    lui $a0, %hi(SecondGlintsInit)
    andi $t1, $t0, 0x1
    beq $t1, $zero, 12f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
12:
    lw $t2, 0x2FC($s0)
13:
    nop
    ori $t3, $t2, 0x2
    sw $t3, 0x2FC($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800929E4 TrickDoubleSpin
# WHAT IT DOES: A special trick: two spins.
# HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
#   frame, mirrored for a rider that rides switched.
# Entry: the rider. Exit: nothing.
.section .text.TrickDoubleSpin, "ax", @progbits
.globl TrickDoubleSpin
TrickDoubleSpin:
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
    jal RiderMotionOnce
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x44($s0)
    lw $t2, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t3, $t1, $t2
    sw $t3, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    lw $t2, 0x2FC($s0)
    addu $t6, $t4, $t5
    addu $t8, $t7, $v0
    addu $t1, $t9, $t0
    andi $t3, $t2, 0x400
    sw $t6, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    beq $t3, $zero, 3f
     sw $v0, 0x74($s0)
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    subu $at, $zero, $v0
    sll $t4, $at, 13
    bgez $t4, 2f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
2:
    b 5f
     sh $t5, 0x6E($s0)
3:
    lh $a0, 0x7E($s0)
    jal Sine
     nop
    sll $t6, $v0, 13
    bgez $t6, 4f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
4:
    sh $t7, 0x6E($s0)
5:
    lw $t8, 0x7C($s0)
    nop
    addiu $v0, $t8, 0x16
    slti $at, $v0, 0x401
    bne $at, $zero, 6f
     sw $v0, 0x7C($s0)
    li $v0, 0x400
    sw $v0, 0x7C($s0)
6:
    lw $t1, 0x2FC($s0)
    slti $at, $v0, 0x3D0
    ori $t2, $t1, 0x2
    beq $at, $zero, 7f
     sw $t2, 0x2FC($s0)
    lb $t5, 0x14($s0)
    ori $t4, $t2, 0x800
    bne $t5, $zero, 7f
     sw $t4, 0x2FC($s0)
    lui $t6, %hi(frame_counter)
    lh $t6, %lo(frame_counter)($t6)
    lui $a0, %hi(SecondGlintsInit)
    andi $t7, $t6, 0x1
    beq $t7, $zero, 7f
     addiu $a0, $a0, %lo(SecondGlintsInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
7:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
