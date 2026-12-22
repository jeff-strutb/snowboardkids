# What slows a rider down and brings its body back: the friction of the board
# on the ground, the way back out of every lean, and the body's turn in a flip.

.set noreorder
.set noat
.set nomacro

# @routine 820B4058 BodyTumble
# WHAT IT DOES: Turns the body of a rider in a flip or a spin.
# HOW: About a point above its feet: down to it, the two turns, and up again. The body is drawn with it in this frame.
# Entry: the rider. Exit: nothing.
.section .text.BodyTumble, "ax", @progbits
.globl BodyTumble
BodyTumble:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    lui $v0, 0xFFF0                      # 0xFFF00000
    sw $ra, 0x34($sp)
    lui $at, %hi(ground_pull_x)
    sw $zero, %lo(ground_pull_x)($at)
    lui $at, %hi(ground_pull_y)
    sw $v0, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $zero, %lo(ground_pull_z)($at)
    lhu $a1, 0xA98($s0)
    lhu $a2, 0xA96($s0)
    jal TurnYX
     addiu $a0, $sp, 0x10
    lui $a0, %hi(unturned_place)
    addiu $a0, $a0, %lo(unturned_place)
    addiu $a1, $sp, 0x10
    addiu $a2, $s0, 0x9D0
    lui $v0, 0x10                        # 0x00100000
    sw $zero, 0x24($sp)
    sw $v0, 0x28($sp)
    jal XformJoin
     sw $zero, 0x2C($sp)
    lw $v0, 0xB84($s0)
    ori $v0, $v0, 0x800
    sw $v0, 0xB84($s0)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 820B40D4 BodyStraighten
# WHAT IT DOES: Brings a rider's lean and sway back a little.
# HOW: The two angles by at most 0x80, the sway by at most 0x8000 a frame.
# Entry: the rider. Exit: nothing.
.section .text.BodyStraighten, "ax", @progbits
.globl BodyStraighten
BodyStraighten:
    lhu $v0, 0xA92($a0)
    addiu $sp, $sp, -0x10
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 1f
     sh $v1, 0xA92($a0)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA92($a0)
1:
    lh $v0, 0xA92($a0)
    subu $a1, $zero, $v0
    addu $v1, $v0, $zero
    slti $v0, $a1, 0x81
    beql $v0, $zero, 2f
     li $a1, 0x80
2:
    slti $v0, $a1, -0x80
    bnel $v0, $zero, 3f
     li $a1, -0x80
3:
    lhu $v0, 0xA90($a0)
    addu $v1, $v1, $a1
    sh $v1, 0xA92($a0)
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 4f
     sh $v1, 0xA90($a0)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA90($a0)
4:
    lh $v0, 0xA90($a0)
    subu $a1, $zero, $v0
    addu $v1, $v0, $zero
    slti $v0, $a1, 0x81
    beql $v0, $zero, 5f
     li $a1, 0x80
5:
    slti $v0, $a1, -0x80
    bnel $v0, $zero, 6f
     li $a1, -0x80
6:
    lw $a2, 0x9A4($a0)
    addu $v0, $v1, $a1
    sh $v0, 0xA90($a0)
    ori $v0, $zero, 0x8000
    subu $v1, $zero, $a2
    slt $v0, $v0, $v1
    bnel $v0, $zero, 7f
     ori $v1, $zero, 0x8000
7:
    slti $v0, $v1, -0x8000
    bnel $v0, $zero, 8f
     li $v1, -0x8000
8:
    addu $v0, $a2, $v1
    sw $v0, 0x9A4($a0)
    jr $ra
     addiu $sp, $sp, 0x10

# @routine 820B419C BodyStraightenInAir
# WHAT IT DOES: Straightens a rider out in the air.
# HOW: As BodyStraighten, but slower, and the board's slope too.
# Entry: the rider. Exit: nothing.
.section .text.BodyStraightenInAir, "ax", @progbits
.globl BodyStraightenInAir
BodyStraightenInAir:
    lhu $v0, 0xA92($a0)
    addiu $sp, $sp, -0x18
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 1f
     sh $v1, 0xA92($a0)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA92($a0)
1:
    lh $v0, 0xA92($a0)
    subu $a1, $zero, $v0
    addu $v1, $v0, $zero
    slti $v0, $a1, 0x29
    beql $v0, $zero, 2f
     li $a1, 0x28
2:
    slti $v0, $a1, -0x28
    bnel $v0, $zero, 3f
     li $a1, -0x28
3:
    lhu $v0, 0xA8E($a0)
    addu $v1, $v1, $a1
    sh $v1, 0xA92($a0)
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 4f
     sh $v1, 0xA8E($a0)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA8E($a0)
4:
    lh $v0, 0xA8E($a0)
    subu $a1, $zero, $v0
    addu $v1, $v0, $zero
    slti $v0, $a1, 0x29
    beql $v0, $zero, 5f
     li $a1, 0x28
5:
    slti $v0, $a1, -0x28
    bnel $v0, $zero, 6f
     li $a1, -0x28
6:
    lhu $v0, 0xA90($a0)
    addu $v1, $v1, $a1
    sh $v1, 0xA8E($a0)
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 7f
     sh $v1, 0xA90($a0)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA90($a0)
7:
    lh $v0, 0xA90($a0)
    subu $a1, $zero, $v0
    addu $v1, $v0, $zero
    slti $v0, $a1, 0x29
    beql $v0, $zero, 8f
     li $a1, 0x28
8:
    slti $v0, $a1, -0x28
    bnel $v0, $zero, 9f
     li $a1, -0x28
9:
    lw $a2, 0x9A4($a0)
    addu $v0, $v1, $a1
    sh $v0, 0xA90($a0)
    subu $v1, $zero, $a2
    slti $v0, $v1, 0x6001
    beql $v0, $zero, 10f
     li $v1, 0x6000
10:
    slti $v0, $v1, -0x6000
    bnel $v0, $zero, 11f
     li $v1, -0x6000
11:
    addu $v0, $a2, $v1
    sw $v0, 0x9A4($a0)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B42A8 BoardFriction
# WHAT IT DOES: Takes the friction of the ground from a rider's speed.
# HOW: Turns the speed into the ground's own axes and there into the board's, with the part that goes into the ground left out. Along and across the
#   board it then loses what the caller gives, down to nothing at most. The rest is turned back; the speed up and down is not changed.
# Entry: the rider, what is lost forward, backward and across. Exit: the speed left along the board.
.section .text.BoardFriction, "ax", @progbits
.globl BoardFriction
BoardFriction:
    addiu $sp, $sp, -0xE0
    sw $s2, 0xC8($sp)
    addu $s2, $a0, $zero
    sw $s5, 0xD4($sp)
    addu $s5, $a1, $zero
    sw $s6, 0xD8($sp)
    addu $s6, $a2, $zero
    sw $ra, 0xDC($sp)
    sw $s4, 0xD0($sp)
    sw $s3, 0xCC($sp)
    sw $s1, 0xC4($sp)
    sw $s0, 0xC0($sp)
    lhu $a1, 0xA90($s2)
    lhu $v0, 0xA94($s2)
    addu $s3, $a3, $zero
    addiu $a0, $sp, 0x40
    addu $a1, $a1, $v0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    addiu $s0, $sp, 0x60
    addu $a0, $s0, $zero
    lh $v0, 0x4C($sp)
    lh $v1, 0x4E($sp)
    lh $a3, 0x50($sp)
    lui $s4, %hi(identity_matrix)
    addiu $s4, $s4, %lo(identity_matrix)
    addu $a1, $s4, $zero
    li $a2, 0x20
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    jal memcpy
     sw $a3, 0x38($sp)
    addiu $s1, $sp, 0x80
    addu $a0, $s1, $zero
    addu $a1, $s4, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x458($s2)
    mult $v0, $v0
    mflo $v0
    lw $a0, 0x460($s2)
    nop
    mult $a0, $a0
    mflo $a0
    nop
    nop
    jal SquareRoot
     addu $a0, $v0, $a0
    andi $a2, $v0, 0xFFFF
    beq $a2, $zero, 9f
     addu $a0, $s1, $zero
    lw $v0, 0x460($s2)
    sll $v0, $v0, 13
    div $zero, $v0, $a2
    bne $a2, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a2, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mflo $v0
    sh $v0, 0x80($sp)
    lw $v0, 0x458($s2)
    sll $v0, $v0, 13
    div $zero, $v0, $a2
    bne $a2, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a2, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 4f
     nop
    break 6
4:
    mflo $v0
    sh $v0, 0x84($sp)
    lw $v0, 0x458($s2)
    subu $v0, $zero, $v0
    sll $v0, $v0, 13
    div $zero, $v0, $a2
    bne $a2, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a2, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
    sh $v0, 0x8C($sp)
    lw $v0, 0x460($s2)
    sll $v0, $v0, 13
    div $zero, $v0, $a2
    bne $a2, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a2, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 8f
     nop
    break 6
8:
    mflo $v0
    sh $v0, 0x90($sp)
9:
    lw $v1, 0x45C($s2)
    addu $a1, $s0, $zero
    subu $v0, $zero, $a2
    sh $v0, 0x6A($sp)
    sh $a2, 0x6E($sp)
    sh $v1, 0x68($sp)
    lw $v0, 0x45C($s2)
    addiu $s0, $sp, 0xA0
    addu $a2, $s0, $zero
    jal TurnJoin
     sh $v0, 0x70($sp)
    addiu $a0, $s2, 0x44C
    addu $a1, $s0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($sp)
    bltzl $v0, 10f
     sw $zero, 0x14($sp)
10:
    addiu $a0, $sp, 0x30
    addu $a1, $s0, $zero
    addiu $s0, $sp, 0x20
    jal PointTurn
     addu $a2, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $s4, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x20($sp)
    mult $v0, $v0
    mflo $v0
    lw $a0, 0x28($sp)
    nop
    mult $a0, $a0
    mflo $a0
    nop
    nop
    jal SquareRoot
     addu $a0, $v0, $a0
    andi $a2, $v0, 0xFFFF
    beq $a2, $zero, 17f
     addiu $a0, $sp, 0x10
    lw $v1, 0x28($sp)
    sll $v1, $v1, 13
    div $zero, $v1, $a2
    bne $a2, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $a2, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 12f
     nop
    break 6
12:
    mflo $v1
    lw $v0, 0x20($sp)
    sll $a0, $v0, 13
    div $zero, $a0, $a2
    bne $a2, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $a2, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 14f
     nop
    break 6
14:
    mflo $a0
    subu $v0, $zero, $v0
    sll $v0, $v0, 13
    div $zero, $v0, $a2
    bne $a2, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $a2, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 16f
     nop
    break 6
16:
    mflo $v0
    sh $v1, 0x80($sp)
    sh $v1, 0x90($sp)
    sh $a0, 0x84($sp)
    sh $v0, 0x8C($sp)
    addiu $a0, $sp, 0x10
17:
    addu $a1, $s1, $zero
    jal PointTurn
     addu $a2, $s0, $zero
    lw $v1, 0x20($sp)
    blez $v1, 18f
     slt $v0, $s3, $v1
    beq $v0, $zero, 19f
     subu $v0, $v1, $s3
    j 20f
     sw $v0, 0x20($sp)
18:
    subu $v0, $zero, $s3
    slt $v0, $v1, $v0
    beq $v0, $zero, 19f
     addu $v0, $v1, $s3
    j 20f
     sw $v0, 0x20($sp)
19:
    sw $zero, 0x20($sp)
20:
    lw $v1, 0x28($sp)
    blez $v1, 21f
     slt $v0, $s5, $v1
    beq $v0, $zero, 22f
     subu $v0, $v1, $s5
    j 23f
     sw $v0, 0x28($sp)
21:
    subu $v0, $zero, $s6
    slt $v0, $v1, $v0
    beq $v0, $zero, 22f
     addu $v0, $v1, $s6
    j 23f
     sw $v0, 0x28($sp)
22:
    sw $zero, 0x28($sp)
23:
    addiu $s0, $sp, 0x20
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x80
    lw $s1, 0x28($sp)
    jal PointTurnBack
     addiu $a2, $sp, 0x10
    addiu $a0, $sp, 0x10
    addiu $a1, $sp, 0xA0
    jal PointTurnBack
     addu $a2, $s0, $zero
    lw $v0, 0x20($sp)
    sw $v0, 0x44C($s2)
    lw $v1, 0x28($sp)
    addu $v0, $s1, $zero
    sw $v1, 0x454($s2)
    lw $ra, 0xDC($sp)
    lw $s6, 0xD8($sp)
    lw $s5, 0xD4($sp)
    lw $s4, 0xD0($sp)
    lw $s3, 0xCC($sp)
    lw $s2, 0xC8($sp)
    lw $s1, 0xC4($sp)
    lw $s0, 0xC0($sp)
    jr $ra
     addiu $sp, $sp, 0xE0
