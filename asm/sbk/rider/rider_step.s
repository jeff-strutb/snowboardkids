# One frame of every rider: where it moved, how fast it may go, what it is
# doing, and the sound of its board.

.set noreorder
.set noat
.set nomacro

# @routine 8008C704 RidersStep
# WHAT IT DOES: Runs all riders for a frame.
# HOW: Silences the boards. Unless the race stands still: reads the four
#   riders' input, runs each rider that races, then lets them bump and ranks them.
# Entry: nothing. Exit: nothing.
.section .text.RidersStep, "ax", @progbits
.globl RidersStep
RidersStep:
    lui $a0, %hi(riders)
    addiu $a0, $a0, %lo(riders)
    addiu $sp, $sp, -0x28
    sh $zero, 0x582($a0)
    sh $zero, 0xB8E($a0)
    sh $zero, 0x119A($a0)
    sh $zero, 0x17A6($a0)
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    bne $t6, $zero, 3f
     sw $s0, 0x18($sp)
    jal RiderInputRead
     nop
    lui $a0, %hi(riders+0x60C)
    jal RiderInputRead
     addiu $a0, $a0, %lo(riders+0x60C)
    lui $a0, %hi(riders+0xC18)
    jal RiderInputRead
     addiu $a0, $a0, %lo(riders+0xC18)
    lui $a0, %hi(riders+0x1224)
    jal RiderInputRead
     addiu $a0, $a0, %lo(riders+0x1224)
    jal ComputerPlanChoose
     nop
    lui $s2, %hi(rider_count)
    addiu $s2, $s2, %lo(rider_count)
    lb $t7, 0x0($s2)
    move $s0, $zero
    blez $t7, 2f
     lui $s1, %hi(riders)
    addiu $s1, $s1, %lo(riders)
1:
    jal RiderStep
     move $a0, $s1
    lb $t8, 0x0($s2)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t8
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x60C
2:
    jal RidersPushApart
     nop
    jal RaceOrderSort
     nop
3:
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8008C7D0 RiderStep
# WHAT IT DOES: Runs one rider for a frame.
# HOW: Finds the surface underneath and lets a belt carry the rider along. Takes
#   the speed from the place it had a frame ago, and moves the old places of
#   the body down one. Works out the top speed: the rider's own, more for
#   a computer rider, less for each hit, more on a boost, then what its place in
#   the race or the computer's plan adds, and nothing extra close before the
#   goal. The speed limit follows it by 0xE00 a frame. Then runs what the rider
#   is doing (state) and counts its timers down.
# Entry: the rider. Exit: nothing.
.section .text.RiderStep, "ax", @progbits
.globl RiderStep
RiderStep:
    addiu $sp, $sp, -0xB8
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    lb $t6, 0x330($a0)
    move $s0, $a0
    sw $zero, 0x50C($a0)
    sb $t6, 0x331($a0)
    lw $a2, 0x24($s0)
    lw $a1, 0x1C($s0)
    lh $a0, 0x502($a0)
    jal GroundKind
     nop
    lw $t7, 0x2FC($s0)
    sb $v0, 0x330($s0)
    sll $t8, $t7, 6
    bgez $t8, 1f
     li $t9, 0xB
    sb $t9, 0x330($s0)
1:
    lb $v0, 0x330($s0)
    nop
    slti $at, $v0, 0x11
    bne $at, $zero, 2f
     slti $at, $v0, 0x19
    beq $at, $zero, 2f
     nop
    lw $t0, 0x2FC($s0)
    li $t2, -0x2000
    andi $t1, $t0, 0x200
    bne $t1, $zero, 2f
     addiu $a1, $sp, 0xA8
    sw $zero, 0x80($sp)
    sw $zero, 0x84($sp)
    sw $t2, 0x88($sp)
    lh $a0, 0x502($s0)
    addiu $t3, $sp, 0x8E
    sw $t3, 0x10($sp)
    addiu $a2, $sp, 0xA4
    jal SegmentCornerGet
     addiu $a3, $sp, 0xA0
    lb $t5, 0x330($s0)
    lh $t4, 0x8E($sp)
    sll $t6, $t5, 9
    subu $t7, $t4, $t6
    addiu $t8, $t7, 0x2200
    sll $a1, $t8, 16
    sra $t9, $a1, 16
    sh $t8, 0x8E($sp)
    move $a1, $t9
    jal TurnY
     addiu $a0, $sp, 0x54
    addiu $a0, $sp, 0x54
    addiu $a1, $sp, 0x80
    jal TurnPoint
     addiu $a2, $sp, 0x74
    lw $t0, 0x1C($s0)
    lw $t1, 0x74($sp)
    lw $t3, 0x20($s0)
    addu $t2, $t0, $t1
    sw $t2, 0x1C($s0)
    lw $t5, 0x78($sp)
    lw $t6, 0x24($s0)
    addu $t4, $t3, $t5
    sw $t4, 0x20($s0)
    lw $t7, 0x7C($sp)
    nop
    addu $t8, $t6, $t7
    sw $t8, 0x24($s0)
2:
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal SegmentAlongGet
     nop
    lw $t3, 0x20($s0)
    lw $t5, 0x38($s0)
    lw $t0, 0x1C($s0)
    lw $t1, 0x34($s0)
    lw $t4, 0x24($s0)
    lw $t6, 0x3C($s0)
    lw $a1, 0x74($s0)
    subu $a0, $t3, $t5
    subu $t9, $zero, $v0
    subu $t2, $t0, $t1
    subu $t7, $t4, $t6
    slt $at, $a1, $a0
    sw $t9, 0x504($s0)
    sw $t2, 0x40($s0)
    sw $a0, 0x44($s0)
    beq $at, $zero, 3f
     sw $t7, 0x48($s0)
    sw $a1, 0x44($s0)
3:
    lw $v0, 0x44($s0)
    lui $v1, 0xFFC0                      # 0xFFC00000
    slt $at, $v0, $v1
    beq $at, $zero, 4f
     lui $t1, 0x7FFF                      # 0x7FFFFFFF
    sw $v1, 0x44($s0)
    move $v0, $v1
4:
    lui $at, 0x40                        # 0x00400001
    ori $at, $at, 0x1
    slt $at, $v0, $at
    bne $at, $zero, 5f
     ori $t1, $t1, 0xFFFF
    lui $t8, 0x40                        # 0x00400000
    sw $t8, 0x44($s0)
5:
    lw $at, 0x1C($s0)
    lw $t0, 0x20($s0)
    sw $at, 0x34($s0)
    lw $at, 0x24($s0)
    sw $t1, 0x74($s0)
    sw $at, 0x3C($s0)
    lw $at, 0x4A0($s0)
    sw $t0, 0x38($s0)
    sw $at, 0x4D0($s0)
    lw $at, 0x4A8($s0)
    lw $t3, 0x4A4($s0)
    sw $at, 0x4D8($s0)
    lw $at, 0x4AC($s0)
    lw $t4, 0x4B0($s0)
    sw $at, 0x4DC($s0)
    lw $at, 0x4B4($s0)
    lw $t7, 0x4BC($s0)
    sw $at, 0x4E4($s0)
    lw $at, 0x4B8($s0)
    lw $t9, 0x4C8($s0)
    sw $at, 0x4E8($s0)
    lw $at, 0x4C0($s0)
    lw $t0, 0x25C($s0)
    sw $at, 0x4F0($s0)
    lw $at, 0x4C4($s0)
    lbu $t1, 0x4($s0)
    sw $at, 0x4F4($s0)
    lw $at, 0x4CC($s0)
    sw $t3, 0x4D4($s0)
    sw $t4, 0x4E0($s0)
    sw $t7, 0x4EC($s0)
    sw $t9, 0x4F8($s0)
    sw $t0, 0x310($s0)
    beq $t1, $zero, 6f
     sw $at, 0x4FC($s0)
    addiu $t3, $t0, 0x6000
    sw $t3, 0x310($s0)
6:
    lh $a0, 0x2D8($s0)
    move $v0, $zero
    blez $a0, 8f
     nop
7:
    lw $v1, 0x310($s0)
    addiu $v0, $v0, 0x1
    sra $t5, $v1, 2
    slt $at, $v0, $a0
    subu $t4, $v1, $t5
    bne $at, $zero, 7b
     sw $t4, 0x310($s0)
8:
    lhu $t6, 0x2C6($s0)
    nop
    bne $t6, $zero, 9f
     nop
    lb $t7, 0x330($s0)
    li $at, 0x1
    bne $t7, $at, 9f
     nop
    lw $t8, 0x310($s0)
    lui $at, 0x5                         # 0x00050001
    ori $at, $at, 0x1
    slt $at, $t8, $at
    bne $at, $zero, 9f
     lui $t9, 0x5                         # 0x00050000
    sw $t9, 0x310($s0)
9:
    lh $t0, 0x2DA($s0)
    nop
    beq $t0, $zero, 11f
     lui $t1, %hi(menu_mode)
    lbu $t1, %lo(menu_mode)($t1)
    lw $v1, 0x310($s0)
    li $at, 0x1
    bne $t1, $at, 10f
     lui $t2, %hi(skill_game)
    lbu $t2, %lo(skill_game)($t2)
    lui $at, 0x4                         # 0x00040000
    bne $t2, $zero, 10f
     addu $t3, $v1, $at
    b 11f
     sw $t3, 0x310($s0)
10:
    lui $at, 0x3                         # 0x00030000
    addu $t5, $v1, $at
    sw $t5, 0x310($s0)
11:
    jal HitsSettle
     move $a0, $s0
    lbu $t4, 0x4($s0)
    nop
    beq $t4, $zero, 12f
     nop
    lb $v0, 0x52A($s0)
    li $at, 0x1
    bne $v0, $zero, 15f
     nop
12:
    lb $t6, 0x509($s0)
    lui $v1, %hi(place_speed_gain)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    lw $v1, %lo(place_speed_gain)($v1)
    lw $a0, 0x318($s0)
    nop
    subu $v0, $v1, $a0
    slti $at, $v0, 0x21
    bne $at, $zero, 13f
     slti $at, $v0, -0x30
    li $v0, 0x20
    slti $at, $v0, -0x30
13:
    beq $at, $zero, 14f
     nop
    li $v0, -0x30
14:
    lw $t9, 0x310($s0)
    addu $t8, $a0, $v0
    addu $t1, $t9, $t8
    sw $t8, 0x318($s0)
    b 20f
     sw $t1, 0x310($s0)
15:
    bne $v0, $at, 16f
     li $at, 0x2
    lw $t2, 0x310($s0)
    lui $at, 0x7                         # 0x00070000
    addu $t3, $t2, $at
    lb $v0, 0x52A($s0)
    sw $t3, 0x310($s0)
    li $at, 0x2
16:
    bne $v0, $at, 19f
     li $v1, 0x3
    lw $t5, 0x310($s0)
    li $v1, 0x3
    div $zero, $t5, $v1
    lb $v0, 0x52A($s0)
    bne $v1, $zero, 17f
     nop
    break 7
17:
    li $at, -0x1
    bne $v1, $at, 18f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 18f
     nop
    break 6
18:
    mflo $t4
    sw $t4, 0x310($s0)
    nop
    li $v1, 0x3
19:
    bne $v1, $v0, 20f
     nop
    lb $t6, 0x509($s0)
    nop
    beq $v1, $t6, 20f
     nop
    lw $v1, 0x310($s0)
    nop
    sra $t7, $v1, 4
    subu $t8, $v1, $t7
    sw $t8, 0x310($s0)
20:
    lbu $a0, 0x4($s0)
    nop
    beq $a0, $zero, 21f
     lui $t0, %hi(lap_count)
    lh $t0, %lo(lap_count)($t0)
    lb $t9, 0x508($s0)
    addiu $t1, $t0, -0x1
    slt $at, $t9, $t1
    bne $at, $zero, 21f
     lui $t2, %hi(course)
    lh $t2, %lo(course)($t2)
    lui $v1, %hi(course_info)
    sll $t3, $t2, 3
    addu $t3, $t3, $t2
    sll $t3, $t3, 3
    addu $v1, $v1, $t3
    lh $v1, %lo(course_info)($v1)
    lh $v0, 0x502($s0)
    addiu $t5, $v1, -0x14
    slt $at, $t5, $v0
    beq $at, $zero, 21f
     slt $at, $v0, $v1
    beq $at, $zero, 21f
     nop
    lw $t4, 0x25C($s0)
    lbu $a0, 0x4($s0)
    sw $t4, 0x310($s0)
21:
    lw $v0, 0x314($s0)
    lw $t6, 0x310($s0)
    nop
    subu $v1, $t6, $v0
    slti $at, $v1, 0xE01
    bne $at, $zero, 22f
     slti $at, $v1, -0xE00
    li $v1, 0xE00
    slti $at, $v1, -0xE00
22:
    beq $at, $zero, 23f
     nop
    li $v1, -0xE00
23:
    lw $t8, 0x2FC($s0)
    li $at, -0x801
    addu $t7, $v0, $v1
    and $t0, $t8, $at
    sw $t7, 0x314($s0)
    beq $a0, $zero, 24f
     sw $t0, 0x2FC($s0)
    jal ComputerMarkCheck
     move $a0, $s0
24:
    lh $v0, 0x578($s0)
    nop
    beq $v0, $zero, 25f
     addiu $t9, $v0, -0x1
    sh $t9, 0x578($s0)
25:
    lh $t1, 0x300($s0)
    lui $t9, %hi(rider_states)
    sll $t2, $t1, 2
    addu $t9, $t9, $t2
    lw $t9, %lo(rider_states)($t9)
    move $a0, $s0
    jalr $t9
     nop
    lw $t3, 0x2FC($s0)
    lui $at, 0xFDFF                      # 0xFDFFFFFF
    ori $at, $at, 0xFFFF
    and $t5, $t3, $at
    andi $t4, $t5, 0x2
    sb $zero, 0x517($s0)
    sb $zero, 0x57B($s0)
    sb $zero, 0x51A($s0)
    beq $t4, $zero, 26f
     sw $t5, 0x2FC($s0)
    li $at, -0x3
    and $t6, $t5, $at
    b 27f
     sw $t6, 0x2FC($s0)
26:
    sh $zero, 0x6C($s0)
    sh $zero, 0x6E($s0)
    sh $zero, 0x70($s0)
27:
    lw $t7, 0x2FC($s0)
    nop
    sll $t8, $t7, 12
    bgez $t8, 28f
     nop
    lhu $t0, 0x0($s0)
    li $a0, 0xB0
    multu $t0, $a0
    lui $v1, %hi(views)
    addiu $v1, $v1, %lo(views)
    li $t6, 0xFF
    mflo $t1
    addu $v0, $v1, $t1
    lh $t2, 0x8($v0)
    nop
    addiu $t9, $t2, 0x10
    sh $t9, 0x8($v0)
    lhu $t3, 0x0($s0)
    nop
    multu $t3, $a0
    mflo $t5
    addu $v0, $v1, $t5
    lh $t4, 0x8($v0)
    nop
    slti $at, $t4, 0x100
    bne $at, $zero, 29f
     nop
    b 29f
     sh $t6, 0x8($v0)
28:
    lhu $t7, 0x0($s0)
    li $a0, 0xB0
    multu $t7, $a0
    lui $v1, %hi(views)
    addiu $v1, $v1, %lo(views)
    mflo $t8
    addu $v0, $v1, $t8
    lh $t0, 0x8($v0)
    nop
    addiu $t1, $t0, -0x10
    sh $t1, 0x8($v0)
    lhu $t2, 0x0($s0)
    nop
    multu $t2, $a0
    mflo $t9
    addu $v0, $v1, $t9
    lh $t3, 0x8($v0)
    nop
    bgez $t3, 29f
     nop
    sh $zero, 0x8($v0)
29:
    lw $t5, 0x1C($s0)
    lw $t4, 0x34($s0)
    lw $t6, 0x24($s0)
    lw $t7, 0x3C($s0)
    subu $a3, $t5, $t4
    sra $a2, $a3, 31
    subu $t8, $t6, $t7
    sw $t8, 0x90($sp)
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x90($sp)
    sw $v0, 0x40($sp)
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $v1, 0x44($sp)
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x44($sp)
    lw $t6, 0x40($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t1, 0x20($s0)
    lw $t8, 0x40($s0)
    lw $t0, 0x48($s0)
    lh $a0, 0x2D4($s0)
    lui $at, 0xFFFA                      # 0xFFFA0000
    addu $t2, $t1, $at
    sw $v0, 0x29C($s0)
    sw $t2, 0x5C($s0)
    sw $t8, 0x2C8($s0)
    beq $a0, $zero, 30f
     sw $t0, 0x2CC($s0)
    addiu $t3, $a0, -0x1
    sh $t3, 0x2D4($s0)
30:
    lh $v0, 0x2DA($s0)
    li $t9, 0x7
    beq $v0, $zero, 31f
     lui $t0, %hi(scene_signal)
    mtc1 $zero, $f4
    li $t4, 0x7F
    slti $at, $v0, 0xDD
    sh $t9, 0x584($s0)
    sh $t4, 0x582($s0)
    bne $at, $zero, 31f
     swc1 $f4, 0x588($s0)
    li $t5, 0x2
    sh $t5, 0x604($s0)
    sb $zero, 0x608($s0)
31:
    lh $v0, 0x320($s0)
    lui $at, 0x40                        # 0x00403040
    beq $v0, $zero, 32f
     addiu $t6, $v0, -0x1
    sh $t6, 0x320($s0)
32:
    lw $t7, 0x2FC($s0)
    ori $at, $at, 0x3040
    and $t8, $t7, $at
    beq $t8, $zero, 33f
     nop
    sh $zero, 0x320($s0)
33:
    lw $t0, %lo(scene_signal)($t0)
    nop
    andi $t1, $t0, 0x1
    bne $t1, $zero, 35f
     lw $ra, 0x24($sp)
    lbu $v0, 0x519($s0)
    nop
    beq $v0, $zero, 34f
     addiu $t2, $v0, -0x1
    sb $t2, 0x519($s0)
34:
    lw $ra, 0x24($sp)
35:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 8008CF10 RiderBoardSound
# WHAT IT DOES: Chooses the sound of the board on the ground.
# HOW: The more the board stands across the way it moves, the lower the pitch;
#   the faster, the louder. The kind of ground picks the sound; some kinds set
#   the volume and pitch themselves, and one shakes the controller at speed.
# Entry: the rider. Exit: board_sound the sound, board_sound_volume its volume, board_sound_pitch its pitch,
#   rumble_time and rumble_pattern a shake.
.section .text.RiderBoardSound, "ax", @progbits
.globl RiderBoardSound
RiderBoardSound:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    lw $t7, 0x34($a0)
    lw $t6, 0x1C($a0)
    lw $t8, 0x24($a2)
    lw $t9, 0x3C($a2)
    sw $a2, 0x18($sp)
    subu $a0, $t6, $t7
    jal DirectionOfLine
     subu $a1, $t8, $t9
    lw $a2, 0x18($sp)
    li $t4, 0x1000
    lh $t0, 0x2EC($a2)
    li $t7, 0x800
    subu $v1, $v0, $t0
    andi $t1, $v1, 0xFFF
    sll $t2, $t1, 16
    sra $t3, $t2, 16
    slti $at, $t3, 0x801
    bne $at, $zero, 1f
     move $v1, $t3
    subu $v1, $t4, $t3
    sll $t5, $v1, 16
    sra $v1, $t5, 16
1:
    slti $at, $v1, 0x401
    bne $at, $zero, 2f
     li $t4, 0x7F
    subu $v1, $t7, $v1
    sll $t8, $v1, 16
    sra $v1, $t8, 16
2:
    subu $t0, $zero, $v1
    mtc1 $t0, $f4
    lui $at, %hi(D_800E1964)
    cvt.s.w $f6, $f4
    lwc1 $f11, %lo(D_800E1960)($at)      # 3.58398438f
    lwc1 $f10, %lo(D_800E1964)($at)      # 0f
    cvt.d.s $f8, $f6
    nop
    div.d $f16, $f8, $f10
    lw $t1, 0x29C($a2)
    nop
    sra $t2, $t1, 12
    sh $t2, 0x582($a2)
    lh $t3, 0x582($a2)
    nop
    slti $at, $t3, 0x80
    cvt.s.d $f18, $f16
    bne $at, $zero, 3f
     swc1 $f18, 0x588($a2)
    sh $t4, 0x582($a2)
3:
    lb $a0, 0x330($a2)
    jal GroundSprayKind
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    li $v1, 0x3
    li $a3, 0x1
    bne $v0, $a3, 4f
     sh $v1, 0x584($a2)
    mtc1 $zero, $f4
    li $t5, 0x1E
    li $t6, 0x7F
    sh $t5, 0x584($a2)
    sh $t6, 0x582($a2)
    swc1 $f4, 0x588($a2)
4:
    li $a1, 0x2
    bne $v0, $a1, 5f
     li $a0, 0x4
    sh $a0, 0x584($a2)
5:
    bne $v0, $v1, 6f
     li $a0, 0x4
    li $t7, 0x5
    sh $t7, 0x584($a2)
6:
    bne $v0, $a0, 8f
     nop
    lb $t8, 0x330($a2)
    li $at, 0xD
    bne $t8, $at, 7f
     sh $a0, 0x584($a2)
    lh $t0, 0x582($a2)
    li $t9, 0x6
    slti $at, $t0, 0x51
    bne $at, $zero, 7f
     sh $t9, 0x584($a2)
    sh $a1, 0x604($a2)
    sb $a3, 0x608($a2)
7:
    mtc1 $zero, $f6
    nop
    swc1 $f6, 0x588($a2)
8:
    lw $t1, 0x2FC($a2)
    nop
    sll $t2, $t1, 6
    bgez $t2, 9f
     lw $ra, 0x14($sp)
    sh $a0, 0x584($a2)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
