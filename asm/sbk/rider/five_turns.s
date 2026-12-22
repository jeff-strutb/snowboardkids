# The two greatest of the special tricks: five spins, and five flips.

.set noreorder
.set noat
.set nomacro

# @routine 80092B6C TrickFiveSpins
# WHAT IT DOES: A special trick (state 0x38): five spins.
# HOW: state_timer grows by 0x14 a frame up to a quarter turn; five times its sine
#   carries the turn trick_yaw, fast at first and slow at the end, the other way
#   for a rider that rides switched. The board glints every second frame until
#   0x3D0, and to land before that is a fall.
# Entry: the rider. Exit: nothing.
.section .text.TrickFiveSpins, "ax", @progbits
.globl TrickFiveSpins
TrickFiveSpins:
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
    lw $t8, 0x7C($s0)
    nop
    addiu $v0, $t8, 0x14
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

# @routine 80092D04 TrickFiveFlips
# WHAT IT DOES: A special trick (state 0x39): five flips.
# HOW: As TrickFiveSpins, but the turn is trick_pitch and always goes one way.
# Entry: the rider. Exit: nothing.
.section .text.TrickFiveFlips, "ax", @progbits
.globl TrickFiveFlips
TrickFiveFlips:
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
    addu $t2, $t2, $at
    lw $t4, 0x7C($s0)
    sll $t2, $t2, 12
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
