# The ground and the states of a rider: what each state does when he has been
# settled on the course, the ways off it (over an edge, the lift) and back on it
# (the landing and its reward).

.set noreorder
.set noat
.set nomacro

# @routine 80097144 GroundOnly
# WHAT IT DOES: The ground for a state that it cannot end.
# HOW: Only settles the rider on the course.
# Entry: the rider. Exit: nothing.
.section .text.GroundOnly, "ax", @progbits
.globl GroundOnly
GroundOnly:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RiderGroundSettle
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80097164 GroundLift
# WHAT IT DOES: The ground for the lift (state 7).
# HOW: In steps 0 to 6 the rider is stood on the slope; in step 7, back at the
#   start in the air, only the point over his board is found and his body set
#   0x30000 high.
# Entry: the rider. Exit: nothing.
.section .text.GroundLift, "ax", @progbits
.globl GroundLift
GroundLift:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x302($a0)
    nop
    slti $at, $t6, 0x7
    beq $at, $zero, 1f
     nop
    jal RiderStandOnSlope
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    sw $zero, 0x64($a0)
    jal RiderFindPointAbove
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $t7, 0x3                         # 0x00030000
    sw $t7, 0x58($a0)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800971B8 GroundRiding
# WHAT IT DOES: The ground for riding (state 0): the rider may run off an edge or
#   reach the lift.
# HOW: In the air he goes to state 0x16. The crouch is posed from how far height_over_board
#   is below 0x60000.
# Entry: the rider. Exit: nothing.
.section .text.GroundRiding, "ax", @progbits
.globl GroundRiding
GroundRiding:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal RiderGroundSettle
     move $s0, $a0
    beq $v0, $zero, 1f
     li $t6, 0x16
    lw $t7, 0x2FC($s0)
    sh $t6, 0x300($s0)
    ori $t8, $t7, 0x200
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    b 2f
     sw $t8, 0x2FC($s0)
1:
    lh $a0, 0x0($s0)
    jal LiftTake
     nop
    beq $v0, $zero, 2f
     li $t9, 0x7
    sh $t9, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
2:
    lw $t0, 0x58($s0)
    lui $t1, 0x6                         # 0x00060000
    li $at, 0x600
    subu $a2, $t1, $t0
    div $zero, $a2, $at
    move $a0, $s0
    move $a1, $zero
    li $a3, 0x100
    mflo $a2
    jal RiderMotionLowerBlend
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009724C LandingReward
# WHAT IT DOES: Pays a rider who has landed for his trick and his grab: coins in a
#   race, points in the trick game.
# HOW: trick_kind is the trick, grab_kind the grab, grab_frames how long he held it, which is
#   added to the coins; the rest of them comes from the tables. Points are 10 for
#   a trick, 40 from the ninth on, 1 for a grab alone, and 5 or 10 more for a grab
#   in a trick. trick_points adds the points up, trick_count counts the landings in a row and
#   trick_count_best keeps the most. Nine different tricks, a bit each in tricks_done, bring 300
#   more once. The sound is one of five, by how much it was.
# Entry: the rider. Exit: nothing.
.section .text.LandingReward, "ax", @progbits
.globl LandingReward
LandingReward:
    addiu $sp, $sp, -0x30
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x2A6($a0)
    move $a2, $a0
    slti $at, $v0, 0x9
    move $a3, $zero
    bne $at, $zero, 1f
     move $s0, $zero
    li $t6, 0x1
    lh $v0, 0x2A6($a0)
    sb $t6, 0x57B($a0)
1:
    beq $v0, $zero, 2f
     li $t1, 0x1
    lh $t7, 0x2A2($a2)
    li $t8, 0x1
    beq $t7, $zero, 2f
     nop
    lh $v0, 0x2A6($a2)
    sb $t8, 0x57B($a2)
2:
    beq $v0, $zero, 5f
     sll $t9, $v0, 1
    lui $a3, %hi(trick_coins)
    addu $a3, $a3, $t9
    lhu $a3, %lo(trick_coins)($a3)
    slti $at, $v0, 0x9
    beq $at, $zero, 3f
     li $s0, 0x28
    b 3f
     li $s0, 0xA
3:
    slti $at, $v0, 0xA
    bne $at, $zero, 4f
     move $v1, $v0
    li $v1, 0x9
4:
    lhu $t0, 0x2C4($a2)
    sllv $t2, $t1, $v1
    or $t3, $t0, $t2
    sh $t3, 0x2C4($a2)
5:
    lh $v0, 0x2A2($a2)
    lui $t0, %hi(menu_mode)
    beq $v0, $zero, 9f
     nop
    lh $t4, 0x2A6($a2)
    sll $t8, $v0, 1
    beq $t4, $zero, 7f
     lui $t9, %hi(grab_coins)
    sll $t5, $v0, 1
    lui $t6, %hi(trick_grab_coins)
    addu $t6, $t6, $t5
    lhu $t6, %lo(trick_grab_coins)($t6)
    andi $t7, $v0, 0x1
    beq $t7, $zero, 6f
     addu $a3, $a3, $t6
    b 8f
     addiu $s0, $s0, 0x5
6:
    b 8f
     addiu $s0, $s0, 0xA
7:
    addu $t9, $t9, $t8
    lhu $t9, %lo(grab_coins)($t9)
    addiu $s0, $s0, 0x1
    addu $a3, $a3, $t9
8:
    lh $t1, 0x2A4($a2)
    nop
    addu $a3, $a3, $t1
9:
    beq $a3, $zero, 14f
     nop
    lbu $t0, %lo(menu_mode)($t0)
    lui $t2, %hi(opening_scene_on)
    bne $t0, $zero, 14f
     nop
    lbu $t2, %lo(opening_scene_on)($t2)
    move $a0, $a2
    bne $t2, $zero, 14f
     move $a1, $a3
    sw $a2, 0x30($sp)
    jal RiderEarnMoney
     sw $a3, 0x24($sp)
    lw $a2, 0x30($sp)
    lui $t4, %hi(camera_shown)
    lhu $v0, 0x0($a2)
    lw $a3, 0x24($sp)
    sll $t3, $v0, 2
    subu $t3, $t3, $v0
    sll $t3, $t3, 2
    subu $t3, $t3, $v0
    sll $t3, $t3, 4
    addu $t4, $t4, $t3
    lb $t4, %lo(camera_shown)($t4)
    sll $a1, $v0, 16
    beq $t4, $zero, 14f
     move $a0, $a3
    sra $t5, $a1, 16
    move $a1, $t5
    sw $a2, 0x30($sp)
    jal CoinsBannerMake
     sw $a3, 0x24($sp)
    lw $a3, 0x24($sp)
    lw $a2, 0x30($sp)
    slti $at, $a3, 0x64
    bne $at, $zero, 10f
     li $v1, 0x4D
    li $v1, 0x4E
10:
    slti $at, $a3, 0x78
    bne $at, $zero, 11f
     li $a1, 0x5A
    li $v1, 0x4F
11:
    slti $at, $a3, 0xC8
    bne $at, $zero, 12f
     slti $at, $a3, 0x12C
    li $v1, 0x51
    slti $at, $a3, 0x12C
12:
    bne $at, $zero, 13f
     sll $a0, $v1, 16
    li $v1, 0x50
    sll $a0, $v1, 16
13:
    sra $t6, $a0, 16
    move $a0, $t6
    jal SoundPlay
     sw $a2, 0x30($sp)
    lw $a2, 0x30($sp)
    nop
14:
    lui $t7, %hi(menu_mode)
    lbu $t7, %lo(menu_mode)($t7)
    li $at, 0x1
    bne $t7, $at, 24f
     lui $t8, %hi(skill_game)
    lbu $t8, %lo(skill_game)($t8)
    li $at, 0x2
    bne $t8, $at, 25f
     lw $ra, 0x1C($sp)
    beq $s0, $zero, 24f
     slti $at, $s0, 0x2710
    bne $at, $zero, 15f
     li $v1, 0x4D
    li $s0, 0x270F
15:
    lb $t0, 0x2C3($a2)
    lh $t9, 0x2C0($a2)
    addiu $t2, $t0, 0x1
    sb $t2, 0x2C3($a2)
    lb $v0, 0x2C3($a2)
    addu $t1, $t9, $s0
    slti $at, $v0, 0x64
    bne $at, $zero, 16f
     sh $t1, 0x2C0($a2)
    li $t3, 0x63
    sb $t3, 0x2C3($a2)
    lb $v0, 0x2C3($a2)
    nop
16:
    lb $t4, 0x2C2($a2)
    nop
    slt $at, $t4, $v0
    beq $at, $zero, 17f
     slti $at, $s0, 0xA
    sb $v0, 0x2C2($a2)
    slti $at, $s0, 0xA
17:
    bne $at, $zero, 18f
     move $a0, $s0
    li $v1, 0x4E
18:
    slti $at, $s0, 0xF
    bne $at, $zero, 19f
     move $a1, $zero
    li $v1, 0x4F
19:
    slti $at, $s0, 0x14
    bne $at, $zero, 20f
     li $t8, 0x3FF
    li $v1, 0x51
20:
    slti $at, $s0, 0x28
    bne $at, $zero, 21f
     nop
    li $v1, 0x50
21:
    lhu $t5, 0x2C4($a2)
    li $at, 0x3FE
    bne $t5, $at, 22f
     nop
    lh $t6, 0x2C0($a2)
    sh $t8, 0x2C4($a2)
    addiu $t7, $t6, 0x12C
    sh $t7, 0x2C0($a2)
    li $v1, 0x51
    sw $v1, 0x2C($sp)
    sw $a2, 0x30($sp)
    move $a0, $s0
    jal NumberPanelMake
     li $a1, 0x1
    lw $v1, 0x2C($sp)
    lw $a2, 0x30($sp)
    b 23f
     sll $a0, $v1, 16
22:
    sw $v1, 0x2C($sp)
    jal NumberPanelMake
     sw $a2, 0x30($sp)
    lw $v1, 0x2C($sp)
    lw $a2, 0x30($sp)
    nop
    sll $a0, $v1, 16
23:
    sra $t9, $a0, 16
    move $a0, $t9
    li $a1, 0x5A
    jal SoundPlay
     sw $a2, 0x30($sp)
    lw $a2, 0x30($sp)
    li $t0, 0x270F
    lh $t1, 0x2C0($a2)
    nop
    slti $at, $t1, 0x2710
    bne $at, $zero, 25f
     lw $ra, 0x1C($sp)
    sh $t0, 0x2C0($a2)
24:
    lw $ra, 0x1C($sp)
25:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8009759C LandingThud
# WHAT IT DOES: The thud of a landing.
# HOW: The faster he came down the louder, 0x46 to 0x7F, and over 0x50 the
#   controller shakes harder. No sound when is_ghost is set.
# Entry: the rider. Exit: nothing.
.section .text.LandingThud, "ax", @progbits
.globl LandingThud
LandingThud:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $v0, 0x44($a0)
    move $s0, $a0
    subu $v0, $zero, $v0
    sra $t6, $v0, 13
    slti $at, $t6, 0x80
    bne $at, $zero, 1f
     move $v0, $t6
    li $v0, 0x7F
1:
    slti $at, $v0, 0x46
    beq $at, $zero, 2f
     li $t8, 0x1
    li $v0, 0x46
2:
    slti $at, $v0, 0x51
    bne $at, $zero, 3f
     li $t7, 0x2
    sh $t7, 0x604($s0)
    b 4f
     sb $zero, 0x608($s0)
3:
    sh $t8, 0x604($s0)
    sb $zero, 0x608($s0)
4:
    lb $t9, 0x14($s0)
    li $a0, 0x21
    bne $t9, $zero, 5f
     addiu $a1, $s0, 0x1C
    sll $a2, $v0, 16
    sra $t0, $a2, 16
    move $a2, $t0
    jal SoundRequestOnce
     li $a3, 0x32
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009762C GroundDropped
# WHAT IT DOES: The ground for a rider in the air without a jump (state 0x16):
#   touching it lands him.
# HOW: Flag 8 lets one such frame pass. In an unfinished trick he falls; at the
#   gate he takes the lift; else he rides on, and is paid unless grab_step is 0.
# Entry: the rider. Exit: nothing.
.section .text.GroundDropped, "ax", @progbits
.globl GroundDropped
GroundDropped:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal RiderGroundSettle
     move $s0, $a0
    bne $v0, $zero, 6f
     lw $ra, 0x1C($sp)
    lw $v0, 0x2FC($s0)
    li $at, -0x9
    andi $t6, $v0, 0x8
    beq $t6, $zero, 1f
     andi $t8, $v0, 0x800
    and $t7, $v0, $at
    b 5f
     sw $t7, 0x2FC($s0)
1:
    beq $t8, $zero, 2f
     li $at, -0x201
    li $at, -0x201
    li $t9, 0xE
    and $t0, $v0, $at
    sb $zero, 0x2C3($s0)
    sh $t9, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $t0, 0x2FC($s0)
    move $a0, $s0
    jal RiderShout
     li $a1, 0x2
    b 6f
     lw $ra, 0x1C($sp)
2:
    and $t1, $v0, $at
    lh $a0, 0x0($s0)
    jal LiftTake
     sw $t1, 0x2FC($s0)
    beq $v0, $zero, 3f
     li $t2, 0x7
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    jal LandingReward
     move $a0, $s0
    jal LandingThud
     move $a0, $s0
    b 6f
     lw $ra, 0x1C($sp)
3:
    lh $t3, 0x308($s0)
    li $t6, 0x2
    bne $t3, $zero, 4f
     move $a0, $s0
    li $t4, 0x1
    li $t5, 0x2
    sh $zero, 0x300($s0)
    sh $t4, 0x302($s0)
    sh $zero, 0x304($s0)
    sb $t5, 0x57A($s0)
    jal LandingThud
     move $a0, $s0
    b 6f
     lw $ra, 0x1C($sp)
4:
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    jal LandingReward
     sb $t6, 0x57A($s0)
    jal LandingThud
     move $a0, $s0
5:
    lw $ra, 0x1C($sp)
6:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80097744 GroundJumped
# WHAT IT DOES: The ground for a rider who jumped (state 1) and for the special
#   tricks: touching it lands him.
# HOW: As GroundDropped, but he is always paid.
# Entry: the rider. Exit: nothing.
.section .text.GroundJumped, "ax", @progbits
.globl GroundJumped
GroundJumped:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal RiderGroundSettle
     move $s0, $a0
    bne $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lw $v0, 0x2FC($s0)
    li $at, -0x9
    andi $t6, $v0, 0x8
    beq $t6, $zero, 1f
     andi $t8, $v0, 0x800
    and $t7, $v0, $at
    b 4f
     sw $t7, 0x2FC($s0)
1:
    beq $t8, $zero, 2f
     li $at, -0x201
    li $at, -0x201
    li $t9, 0xE
    and $t0, $v0, $at
    sb $zero, 0x2C3($s0)
    sh $t9, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $t0, 0x2FC($s0)
    move $a0, $s0
    jal RiderShout
     li $a1, 0x2
    b 5f
     lw $ra, 0x1C($sp)
2:
    and $t1, $v0, $at
    lh $a0, 0x0($s0)
    jal LiftTake
     sw $t1, 0x2FC($s0)
    beq $v0, $zero, 3f
     li $t3, 0x2
    li $t2, 0x7
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    jal LandingReward
     move $a0, $s0
    jal LandingThud
     move $a0, $s0
    b 5f
     lw $ra, 0x1C($sp)
3:
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sb $t3, 0x57A($s0)
    jal LandingReward
     move $a0, $s0
    jal LandingThud
     move $a0, $s0
4:
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009782C GroundBeforeJump
# WHAT IT DOES: The ground for a rider bending down to jump (state 2): he may run
#   off an edge or reach the lift.
# HOW: The same as GroundRiding.
# Entry: the rider. Exit: nothing.
.section .text.GroundBeforeJump, "ax", @progbits
.globl GroundBeforeJump
GroundBeforeJump:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal RiderGroundSettle
     move $s0, $a0
    beq $v0, $zero, 1f
     li $t6, 0x16
    lw $t7, 0x2FC($s0)
    sh $t6, 0x300($s0)
    ori $t8, $t7, 0x200
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    b 2f
     sw $t8, 0x2FC($s0)
1:
    lh $a0, 0x0($s0)
    jal LiftTake
     nop
    beq $v0, $zero, 2f
     li $t9, 0x7
    sh $t9, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
2:
    lw $t0, 0x58($s0)
    lui $t1, 0x6                         # 0x00060000
    li $at, 0x600
    subu $a2, $t1, $t0
    div $zero, $a2, $at
    move $a0, $s0
    move $a1, $zero
    li $a3, 0x100
    mflo $a2
    jal RiderMotionLowerBlend
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800978C0 GroundStagger
# WHAT IT DOES: The ground for a stagger (state 3).
# HOW: Keeps in flag 0x200 whether he is off it.
# Entry: the rider. Exit: nothing.
.section .text.GroundStagger, "ax", @progbits
.globl GroundStagger
GroundStagger:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RiderGroundSettle
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 1f
     nop
    lw $t6, 0x2FC($a0)
    nop
    ori $t7, $t6, 0x200
    b 2f
     sw $t7, 0x2FC($a0)
1:
    lw $t8, 0x2FC($a0)
    li $at, -0x201
    and $t9, $t8, $at
    sw $t9, 0x2FC($a0)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80097910 GroundBelt
# WHAT IT DOES: The ground for a slide down a belt (state 0x1D). When it lets go of
#   the rider he is in the air, and richer: 300 coins in a race, his points
#   doubled in the trick game.
# HOW: Ends when flag 0x2000000 is clear once he has been settled.
# Entry: the rider. Exit: nothing.
.section .text.GroundBelt, "ax", @progbits
.globl GroundBelt
GroundBelt:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal RiderGroundSettle
     move $s0, $a0
    lw $t6, 0x2FC($s0)
    li $v1, 0x1
    sll $t7, $t6, 6
    bltz $t7, 3f
     lui $v0, %hi(menu_mode)
    sh $v1, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    lbu $v0, %lo(menu_mode)($v0)
    lui $t8, %hi(skill_game)
    bne $v1, $v0, 2f
     nop
    lbu $t8, %lo(skill_game)($t8)
    li $at, 0x2
    bne $t8, $at, 2f
     lui $a0, %hi(PicturePanelInit)
    lh $t9, 0x2C0($s0)
    li $t2, 0x270F
    sll $t0, $t9, 1
    sh $t0, 0x2C0($s0)
    lh $t1, 0x2C0($s0)
    addiu $a0, $a0, %lo(PicturePanelInit)
    slti $at, $t1, 0x2710
    bne $at, $zero, 1f
     move $a1, $zero
    sh $t2, 0x2C0($s0)
1:
    jal ObjectMakeRaw
     li $a2, 0x64
    li $a0, 0x51
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    nop
2:
    bne $v0, $zero, 3f
     move $a0, $s0
    jal RiderEarnMoney
     li $a1, 0x12C
    lhu $v0, 0x0($s0)
    lui $t4, %hi(camera_shown)
    sll $t3, $v0, 2
    subu $t3, $t3, $v0
    sll $t3, $t3, 2
    subu $t3, $t3, $v0
    sll $t3, $t3, 4
    addu $t4, $t4, $t3
    lb $t4, %lo(camera_shown)($t4)
    li $a0, 0x12C
    beq $t4, $zero, 3f
     sll $a1, $v0, 16
    sra $t5, $a1, 16
    jal CoinsBannerMake
     move $a1, $t5
    li $a0, 0x51
    jal SoundPlay
     li $a1, 0x32
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80097A14 GroundPastGoal
# WHAT IT DOES: The ground for a rider past the goal (state 0x1E).
# HOW: In its first two steps the crouch is posed as in riding.
# Entry: the rider. Exit: nothing.
.section .text.GroundPastGoal, "ax", @progbits
.globl GroundPastGoal
GroundPastGoal:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RiderGroundSettle
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $t8, 0x6                         # 0x00060000
    lh $t6, 0x302($a0)
    nop
    slti $at, $t6, 0x2
    beq $at, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t7, 0x58($a0)
    li $at, 0x600
    subu $a2, $t8, $t7
    div $zero, $a2, $at
    move $a1, $zero
    li $a3, 0x100
    mflo $a2
    jal RiderMotionLowerBlend
     nop
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
