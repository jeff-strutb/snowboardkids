# The four cameras: choosing a mode, running them, and working out what a
# camera sees from where it is and what it looks at.

.set noreorder
.set noat
.set nomacro

# @routine 8006D520 CameraSetMode
# WHAT IT DOES: Gives a camera a new mode, but not during a replay.
# HOW: Sets the mode and the routine that starts it, run with the next frame.
# Entry: the camera, the mode. Exit: nothing.
.section .text.CameraSetMode, "ax", @progbits
.globl CameraSetMode
CameraSetMode:
    lui $t8, %hi(replay_on)
    lbu $t8, %lo(replay_on)($t8)
    sw $a0, 0x0($sp)
    andi $t6, $a0, 0xFFFF
    sw $a1, 0x4($sp)
    bne $t8, $zero, 1f
     andi $t7, $a1, 0xFFFF
    sll $t9, $t6, 2
    subu $t9, $t9, $t6
    sll $t9, $t9, 2
    subu $t9, $t9, $t6
    lui $t0, %hi(cameras)
    addiu $t0, $t0, %lo(cameras)
    sll $t9, $t9, 4
    addu $v0, $t9, $t0
    sll $t1, $t7, 2
    lui $t2, %hi(camera_mode_starts)
    sh $t7, 0x2($v0)
    addu $t2, $t2, $t1
    lw $t2, %lo(camera_mode_starts)($t2)
    nop
    sw $t2, 0x2C($v0)
1:
    jr $ra
     nop

# @routine 8006D580 CameraForceMode
# WHAT IT DOES: Gives a camera a new mode, in a replay too.
# HOW: Sets the mode and the routine that starts it.
# Entry: the camera, the mode. Exit: nothing.
.section .text.CameraForceMode, "ax", @progbits
.globl CameraForceMode
CameraForceMode:
    andi $t6, $a0, 0xFFFF
    sll $t8, $t6, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 2
    subu $t8, $t8, $t6
    lui $t9, %hi(cameras)
    andi $t7, $a1, 0xFFFF
    addiu $t9, $t9, %lo(cameras)
    sll $t8, $t8, 4
    addu $v0, $t8, $t9
    sll $t0, $t7, 2
    lui $t1, %hi(camera_mode_starts)
    sh $t7, 0x2($v0)
    addu $t1, $t1, $t0
    lw $t1, %lo(camera_mode_starts)($t1)
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    jr $ra
     sw $t1, 0x2C($v0)

# @routine 8006D5CC CameraResetAll
# WHAT IT DOES: Clears the cameras: mode 0, one for each rider.
# HOW: Clears the first and copies it over the other three. During a replay
#   the mode is left as it is, since CameraSetMode does nothing then.
# Entry: nothing. Exit: nothing.
.section .text.CameraResetAll, "ax", @progbits
.globl CameraResetAll
CameraResetAll:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a0, $zero
    jal CameraSetMode
     move $a1, $zero
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    lui $t6, %hi(cameras+0xB0)
    sb $zero, 0xAC($v0)
    sh $zero, 0x4($v0)
    sh $zero, 0x6($v0)
    sh $zero, 0x8($v0)
    sw $zero, 0x18($v0)
    sw $zero, 0x1C($v0)
    sw $zero, 0x20($v0)
    sw $zero, 0x24($v0)
    sw $zero, 0x28($v0)
    addiu $t6, $t6, %lo(cameras+0xB0)
    move $t9, $v0
    addiu $t8, $v0, 0xA8
1:
    lw $at, 0x0($t9)
    addiu $t9, $t9, 0xC
    sw $at, 0x0($t6)
    lw $at, -0x8($t9)
    addiu $t6, $t6, 0xC
    sw $at, -0x8($t6)
    lw $at, -0x4($t9)
    bne $t9, $t8, 1b
     sw $at, -0x4($t6)
    lw $at, 0x0($t9)
    lui $t0, %hi(cameras+0x160)
    sw $at, 0x0($t6)
    lw $t8, 0x4($t9)
    addiu $t0, $t0, %lo(cameras+0x160)
    move $t3, $v0
    addiu $t2, $v0, 0xA8
    sw $t8, 0x4($t6)
2:
    lw $at, 0x0($t3)
    addiu $t3, $t3, 0xC
    sw $at, 0x0($t0)
    lw $at, -0x8($t3)
    addiu $t0, $t0, 0xC
    sw $at, -0x8($t0)
    lw $at, -0x4($t3)
    bne $t3, $t2, 2b
     sw $at, -0x4($t0)
    lw $at, 0x0($t3)
    lui $t4, %hi(cameras+0x210)
    sw $at, 0x0($t0)
    lw $t2, 0x4($t3)
    addiu $t4, $t4, %lo(cameras+0x210)
    move $t8, $v0
    addiu $t7, $v0, 0xA8
    sw $t2, 0x4($t0)
3:
    lw $at, 0x0($t8)
    addiu $t8, $t8, 0xC
    sw $at, 0x0($t4)
    lw $at, -0x8($t8)
    addiu $t4, $t4, 0xC
    sw $at, -0x8($t4)
    lw $at, -0x4($t8)
    bne $t8, $t7, 3b
     sw $at, -0x4($t4)
    lw $at, 0x0($t8)
    li $t9, 0x1
    sw $at, 0x0($t4)
    lw $t7, 0x4($t8)
    li $t6, 0x2
    sw $t7, 0x4($t4)
    lw $ra, 0x14($sp)
    li $t1, 0x3
    sh $zero, 0x0($v0)
    sh $t9, 0xB0($v0)
    sh $t6, 0x160($v0)
    sh $t1, 0x210($v0)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006D700 CameraRunAll
# WHAT IT DOES: Runs the cameras of all who ride.
# HOW: Each routine finds its camera in current_camera.
# Entry: nothing. Exit: nothing.
.section .text.CameraRunAll, "ax", @progbits
.globl CameraRunAll
CameraRunAll:
    addiu $sp, $sp, -0x28
    sw $s3, 0x20($sp)
    lui $s3, %hi(rider_count)
    addiu $s3, $s3, %lo(rider_count)
    lb $t6, 0x0($s3)
    sw $s0, 0x14($sp)
    sw $ra, 0x24($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    blez $t6, 2f
     move $s0, $zero
    lui $s1, %hi(cameras)
    lui $s2, %hi(current_camera)
    addiu $s2, $s2, %lo(current_camera)
    addiu $s1, $s1, %lo(cameras)
1:
    sw $s1, 0x0($s2)
    lw $t9, 0x2C($s1)
    nop
    jalr $t9
     nop
    lb $t8, 0x0($s3)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t8
    bne $at, $zero, 1b
     addiu $s1, $s1, 0xB0
2:
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8006D780 CameraRunOne
# WHAT IT DOES: Runs one camera.
# HOW: Puts it in current_camera and calls its routine.
# Entry: the camera's number. Exit: nothing.
.section .text.CameraRunOne, "ax", @progbits
.globl CameraRunOne
CameraRunOne:
    sll $t6, $a0, 2
    subu $t6, $t6, $a0
    sll $t6, $t6, 2
    subu $t6, $t6, $a0
    lui $t7, %hi(cameras)
    lui $v0, %hi(current_camera)
    addiu $t7, $t7, %lo(cameras)
    sll $t6, $t6, 4
    addiu $v0, $v0, %lo(current_camera)
    addiu $sp, $sp, -0x18
    addu $t8, $t6, $t7
    sw $ra, 0x14($sp)
    sw $t8, 0x0($v0)
    lw $t9, 0x2C($t8)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006D7D4 CameraViewByAngles
# WHAT IT DOES: Works out the view of a camera that knows its pitch and yaw.
# HOW: The view turns by minus both angles; its place is the eye, moved
#   forward by nearer along the way it looks, taken negative. The forward
#   turn also gives the matrix for flat things.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraViewByAngles, "ax", @progbits
.globl CameraViewByAngles
CameraViewByAngles:
    addiu $sp, $sp, -0x60
    sw $s0, 0x18($sp)
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $v0, 0x0($s0)
    sw $ra, 0x1C($sp)
    lh $a2, 0x6($v0)
    lh $a1, 0x4($v0)
    subu $a2, $zero, $a2
    subu $a1, $zero, $a1
    sll $t6, $a1, 16
    sll $t8, $a2, 16
    sra $a2, $t8, 16
    sra $a1, $t6, 16
    jal TurnYX
     addiu $a0, $v0, 0x30
    lw $v0, 0x0($s0)
    sw $zero, 0x54($sp)
    sw $zero, 0x58($sp)
    lw $t0, 0x24($v0)
    addiu $a0, $sp, 0x28
    subu $t1, $zero, $t0
    sw $t1, 0x5C($sp)
    lh $a2, 0x6($v0)
    lh $a1, 0x4($v0)
    jal TurnXY
     nop
    addiu $a0, $sp, 0x28
    addiu $a1, $sp, 0x54
    jal TurnPoint
     addiu $a2, $sp, 0x48
    lw $v0, 0x0($s0)
    lw $t2, 0x48($sp)
    lw $t3, 0x18($v0)
    addiu $a0, $sp, 0x28
    subu $t4, $t2, $t3
    sw $t4, 0x44($v0)
    lw $v0, 0x0($s0)
    lw $t5, 0x4C($sp)
    lw $t6, 0x1C($v0)
    nop
    subu $t7, $t5, $t6
    sw $t7, 0x48($v0)
    lw $v0, 0x0($s0)
    lw $t8, 0x50($sp)
    lw $t9, 0x20($v0)
    nop
    subu $t0, $t8, $t9
    sw $t0, 0x4C($v0)
    lw $a1, 0x0($s0)
    jal MatrixFromXform
     addiu $a1, $a1, 0x50
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8006D8B4 CameraViewByTarget
# WHAT IT DOES: Works out the view of a camera that looks at its target.
# HOW: Takes sine and cosine straight from the distances, 0x40000 above the
#   target, and multiplies the two turns. With the signs of the sines changed
#   the same turns make the way back, whose middle row is the camera's up:
#   the eye is moved along it by raise. The place in the matrix for flat
#   things is never set, only its turn.
# Entry: the camera in current_camera. Exit: nothing; its pitch and yaw are set.
.section .text.CameraViewByTarget, "ax", @progbits
.globl CameraViewByTarget
CameraViewByTarget:
    addiu $sp, $sp, -0xF0
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal XformClear
     addiu $a0, $sp, 0xB4
    jal XformClear
     addiu $a0, $sp, 0x94
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    lui $at, 0x4                         # 0x00040000
    lw $t8, 0x1C($t0)
    lw $t9, 0x10($t0)
    lw $t6, 0x18($t0)
    lw $t7, 0xC($t0)
    subu $t4, $t8, $t9
    addu $t5, $t4, $at
    sw $t5, 0xE8($sp)
    subu $v0, $t6, $t7
    lw $t7, 0x14($t0)
    lw $t6, 0x20($t0)
    sra $a2, $v0, 31
    subu $t8, $t6, $t7
    sw $t8, 0xE4($sp)
    sw $a2, 0x50($sp)
    move $a0, $a2
    sw $v0, 0xEC($sp)
    sw $v0, 0x54($sp)
    move $a1, $v0
    jal __ll_mul
     move $a3, $v0
    lw $a3, 0xE4($sp)
    sw $v0, 0x58($sp)
    sra $a2, $a3, 31
    sw $a2, 0x48($sp)
    move $a0, $a2
    sw $v1, 0x5C($sp)
    sw $a3, 0x4C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t5, 0x5C($sp)
    lw $t4, 0x58($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    sra $a2, $v0, 31
    sw $v0, 0xE0($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x44($sp)
    move $a1, $v0
    jal __ll_mul
     move $a3, $v0
    lw $a3, 0xE8($sp)
    sw $v0, 0x58($sp)
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v1, 0x5C($sp)
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x5C($sp)
    lw $t8, 0x58($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $a3, 0xE8($sp)
    lw $a2, 0xE0($sp)
    sw $v0, 0xDC($sp)
    move $a0, $zero
    move $a1, $zero
    jal DirectionBetween
     subu $a3, $zero, $a3
    lw $t5, 0x0($s0)
    nop
    sh $v0, 0x4($t5)
    lw $t4, 0xDC($sp)
    nop
    beq $t4, $zero, 1f
     lw $a2, 0xEC($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    li $a2, 0x0
    jal __ll_mul
     li $a3, 0x1000
    lw $a3, 0xDC($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a1, 0xE0($sp)
    sw $v1, 0xD4($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $a1, 0xD4($sp)
    sh $v1, 0xBC($sp)
    subu $t4, $zero, $a1
    sh $t4, 0xC2($sp)
    sh $v1, 0xC4($sp)
    sh $a1, 0xBE($sp)
    lw $a2, 0xEC($sp)
1:
    lw $a3, 0xE4($sp)
    move $a0, $zero
    jal DirectionBetween
     move $a1, $zero
    lw $t8, 0x0($s0)
    subu $t6, $zero, $v0
    sh $t6, 0x6($t8)
    lw $t9, 0xE0($sp)
    lw $a0, 0x50($sp)
    beq $t9, $zero, 2f
     li $a2, 0x0
    lw $a1, 0x54($sp)
    sra $t4, $t9, 31
    sw $t4, 0x40($sp)
    li $a3, 0x1000
    jal __ll_mul
     sw $t9, 0x44($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    sw $v1, 0xD4($sp)
    li $a2, 0x0
    jal __ll_mul
     li $a3, 0x1000
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t6, 0xD4($sp)
    sh $v1, 0x94($sp)
    subu $t8, $zero, $t6
    sh $t8, 0xA0($sp)
    sh $v1, 0xA4($sp)
    sh $t6, 0x98($sp)
2:
    move $a2, $zero
    addiu $v1, $sp, 0x94
    addiu $a1, $sp, 0xBA
3:
    move $a0, $zero
    addiu $v0, $sp, 0xB4
4:
    lh $t9, 0xC($v0)
    lh $t4, 0x4($v1)
    lh $t6, 0x0($v1)
    multu $t9, $t4
    lh $t8, 0x0($v0)
    addiu $v0, $v0, 0x2
    mflo $t5
    bgez $t5, 5f
     sra $t7, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t7, $at, 12
5:
    multu $t6, $t8
    lh $t8, 0x4($v0)
    lh $t6, 0x2($v1)
    mflo $t9
    bgez $t9, 6f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
6:
    multu $t6, $t8
    addu $t5, $t7, $t4
    sll $t8, $a2, 2
    lw $t6, 0x0($s0)
    subu $t8, $t8, $a2
    sll $t8, $t8, 1
    mflo $t9
    bgez $t9, 7f
     sra $t7, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t7, $at, 12
7:
    addu $t4, $t5, $t7
    addu $t9, $t6, $t8
    addu $t5, $t9, $a0
    addiu $a0, $a0, 0x2
    bne $v0, $a1, 4b
     sh $t4, 0x30($t5)
    addiu $a2, $a2, 0x1
    slti $at, $a2, 0x3
    bne $at, $zero, 3b
     addiu $v1, $v1, 0x6
    lh $t7, 0xBE($sp)
    li $v0, -0x1
    multu $t7, $v0
    lh $t8, 0xC2($sp)
    lh $t4, 0x98($sp)
    lh $t7, 0xA0($sp)
    addiu $t1, $sp, 0x74
    addiu $t0, $sp, 0xB4
    addiu $t3, $sp, 0xC6
    addiu $a3, $sp, 0x9A
    mflo $t6
    sh $t6, 0xBE($sp)
    nop
    multu $t8, $v0
    mflo $t9
    sh $t9, 0xC2($sp)
    nop
    multu $t4, $v0
    mflo $t5
    sh $t5, 0x98($sp)
    nop
    multu $t7, $v0
    mflo $t6
    sh $t6, 0xA0($sp)
    nop
8:
    lh $a0, 0x4($t0)
    lh $a1, 0x0($t0)
    lh $a2, 0x2($t0)
    move $v1, $t1
    addiu $v0, $sp, 0x94
9:
    lh $t8, 0xC($v0)
    lh $t5, 0x0($v0)
    multu $t8, $a0
    addiu $v0, $v0, 0x2
    addiu $v1, $v1, 0x2
    mflo $t9
    bgez $t9, 10f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
10:
    multu $a1, $t5
    lh $t9, 0x4($v0)
    mflo $t7
    bgez $t7, 11f
     sra $t6, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t6, $at, 12
11:
    multu $a2, $t9
    addu $t8, $t4, $t6
    mflo $t5
    bgez $t5, 12f
     sra $t7, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t7, $at, 12
12:
    addu $t4, $t8, $t7
    bne $v0, $a3, 9b
     sh $t4, -0x2($v1)
    addiu $t0, $t0, 0x6
    bne $t0, $t3, 8b
     addiu $t1, $t1, 0x6
    lw $t9, 0x0($s0)
    lh $a1, 0x7A($sp)
    lw $a3, 0x28($t9)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     lui $a3, 0x1                         # 0x00010000
    lw $t0, 0x0($s0)
    nop
    lw $t5, 0x18($t0)
    nop
    addu $t7, $v1, $t5
    subu $t9, $zero, $t7
    sw $t9, 0x44($t0)
    lw $t6, 0x0($s0)
    lh $a1, 0x7C($sp)
    lw $a3, 0x28($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     lui $a3, 0x1                         # 0x00010000
    lw $t0, 0x0($s0)
    nop
    lw $t5, 0x1C($t0)
    nop
    addu $t7, $v1, $t5
    subu $t9, $zero, $t7
    sw $t9, 0x48($t0)
    lw $t6, 0x0($s0)
    lh $a1, 0x7E($sp)
    lw $a3, 0x28($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     lui $a3, 0x1                         # 0x00010000
    lw $t0, 0x0($s0)
    addiu $a0, $sp, 0x74
    lw $t8, 0x20($t0)
    nop
    addu $t7, $v1, $t8
    subu $t9, $zero, $t7
    sw $t9, 0x4C($t0)
    lw $a1, 0x0($s0)
    jal MatrixFromXform
     addiu $a1, $a1, 0x50
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xF0

# @routine 8006DDB4 CameraViewByTargetChase
# WHAT IT DOES: The same as CameraViewByTarget, for the camera behind a rider.
# HOW: A copy of it, step for step.
# Entry: the camera in current_camera. Exit: nothing; its pitch and yaw are set.
.section .text.CameraViewByTargetChase, "ax", @progbits
.globl CameraViewByTargetChase
CameraViewByTargetChase:
    addiu $sp, $sp, -0x108
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal XformClear
     addiu $a0, $sp, 0xB4
    jal XformClear
     addiu $a0, $sp, 0x94
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    lui $at, 0x4                         # 0x00040000
    lw $t8, 0x1C($t0)
    lw $t9, 0x10($t0)
    lw $t6, 0x18($t0)
    lw $t7, 0xC($t0)
    subu $t4, $t8, $t9
    addu $t5, $t4, $at
    sw $t5, 0xE8($sp)
    subu $v0, $t6, $t7
    lw $t7, 0x14($t0)
    lw $t6, 0x20($t0)
    sra $a2, $v0, 31
    subu $t8, $t6, $t7
    sw $t8, 0xE4($sp)
    sw $a2, 0x50($sp)
    move $a0, $a2
    sw $v0, 0xEC($sp)
    sw $v0, 0x54($sp)
    move $a1, $v0
    jal __ll_mul
     move $a3, $v0
    lw $a3, 0xE4($sp)
    sw $v0, 0x58($sp)
    sra $a2, $a3, 31
    sw $a2, 0x48($sp)
    move $a0, $a2
    sw $v1, 0x5C($sp)
    sw $a3, 0x4C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t5, 0x5C($sp)
    lw $t4, 0x58($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    sra $a2, $v0, 31
    sw $v0, 0xE0($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x44($sp)
    move $a1, $v0
    jal __ll_mul
     move $a3, $v0
    lw $a3, 0xE8($sp)
    sw $v0, 0x58($sp)
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v1, 0x5C($sp)
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x5C($sp)
    lw $t8, 0x58($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $a3, 0xE8($sp)
    lw $a2, 0xE0($sp)
    sw $v0, 0xDC($sp)
    move $a0, $zero
    move $a1, $zero
    jal DirectionBetween
     subu $a3, $zero, $a3
    lw $t5, 0x0($s0)
    nop
    sh $v0, 0x4($t5)
    lw $t4, 0xDC($sp)
    nop
    beq $t4, $zero, 1f
     lw $a2, 0xEC($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    li $a2, 0x0
    jal __ll_mul
     li $a3, 0x1000
    lw $a3, 0xDC($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a1, 0xE0($sp)
    sw $v1, 0xD4($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $a1, 0xD4($sp)
    sh $v1, 0xBC($sp)
    subu $t4, $zero, $a1
    sh $t4, 0xC2($sp)
    sh $v1, 0xC4($sp)
    sh $a1, 0xBE($sp)
    lw $a2, 0xEC($sp)
1:
    lw $a3, 0xE4($sp)
    move $a0, $zero
    jal DirectionBetween
     move $a1, $zero
    lw $t8, 0x0($s0)
    subu $t6, $zero, $v0
    sh $t6, 0x6($t8)
    lw $t9, 0xE0($sp)
    lw $a0, 0x50($sp)
    beq $t9, $zero, 2f
     li $a2, 0x0
    lw $a1, 0x54($sp)
    sra $t4, $t9, 31
    sw $t4, 0x40($sp)
    li $a3, 0x1000
    jal __ll_mul
     sw $t9, 0x44($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    sw $v1, 0xD4($sp)
    li $a2, 0x0
    jal __ll_mul
     li $a3, 0x1000
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t6, 0xD4($sp)
    sh $v1, 0x94($sp)
    subu $t8, $zero, $t6
    sh $t8, 0xA0($sp)
    sh $v1, 0xA4($sp)
    sh $t6, 0x98($sp)
2:
    move $a2, $zero
    addiu $v1, $sp, 0x94
    addiu $a1, $sp, 0xBA
3:
    move $a0, $zero
    addiu $v0, $sp, 0xB4
4:
    lh $t9, 0xC($v0)
    lh $t4, 0x4($v1)
    lh $t6, 0x0($v1)
    multu $t9, $t4
    lh $t8, 0x0($v0)
    addiu $v0, $v0, 0x2
    mflo $t5
    bgez $t5, 5f
     sra $t7, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t7, $at, 12
5:
    multu $t6, $t8
    lh $t8, 0x4($v0)
    lh $t6, 0x2($v1)
    mflo $t9
    bgez $t9, 6f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
6:
    multu $t6, $t8
    addu $t5, $t7, $t4
    sll $t8, $a2, 2
    lw $t6, 0x0($s0)
    subu $t8, $t8, $a2
    sll $t8, $t8, 1
    mflo $t9
    bgez $t9, 7f
     sra $t7, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t7, $at, 12
7:
    addu $t4, $t5, $t7
    addu $t9, $t6, $t8
    addu $t5, $t9, $a0
    addiu $a0, $a0, 0x2
    bne $v0, $a1, 4b
     sh $t4, 0x30($t5)
    addiu $a2, $a2, 0x1
    slti $at, $a2, 0x3
    bne $at, $zero, 3b
     addiu $v1, $v1, 0x6
    lh $t7, 0xBE($sp)
    li $v0, -0x1
    multu $t7, $v0
    lh $t8, 0xC2($sp)
    lh $t4, 0x98($sp)
    lh $t7, 0xA0($sp)
    addiu $t1, $sp, 0x74
    addiu $t0, $sp, 0xB4
    addiu $t3, $sp, 0xC6
    addiu $a3, $sp, 0x9A
    mflo $t6
    sh $t6, 0xBE($sp)
    nop
    multu $t8, $v0
    mflo $t9
    sh $t9, 0xC2($sp)
    nop
    multu $t4, $v0
    mflo $t5
    sh $t5, 0x98($sp)
    nop
    multu $t7, $v0
    mflo $t6
    sh $t6, 0xA0($sp)
    nop
8:
    lh $a0, 0x4($t0)
    lh $a1, 0x0($t0)
    lh $a2, 0x2($t0)
    move $v1, $t1
    addiu $v0, $sp, 0x94
9:
    lh $t8, 0xC($v0)
    lh $t5, 0x0($v0)
    multu $t8, $a0
    addiu $v0, $v0, 0x2
    addiu $v1, $v1, 0x2
    mflo $t9
    bgez $t9, 10f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
10:
    multu $a1, $t5
    lh $t9, 0x4($v0)
    mflo $t7
    bgez $t7, 11f
     sra $t6, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t6, $at, 12
11:
    multu $a2, $t9
    addu $t8, $t4, $t6
    mflo $t5
    bgez $t5, 12f
     sra $t7, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t7, $at, 12
12:
    addu $t4, $t8, $t7
    bne $v0, $a3, 9b
     sh $t4, -0x2($v1)
    addiu $t0, $t0, 0x6
    bne $t0, $t3, 8b
     addiu $t1, $t1, 0x6
    lw $t9, 0x0($s0)
    lh $a1, 0x7A($sp)
    lw $a3, 0x28($t9)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     lui $a3, 0x1                         # 0x00010000
    lw $t0, 0x0($s0)
    nop
    lw $t5, 0x18($t0)
    nop
    addu $t7, $v1, $t5
    subu $t9, $zero, $t7
    sw $t9, 0x44($t0)
    lw $t6, 0x0($s0)
    lh $a1, 0x7C($sp)
    lw $a3, 0x28($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     lui $a3, 0x1                         # 0x00010000
    lw $t0, 0x0($s0)
    nop
    lw $t5, 0x1C($t0)
    nop
    addu $t7, $v1, $t5
    subu $t9, $zero, $t7
    sw $t9, 0x48($t0)
    lw $t6, 0x0($s0)
    lh $a1, 0x7E($sp)
    lw $a3, 0x28($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     lui $a3, 0x1                         # 0x00010000
    lw $t0, 0x0($s0)
    addiu $a0, $sp, 0x74
    lw $t8, 0x20($t0)
    nop
    addu $t7, $v1, $t8
    subu $t9, $zero, $t7
    sw $t9, 0x4C($t0)
    lw $a1, 0x0($s0)
    jal MatrixFromXform
     addiu $a1, $a1, 0x50
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x108
