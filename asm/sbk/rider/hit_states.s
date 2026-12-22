# What a shot or a trap does to a rider: spun round, thrown up, frozen,
# flattened, haunted, sent up under a parachute.

.set noreorder
.set noat
.set nomacro

# @routine 80094288 RiderSlideFree
# WHAT IT DOES: State 0xA of a rider: he slides on out of control for 30
#   frames, facing the way he slides.
# HOW: His heading is taken from his speed each frame. The drop is added to
#   his height twice, so he falls twice as fast as he should. The time starts
#   again while the surface under him is of kind 3.
# Entry: the rider. Exit: nothing; state is 0 or 1 at the end.
.section .text.RiderSlideFree, "ax", @progbits
.globl RiderSlideFree
RiderSlideFree:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    li $at, -0x201
    and $t8, $t7, $at
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t0, $t8, $at
    lui $at, 0x100                       # 0x01006000
    ori $at, $at, 0x6000
    lh $t3, 0x452($a0)
    sw $t8, 0x2FC($a0)
    or $t2, $t0, $at
    sw $t0, 0x2FC($a0)
    li $at, 0x12
    sh $t6, 0x302($a0)
    beq $t3, $at, 1f
     sw $t2, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x12
1:
    li $t4, 0x1E
    sw $t4, 0x7C($s0)
    sw $zero, 0x60($s0)
2:
    jal RiderMotionLoop
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t5, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    ori $at, $at, 0x6000
    lui $t7, 0x8                         # 0x00080000
    addu $t6, $t5, $at
    sw $t6, 0x44($s0)
    sw $t7, 0x314($s0)
    addiu $a0, $s0, 0x40
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x2FC($s0)
    move $a0, $s0
    andi $v1, $v0, 0x1
    bne $v1, $zero, 3f
     move $a1, $zero
    move $a2, $zero
    move $a3, $zero
    jal RiderPushAndFrictionPlain
     sw $zero, 0x10($sp)
    mtc1 $zero, $f4
    lw $v0, 0x2FC($s0)
    li $t8, 0x100
    li $t9, 0x8
    sh $t8, 0x582($s0)
    sh $t9, 0x584($s0)
    swc1 $f4, 0x588($s0)
    andi $v1, $v0, 0x1
3:
    beq $v1, $zero, 4f
     li $at, -0x201
    ori $t0, $v0, 0x200
    b 5f
     sw $t0, 0x2FC($s0)
4:
    and $t1, $v0, $at
    sw $t1, 0x2FC($s0)
5:
    lw $v0, 0x44($s0)
    lw $t2, 0x20($s0)
    lw $a0, 0x40($s0)
    lw $t4, 0x1C($s0)
    lw $a1, 0x48($s0)
    lw $t8, 0x24($s0)
    addu $t3, $t2, $v0
    sw $t3, 0x20($s0)
    addu $t7, $t3, $v0
    addu $t5, $t4, $a0
    addu $t9, $t8, $a1
    sw $zero, 0x74($s0)
    sw $t5, 0x1C($s0)
    sw $t7, 0x20($s0)
    jal DirectionOfLine
     sw $t9, 0x24($s0)
    lw $t0, 0x2FC($s0)
    sh $v0, 0x2EC($s0)
    andi $t1, $t0, 0x400
    beq $t1, $zero, 6f
     nop
    lh $t2, 0x2EC($s0)
    nop
    addiu $t3, $t2, 0x800
    sh $t3, 0x2EC($s0)
6:
    lb $t4, 0x330($s0)
    li $at, 0x3
    beq $t4, $at, 8f
     li $t3, 0x1E
    lw $t5, 0x7C($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    addiu $t6, $t5, -0x1
    bne $t6, $zero, 9f
     sw $t6, 0x7C($s0)
    lw $t8, 0x2FC($s0)
    ori $at, $at, 0x1FFB
    and $t9, $t8, $at
    andi $t1, $t9, 0x1
    beq $t1, $zero, 7f
     sw $t9, 0x2FC($s0)
    li $t2, 0x1
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    b 9f
     sh $zero, 0x304($s0)
7:
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    b 9f
     sh $zero, 0x304($s0)
8:
    sw $t3, 0x7C($s0)
9:
    li $t4, 0x4
    li $t5, 0x2
    sh $t4, 0x604($s0)
    sb $t5, 0x608($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80094480 RiderLieHit
# WHAT IT DOES: State 0xC of a rider: he lies where a blow left him, sliding
#   to a stop, until his time is up.
# HOW: 30 frames less an eighth for each rider ahead of him; each button
#   pressed takes one more off. The time only starts once he is on the ground. Then
#   he gets up (state 8).
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderLieHit, "ax", @progbits
.globl RiderLieHit
RiderLieHit:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x14
    lw $t7, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    li $at, -0x201
    lb $t3, 0x509($s0)
    and $t0, $t8, $at
    lui $at, 0x102                       # 0x01022000
    ori $at, $at, 0x2000
    sll $t4, $t3, 4
    or $t2, $t0, $at
    subu $t4, $t4, $t3
    sll $t4, $t4, 1
    sw $t8, 0x2FC($s0)
    move $t9, $t8
    li $t6, 0x1E
    sw $t0, 0x2FC($s0)
    li $t8, 0x1
    sw $t2, 0x2FC($s0)
    move $t1, $t0
    sw $zero, 0x60($s0)
    sw $zero, 0x80($s0)
    bgez $t4, 1f
     sra $t5, $t4, 3
    addiu $at, $t4, 0x7
    sra $t5, $at, 3
1:
    subu $t7, $t6, $t5
    sw $t7, 0x7C($s0)
    sh $t8, 0x604($s0)
    sb $zero, 0x608($s0)
2:
    move $a0, $s0
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $v1, 0x2FC($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    ori $at, $at, 0x6000
    addu $t0, $t9, $at
    andi $t1, $v1, 0x1
    sw $t0, 0x44($s0)
    bne $t1, $zero, 3f
     move $v1, $t1
    li $t2, 0x6000
    sw $t2, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x6000
    jal RiderPushAndFrictionPlain
     li $a3, 0x6000
    lw $v1, 0x2FC($s0)
    nop
    andi $t3, $v1, 0x1
    move $v1, $t3
3:
    lw $t4, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t8, 0x44($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    addu $t5, $t4, $t6
    addu $t9, $t7, $t8
    addu $t2, $t0, $t1
    sw $t5, 0x1C($s0)
    sw $t9, 0x20($s0)
    bne $v1, $zero, 4f
     sw $t2, 0x24($s0)
    jal RiderBoardSound
     move $a0, $s0
    lh $v0, 0x584($s0)
    li $at, 0x6
    beq $v0, $at, 4f
     li $at, 0x1E
    beq $v0, $at, 4f
     lui $at, 0xC0C0                      # -6f
    mtc1 $at, $f4
    nop
    swc1 $f4, 0x588($s0)
4:
    lw $v0, 0x2FC($s0)
    move $a0, $s0
    andi $t3, $v0, 0x1
    bne $t3, $zero, 6f
     ori $t2, $v0, 0x200
    jal RiderStruggleCount
     move $a0, $s0
    lw $t4, 0x7C($s0)
    nop
    subu $t6, $t4, $v0
    addiu $t5, $t6, -0x1
    bgez $t5, 5f
     sw $t5, 0x7C($s0)
    sw $zero, 0x7C($s0)
5:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 7f
     li $at, -0x201
    lw $t8, 0x2FC($s0)
    lw $t0, 0x7C($s0)
    and $t9, $t8, $at
    bne $t0, $zero, 7f
     sw $t9, 0x2FC($s0)
    li $t1, 0x8
    sh $t1, 0x300($s0)
    sh $zero, 0x302($s0)
    b 7f
     sh $zero, 0x304($s0)
6:
    sw $t2, 0x2FC($s0)
    jal RiderMotionStart
     li $a1, 0x14
    jal RiderMotionOnce
     move $a0, $s0
    lw $t6, 0x2FC($s0)
    li $t3, 0x1E
    li $t4, 0x7
    andi $t5, $t6, 0x1
    sw $t3, 0x7C($s0)
    bne $t5, $zero, 7f
     sw $t4, 0x80($s0)
    li $t7, 0x1
    sh $t7, 0x604($s0)
    sb $zero, 0x608($s0)
7:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8009469C RiderFallBack
# WHAT IT DOES: State 0xB of a rider: he falls over backwards and slides.
# HOW: In the air a sixteenth of his level speed goes each frame, on the
#   ground the snow brakes him. Once the animation is over and he is on the ground
#   he lies (state 0xC).
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderFallBack, "ax", @progbits
.globl RiderFallBack
RiderFallBack:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x13
    lw $t7, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    lui $at, 0x2                         # 0x00022200
    ori $at, $at, 0x2200
    sw $t8, 0x2FC($s0)
    or $t0, $t8, $at
    sw $t0, 0x2FC($s0)
    sh $zero, 0x2EA($s0)
    move $a0, $s0
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    li $t1, 0x3
    sw $zero, 0x60($s0)
    sh $t1, 0x604($s0)
    sb $zero, 0x608($s0)
1:
    lui $t2, 0x6                         # 0x00060000
    sw $t2, 0x314($s0)
    addiu $a0, $s0, 0x40
    jal RiderLimitSpeed
     move $a1, $s0
    lw $t3, 0x44($s0)
    lw $t4, 0x264($s0)
    lw $t6, 0x2FC($s0)
    subu $t5, $t3, $t4
    andi $t7, $t6, 0x1
    bne $t7, $zero, 2f
     sw $t5, 0x44($s0)
    li $t8, 0x4000
    sw $t8, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x4000
    jal RiderPushAndFrictionPlain
     li $a3, 0x4000
    b 5f
     lw $t3, 0x1C($s0)
2:
    lw $v0, 0x40($s0)
    lw $v1, 0x48($s0)
    bgez $v0, 3f
     sra $t9, $v0, 4
    addiu $at, $v0, 0xF
    sra $t9, $at, 4
3:
    subu $t0, $v0, $t9
    sw $t0, 0x40($s0)
    bgez $v1, 4f
     sra $t1, $v1, 4
    addiu $at, $v1, 0xF
    sra $t1, $at, 4
4:
    subu $t2, $v1, $t1
    sw $t2, 0x48($s0)
    lw $t3, 0x1C($s0)
5:
    lw $t4, 0x40($s0)
    lw $t6, 0x20($s0)
    lw $t7, 0x44($s0)
    lw $t9, 0x24($s0)
    lw $t0, 0x48($s0)
    addu $t5, $t3, $t4
    addu $t8, $t6, $t7
    addu $t1, $t9, $t0
    sw $t5, 0x1C($s0)
    sw $t8, 0x20($s0)
    sw $t1, 0x24($s0)
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 6f
     lw $ra, 0x24($sp)
    lw $t2, 0x2FC($s0)
    li $t4, 0xC
    andi $t3, $t2, 0x1
    bne $t3, $zero, 6f
     lw $ra, 0x24($sp)
    sh $t4, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    lw $ra, 0x24($sp)
6:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80094808 RiderBlownUp
# WHAT IT DOES: State 0x1A of a rider: he is shot straight up, trailing
#   smoke every second frame, and comes down again.
# HOW: Starts with an upward speed of 0x80000 and no level movement. After
#   20 frames he goes to lying (state 0xC) as soon as he is on the ground.
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderBlownUp, "ax", @progbits
.globl RiderBlownUp
RiderBlownUp:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x12
    lw $t7, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    sw $t8, 0x2FC($s0)
    ori $t0, $t8, 0x6204
    sw $t0, 0x2FC($s0)
    sh $zero, 0x2EA($s0)
    move $a0, $s0
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lui $t1, 0x8                         # 0x00080000
    li $t2, 0x14
    sw $zero, 0x60($s0)
    sw $t1, 0x44($s0)
    sw $t2, 0x7C($s0)
1:
    lui $t3, %hi(frame_counter)
    lh $t3, %lo(frame_counter)($t3)
    lui $a0, %hi(RiderSmokeInit)
    andi $t4, $t3, 0x1
    beq $t4, $zero, 2f
     addiu $a0, $a0, %lo(RiderSmokeInit)
    lhu $a3, 0x0($s0)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x2
2:
    lw $t5, 0x44($s0)
    lw $t7, 0x20($s0)
    addiu $t6, $t5, -0x7000
    addu $t9, $t7, $t6
    sw $t6, 0x44($s0)
    sw $t9, 0x20($s0)
    jal RiderMotionLoop
     move $a0, $s0
    lw $v0, 0x7C($s0)
    li $t5, 0x2
    bne $v0, $zero, 3f
     addiu $t3, $v0, -0x1
    lw $t0, 0x2FC($s0)
    li $t2, 0xC
    andi $t1, $t0, 0x1
    bne $t1, $zero, 4f
     nop
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    b 4f
     sh $zero, 0x304($s0)
3:
    sw $t3, 0x7C($s0)
4:
    lw $t4, 0x44($s0)
    li $t6, 0x3
    blez $t4, 5f
     lw $ra, 0x1C($sp)
    sh $t5, 0x604($s0)
    sb $t6, 0x608($s0)
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009491C RiderSlideToFall
# WHAT IT DOES: State 0xE of a rider: he slides on out of control for 15
#   frames, then falls.
# HOW: As RiderSlideFree, the heading taken from the speed; at the end he
#   lies (state 0xC).
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderSlideToFall, "ax", @progbits
.globl RiderSlideToFall
RiderSlideToFall:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    lui $at, 0x100                       # 0x01006000
    ori $at, $at, 0x6000
    sw $t8, 0x2FC($a0)
    or $t0, $t8, $at
    sh $t6, 0x302($a0)
    sw $t0, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x12
    li $t1, 0xF
    sw $t1, 0x7C($s0)
    sw $zero, 0x60($s0)
1:
    jal RiderMotionLoop
     move $a0, $s0
    move $a0, $s0
    lui $a1, 0x1                         # 0x00010000
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t2, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    ori $at, $at, 0x6000
    addu $t3, $t2, $at
    sw $t3, 0x44($s0)
    addiu $a0, $s0, 0x40
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x2FC($s0)
    li $at, -0x201
    andi $t4, $v0, 0x1
    bne $t4, $zero, 2f
     ori $t8, $v0, 0x200
    and $t5, $v0, $at
    sw $t5, 0x2FC($s0)
    sw $zero, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    move $a2, $zero
    jal RiderPushAndFrictionPlain
     move $a3, $zero
    mtc1 $zero, $f4
    li $t6, 0x100
    li $t7, 0x8
    sh $t6, 0x582($s0)
    sh $t7, 0x584($s0)
    b 3f
     swc1 $f4, 0x588($s0)
2:
    sw $t8, 0x2FC($s0)
3:
    lw $a0, 0x40($s0)
    lw $t9, 0x1C($s0)
    lw $t1, 0x20($s0)
    lw $t2, 0x44($s0)
    lw $a1, 0x48($s0)
    lw $t4, 0x24($s0)
    addu $t0, $t9, $a0
    addu $t3, $t1, $t2
    addu $t5, $t4, $a1
    sw $t0, 0x1C($s0)
    sw $t3, 0x20($s0)
    jal DirectionOfLine
     sw $t5, 0x24($s0)
    lw $t6, 0x2FC($s0)
    sh $v0, 0x2EC($s0)
    andi $t7, $t6, 0x400
    beq $t7, $zero, 4f
     li $t4, 0x4
    lh $t8, 0x2EC($s0)
    nop
    addiu $t9, $t8, 0x800
    sh $t9, 0x2EC($s0)
4:
    lw $t0, 0x7C($s0)
    li $t5, 0x2
    addiu $t1, $t0, -0x1
    bne $t1, $zero, 5f
     sw $t1, 0x7C($s0)
    li $t3, 0xC
    sh $t3, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
5:
    sh $t4, 0x604($s0)
    sb $t5, 0x608($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80094A94 RiderFrozen
# WHAT IT DOES: State 0x17 of a rider: he is frozen in a block of ice and breaks
#   out.
# HOW: 90 frames less an eighth for each rider ahead of him; each button
#   pressed takes one more off. Then he flies off without a push (state 4).
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderFrozen, "ax", @progbits
.globl RiderFrozen
RiderFrozen:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    lui $at, 0x10                        # 0x00102000
    ori $at, $at, 0x2000
    sw $t8, 0x2FC($a0)
    or $t0, $t8, $at
    sh $t6, 0x302($a0)
    sw $t0, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0xE
    li $t1, 0x5A
    sw $t1, 0x7C($s0)
    sw $zero, 0x60($s0)
    jal RiderMotionLoop
     move $a0, $s0
    lui $a0, %hi(IceBlockInit)
    lhu $a3, 0x0($s0)
    sw $zero, 0x44($s0)
    addiu $a0, $a0, %lo(IceBlockInit)
    move $a1, $zero
    jal ObjectMakeRawWithArg
     li $a2, 0x64
    lw $v1, 0x7C($s0)
    lb $t2, 0x509($s0)
    li $t6, 0x4
    multu $v1, $t2
    sh $t6, 0x604($s0)
    sb $zero, 0x608($s0)
    mflo $t3
    bgez $t3, 1f
     sra $t4, $t3, 3
    addiu $at, $t3, 0x7
    sra $t4, $at, 3
1:
    subu $t5, $v1, $t4
    sw $t5, 0x7C($s0)
2:
    lw $v0, 0x2FC($s0)
    move $a0, $s0
    andi $t7, $v0, 0x1
    bne $t7, $zero, 3f
     move $a1, $zero
    li $at, -0x201
    and $t8, $v0, $at
    b 4f
     sw $t8, 0x2FC($s0)
3:
    ori $t9, $v0, 0x200
    sw $t9, 0x2FC($s0)
4:
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t0, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    lw $t2, 0x20($s0)
    ori $at, $at, 0x6000
    addu $t1, $t0, $at
    addu $t4, $t2, $t1
    sw $t1, 0x44($s0)
    sw $t4, 0x20($s0)
    jal RiderStruggleCount
     move $a0, $s0
    lw $t5, 0x7C($s0)
    li $t8, 0x4
    subu $t6, $t5, $v0
    addiu $v1, $t6, -0x1
    bgez $v1, 5f
     sw $v1, 0x7C($s0)
    sw $zero, 0x7C($s0)
    move $v1, $zero
5:
    bne $v1, $zero, 6f
     lw $ra, 0x1C($sp)
    sh $t8, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $zero, 0x2E0($s0)
    sw $zero, 0x2E4($s0)
    lw $ra, 0x1C($sp)
6:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80094BEC RiderFlattened
# WHAT IT DOES: State 0x18 of a rider: he is flattened and pops back into
#   shape.
# HOW: squash is the picture of his shape. He stays flat for 90 frames, less
#   an eighth for each rider ahead of him and one for each button pressed, which
#   also makes the shape twitch to 3. Then the shape runs to 7, starts again from 2,
#   runs to 8, and he rides on.
# Entry: the rider. Exit: nothing; state is 0 at the end.
.section .text.RiderFlattened, "ax", @progbits
.globl RiderFlattened
RiderFlattened:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    sh $zero, 0x2EE($a0)
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t6, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    lw $t8, 0x20($s0)
    lw $v1, 0x2FC($s0)
    ori $at, $at, 0x6000
    addu $t7, $t6, $at
    addu $t0, $t8, $t7
    andi $t1, $v1, 0x1
    sw $t7, 0x44($s0)
    bne $t1, $zero, 1f
     sw $t0, 0x20($s0)
    li $at, -0x201
    and $t2, $v1, $at
    b 2f
     sw $t2, 0x2FC($s0)
1:
    ori $t3, $v1, 0x200
    sw $t3, 0x2FC($s0)
2:
    lh $v1, 0x302($s0)
    lui $at, 0xFE0C                      # 0xFE0C0000
    beq $v1, $zero, 3f
     move $v0, $v1
    li $at, 0x1
    beq $v0, $at, 5f
     li $v1, 0x2
    beq $v0, $v1, 9f
     li $at, 0x3
    beq $v0, $at, 10f
     nop
    b 12f
     lw $ra, 0x1C($sp)
3:
    lw $t5, 0x2FC($s0)
    ori $at, $at, 0x1FFB
    and $t6, $t5, $at
    lui $at, 0x120                       # 0x01202000
    ori $at, $at, 0x2000
    addiu $t4, $v1, 0x1
    sw $t6, 0x2FC($s0)
    or $t8, $t6, $at
    li $t9, 0x1
    sh $t4, 0x302($s0)
    sw $t8, 0x2FC($s0)
    sh $t9, 0x2D6($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
    li $t0, 0x5A
    sw $t0, 0x7C($s0)
    sw $zero, 0x60($s0)
    jal RiderMotionLoop
     move $a0, $s0
    lw $v1, 0x7C($s0)
    lb $t1, 0x509($s0)
    li $t5, 0x6
    multu $v1, $t1
    sw $zero, 0x44($s0)
    sh $t5, 0x604($s0)
    sb $zero, 0x608($s0)
    mflo $t2
    bgez $t2, 4f
     sra $t3, $t2, 3
    addiu $at, $t2, 0x7
    sra $t3, $at, 3
4:
    subu $t4, $v1, $t3
    sw $t4, 0x7C($s0)
5:
    lh $v0, 0x2D6($s0)
    li $at, 0x1
    beq $v0, $at, 6f
     addiu $t6, $v0, -0x1
    sh $t6, 0x2D6($s0)
6:
    jal RiderStruggleCount
     move $a0, $s0
    beq $v0, $zero, 7f
     li $t7, 0x3
    sh $t7, 0x2D6($s0)
7:
    lw $t8, 0x7C($s0)
    li $t3, 0x1
    subu $t9, $t8, $v0
    addiu $v1, $t9, -0x1
    bgez $v1, 8f
     sw $v1, 0x7C($s0)
    sw $zero, 0x7C($s0)
    move $v1, $zero
8:
    bne $v1, $zero, 12f
     lw $ra, 0x1C($sp)
    lh $t1, 0x302($s0)
    sh $t3, 0x2D6($s0)
    addiu $t2, $t1, 0x1
    b 11f
     sh $t2, 0x302($s0)
9:
    lh $t4, 0x2D6($s0)
    li $at, 0x7
    addiu $t5, $t4, 0x1
    sh $t5, 0x2D6($s0)
    lh $t6, 0x2D6($s0)
    nop
    bne $t6, $at, 12f
     lw $ra, 0x1C($sp)
    lh $t7, 0x302($s0)
    sh $v1, 0x2D6($s0)
    addiu $t8, $t7, 0x1
    b 11f
     sh $t8, 0x302($s0)
10:
    lh $t9, 0x2D6($s0)
    li $at, 0x8
    addiu $t0, $t9, 0x1
    sh $t0, 0x2D6($s0)
    lh $t1, 0x2D6($s0)
    li $t4, 0x3C
    bne $t1, $at, 12f
     lw $ra, 0x1C($sp)
    lw $t2, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t3, $t2, $at
    sw $t3, 0x2FC($s0)
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sh $t4, 0x2D4($s0)
11:
    lw $ra, 0x1C($sp)
12:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80094DF8 RiderHaunted
# WHAT IT DOES: State 0x19 of a rider: a ghost holds him for up to 240 frames
#   and he cannot steer.
# HOW: Makes the ghost and slides on by himself. The time is
#   less an eighth for each rider ahead of him, and each button pressed takes one
#   more off.
# Entry: the rider. Exit: nothing; state is 0 or 1 at the end.
.section .text.RiderHaunted, "ax", @progbits
.globl RiderHaunted
RiderHaunted:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    lui $at, 0x40                        # 0x00400000
    sw $t8, 0x2FC($a0)
    or $t0, $t8, $at
    li $t1, 0xF0
    sh $t6, 0x302($a0)
    sw $t0, 0x2FC($a0)
    sw $t1, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x1
    jal RiderMotionLoop
     move $a0, $s0
    lui $a0, %hi(SnowmanShellInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(SnowmanShellInit)
    move $a1, $zero
    jal ObjectMakeRawWithArg
     li $a2, 0x3C
    lw $v1, 0x7C($s0)
    lb $t2, 0x509($s0)
    li $t6, 0x4
    multu $v1, $t2
    sh $t6, 0x604($s0)
    sb $zero, 0x608($s0)
    mflo $t3
    bgez $t3, 1f
     sra $t4, $t3, 3
    addiu $at, $t3, 0x7
    sra $t4, $at, 3
1:
    subu $t5, $v1, $t4
    sw $t5, 0x7C($s0)
2:
    lw $v0, 0x2FC($s0)
    addiu $a0, $s0, 0x40
    andi $t7, $v0, 0x1
    bne $t7, $zero, 3f
     ori $t4, $v0, 0x200
    li $at, -0x201
    and $t8, $v0, $at
    lw $a1, 0x254($s0)
    sw $t8, 0x2FC($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t9, 0x44($s0)
    lw $t0, 0x260($s0)
    lw $t2, 0x278($s0)
    subu $t1, $t9, $t0
    sw $t1, 0x44($s0)
    lw $a3, 0x274($s0)
    sw $t2, 0x10($sp)
    lw $t3, 0x27C($s0)
    move $a0, $s0
    move $a1, $zero
    move $a2, $zero
    jal RiderPushAndFriction
     sw $t3, 0x14($sp)
    b 4f
     nop
3:
    lw $t5, 0x44($s0)
    lw $t6, 0x264($s0)
    sw $t4, 0x2FC($s0)
    subu $t7, $t5, $t6
    sw $t7, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
4:
    jal RiderStruggleCount
     move $a0, $s0
    lw $t8, 0x7C($s0)
    nop
    subu $t9, $t8, $v0
    addiu $v1, $t9, -0x1
    bgez $v1, 5f
     sw $v1, 0x7C($s0)
    sw $zero, 0x7C($s0)
    move $v1, $zero
5:
    bne $v1, $zero, 7f
     nop
    lw $v0, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    andi $t1, $v0, 0x200
    bne $t1, $zero, 6f
     ori $at, $at, 0x1FFB
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t2, $v0, $at
    sw $t2, 0x2FC($s0)
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    b 7f
     sh $zero, 0x304($s0)
6:
    and $t3, $v0, $at
    li $t4, 0x1
    sw $t3, 0x2FC($s0)
    sh $t4, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
7:
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t9, 0x44($s0)
    lw $t1, 0x24($s0)
    lw $t2, 0x48($s0)
    lw $t4, 0x2FC($s0)
    addu $t7, $t5, $t6
    addu $t0, $t8, $t9
    addu $t3, $t1, $t2
    andi $t5, $t4, 0x1
    sw $t7, 0x1C($s0)
    sw $t0, 0x20($s0)
    bne $t5, $zero, 8f
     sw $t3, 0x24($s0)
    jal RiderBoardSound
     move $a0, $s0
8:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80094FF4 RiderParachute
# WHAT IT DOES: State 0x1B of a rider: he is thrown high up and drifts down
#   slowly, turning, under a parachute.
# HOW: Rises from a speed of 0x80000; at the top the parachute is made once,
#   and from there he gains only 0x800 a frame and turns by 0x40. A sixty-fourth of
#   the level speed goes each frame. On the ground he gets up (state 8).
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderParachute, "ax", @progbits
.globl RiderParachute
RiderParachute:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x13
    lw $t7, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    lui $at, 0x82                        # 0x00822204
    ori $at, $at, 0x2204
    sw $t8, 0x2FC($s0)
    or $t0, $t8, $at
    lui $t1, 0x8                         # 0x00080000
    li $t2, 0x4
    sw $t0, 0x2FC($s0)
    sh $zero, 0x2EA($s0)
    sw $zero, 0x60($s0)
    sw $t1, 0x44($s0)
    sh $zero, 0x304($s0)
    sh $t2, 0x604($s0)
    sb $zero, 0x608($s0)
1:
    move $a0, $s0
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $v0, 0x44($s0)
    nop
    blez $v0, 2f
     addiu $t3, $v0, -0x7000
    b 4f
     sw $t3, 0x44($s0)
2:
    lh $v1, 0x304($s0)
    lui $a0, %hi(ParachuteInit)
    bne $v1, $zero, 3f
     addiu $t4, $v1, 0x1
    lhu $a3, 0x0($s0)
    sh $t4, 0x304($s0)
    addiu $a0, $a0, %lo(ParachuteInit)
    move $a1, $zero
    jal ObjectMakeRawWithArg
     li $a2, 0x3
    lw $v0, 0x44($s0)
    nop
3:
    lh $t5, 0x2EC($s0)
    addiu $t7, $v0, -0x800
    addiu $t6, $t5, 0x40
    sh $t6, 0x2EC($s0)
    sw $t7, 0x44($s0)
4:
    lw $v0, 0x40($s0)
    lw $v1, 0x48($s0)
    sra $t8, $v0, 6
    subu $t9, $v0, $t8
    lw $t2, 0x1C($s0)
    lw $t5, 0x20($s0)
    lw $t6, 0x44($s0)
    lw $t8, 0x24($s0)
    sra $t0, $v1, 6
    subu $t1, $v1, $t0
    addu $t4, $t2, $t9
    addu $t7, $t5, $t6
    addu $t0, $t8, $t1
    sw $t9, 0x40($s0)
    sw $t1, 0x48($s0)
    sw $t4, 0x1C($s0)
    sw $t7, 0x20($s0)
    sw $t0, 0x24($s0)
    jal RiderMotionOnce
     move $a0, $s0
    lw $t1, 0x44($s0)
    nop
    bgez $t1, 6f
     lw $ra, 0x1C($sp)
    lw $v0, 0x2FC($s0)
    li $t3, 0x8
    andi $t2, $v0, 0x1
    bne $t2, $zero, 5f
     li $at, -0x201
    and $t4, $v0, $at
    sh $t3, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $t4, 0x2FC($s0)
5:
    lw $ra, 0x1C($sp)
6:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80095164 RiderSlideToFallLong
# WHAT IT DOES: State 0x28 of a rider: as RiderSlideToFall, for 30 to 45 frames.
# HOW: The time is 30 and a sixteenth of a random byte.
# Entry: the rider. Exit: nothing; state is 0xC at the end.
.section .text.RiderSlideToFallLong, "ax", @progbits
.globl RiderSlideToFallLong
RiderSlideToFallLong:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    lui $at, 0x100                       # 0x01006000
    ori $at, $at, 0x6000
    sw $t8, 0x2FC($a0)
    or $t0, $t8, $at
    sh $t6, 0x302($a0)
    sw $t0, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x12
    li $t1, 0x1E
    jal RandomDraw
     sw $t1, 0x7C($s0)
    lw $t2, 0x7C($s0)
    sra $t3, $v0, 4
    addu $t4, $t2, $t3
    sw $t4, 0x7C($s0)
    sw $zero, 0x60($s0)
1:
    jal RiderMotionLoop
     move $a0, $s0
    move $a0, $s0
    lui $a1, 0x1                         # 0x00010000
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t5, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    ori $at, $at, 0x6000
    addu $t6, $t5, $at
    sw $t6, 0x44($s0)
    addiu $a0, $s0, 0x40
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x2FC($s0)
    li $at, -0x201
    andi $t7, $v0, 0x1
    bne $t7, $zero, 2f
     ori $t3, $v0, 0x200
    and $t8, $v0, $at
    sw $t8, 0x2FC($s0)
    sw $zero, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    move $a2, $zero
    jal RiderPushAndFrictionPlain
     move $a3, $zero
    lw $t9, 0x2FC($s0)
    mtc1 $zero, $f4
    li $at, -0x201
    li $t1, 0x100
    li $t2, 0x8
    and $t0, $t9, $at
    sw $t0, 0x2FC($s0)
    sh $t1, 0x582($s0)
    sh $t2, 0x584($s0)
    b 3f
     swc1 $f4, 0x588($s0)
2:
    sw $t3, 0x2FC($s0)
3:
    lw $a0, 0x40($s0)
    lw $t4, 0x1C($s0)
    lw $t6, 0x20($s0)
    lw $t7, 0x44($s0)
    lw $a1, 0x48($s0)
    lw $t9, 0x24($s0)
    addu $t5, $t4, $a0
    addu $t8, $t6, $t7
    addu $t0, $t9, $a1
    sw $t5, 0x1C($s0)
    sw $t8, 0x20($s0)
    jal DirectionOfLine
     sw $t0, 0x24($s0)
    lw $t1, 0x2FC($s0)
    sh $v0, 0x2EC($s0)
    andi $t2, $t1, 0x400
    beq $t2, $zero, 4f
     li $t9, 0x4
    lh $t3, 0x2EC($s0)
    nop
    addiu $t4, $t3, 0x800
    sh $t4, 0x2EC($s0)
4:
    lw $t5, 0x7C($s0)
    li $t0, 0x2
    addiu $t6, $t5, -0x1
    bne $t6, $zero, 5f
     sw $t6, 0x7C($s0)
    li $t8, 0xC
    sh $t8, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
5:
    sh $t9, 0x604($s0)
    sb $t0, 0x608($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
