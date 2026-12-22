# The last of the camera's modes: planned shots that slide from one place to
# another, the ride past the riders, and two views that stand still. Each mode
# has a routine that sets it up; it runs the mode's own routine at once and
# leaves it in the camera to be run from the next frame on.

.set noreorder
.set noat
.set nomacro

# @routine 8006FDC0 CameraStillInit
# WHAT IT DOES: Starts the camera mode CameraSlideRun runs.
# HOW: Clears the tilt and the clock, sets the routine and runs it once.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraStillInit, "ax", @progbits
.globl CameraStillInit
CameraStillInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sh $zero, 0x8($t6)
    lw $t7, 0x0($v0)
    lui $t8, %hi(CameraSlideRun)
    sw $zero, 0x24($t7)
    lw $t9, 0x0($v0)
    addiu $t8, $t8, %lo(CameraSlideRun)
    sw $t8, 0x2C($t9)
    lw $t0, 0x0($v0)
    nop
    sh $zero, 0xA0($t0)
    lw $t1, 0x0($v0)
    nop
    lw $t9, 0x2C($t1)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006FE24 CameraShotInit
# WHAT IT DOES: Starts a planned shot.
# HOW: Clears the clock, sets CameraShotRun and runs it once. The mode's number
#   says which shot.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraShotInit, "ax", @progbits
.globl CameraShotInit
CameraShotInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $zero, 0x24($t6)
    lw $t7, 0x0($v0)
    lui $t9, %hi(CameraShotRun)
    sw $zero, 0x28($t7)
    lw $t8, 0x0($v0)
    addiu $t9, $t9, %lo(CameraShotRun)
    sh $zero, 0xA0($t8)
    lw $t0, 0x0($v0)
    nop
    sw $t9, 0x2C($t0)
    lw $t1, 0x0($v0)
    nop
    lw $t9, 0x2C($t1)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006FE88 CameraShotRun
# WHAT IT DOES: Moves the camera along a planned shot, looking at its rider.
# HOW: The eye goes in a straight line from one end to the other in the shot's
#   frames, by 64 bit products, and stays there. The place of listening goes
#   with it. The clock runs on after the end.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraShotRun, "ax", @progbits
.globl CameraShotRun
CameraShotRun:
    addiu $sp, $sp, -0x50
    sw $s0, 0x18($sp)
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lhu $t6, 0x2($t0)
    li $s2, 0x1C
    multu $t6, $s2
    lui $s1, %hi(camera_shots)
    addiu $s1, $s1, %lo(camera_shots)
    lh $v0, 0xA0($t0)
    mflo $t7
    addu $t1, $s1, $t7
    lh $v1, -0x1BE($t1)
    nop
    slt $at, $v1, $v0
    beq $at, $zero, 1f
     nop
    sll $v0, $v1, 16
    sra $t8, $v0, 16
    move $v0, $t8
1:
    lw $t9, -0x1B0($t1)
    lw $t2, -0x1BC($t1)
    sra $a2, $v0, 31
    subu $a1, $t9, $t2
    sra $a0, $a1, 31
    sw $a2, 0x28($sp)
    sw $v0, 0x2C($sp)
    jal __ll_mul
     move $a3, $v0
    lw $t6, 0x0($s0)
    move $a0, $v0
    lhu $t7, 0x2($t6)
    move $a1, $v1
    multu $t7, $s2
    mflo $t8
    addu $t9, $s1, $t8
    lh $a3, -0x1BE($t9)
    jal __ll_div
     sra $a2, $a3, 31
    lw $t0, 0x0($s0)
    nop
    lhu $t3, 0x2($t0)
    nop
    multu $t3, $s2
    mflo $t4
    addu $t5, $s1, $t4
    lw $t6, -0x1BC($t5)
    nop
    addu $t3, $t6, $v1
    sw $t3, 0x18($t0)
    lw $t4, 0x0($s0)
    lw $a3, 0x2C($sp)
    lhu $t5, 0x2($t4)
    lw $a2, 0x28($sp)
    multu $t5, $s2
    mflo $t6
    addu $t1, $s1, $t6
    lw $t8, -0x1AC($t1)
    lw $t9, -0x1B8($t1)
    nop
    subu $a1, $t8, $t9
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t3, 0x0($s0)
    move $a0, $v0
    lhu $t7, 0x2($t3)
    move $a1, $v1
    multu $t7, $s2
    mflo $t4
    addu $t5, $s1, $t4
    lh $a3, -0x1BE($t5)
    jal __ll_div
     sra $a2, $a3, 31
    lw $t0, 0x0($s0)
    nop
    lhu $t8, 0x2($t0)
    nop
    multu $t8, $s2
    mflo $t9
    addu $t2, $s1, $t9
    lw $t3, -0x1B8($t2)
    nop
    addu $t7, $t3, $v1
    sw $t7, 0x1C($t0)
    lw $t9, 0x0($s0)
    lw $a3, 0x2C($sp)
    lhu $t2, 0x2($t9)
    lw $a2, 0x28($sp)
    multu $t2, $s2
    mflo $t3
    addu $t1, $s1, $t3
    lw $t4, -0x1A8($t1)
    lw $t5, -0x1B4($t1)
    nop
    subu $a1, $t4, $t5
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x0($s0)
    move $a0, $v0
    lhu $t8, 0x2($t7)
    move $a1, $v1
    multu $t8, $s2
    mflo $t9
    addu $t2, $s1, $t9
    lh $a3, -0x1BE($t2)
    jal __ll_div
     sra $a2, $a3, 31
    lw $t0, 0x0($s0)
    li $a1, 0x60C
    lhu $t4, 0x2($t0)
    lui $a0, %hi(riders)
    multu $t4, $s2
    addiu $a0, $a0, %lo(riders)
    mflo $t5
    addu $t6, $s1, $t5
    lw $t7, -0x1B4($t6)
    nop
    addu $t3, $t7, $v1
    sw $t3, 0x20($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t5, 0x2($t0)
    nop
    multu $t5, $s2
    mflo $t6
    addu $t7, $s1, $t6
    lh $t8, -0x1C0($t7)
    nop
    multu $t8, $a1
    mflo $t9
    addu $t2, $a0, $t9
    lw $t3, 0x290($t2)
    nop
    sw $t3, 0xC($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t4, 0x2($t0)
    nop
    multu $t4, $s2
    mflo $t5
    addu $t6, $s1, $t5
    lh $t7, -0x1C0($t6)
    nop
    multu $t7, $a1
    mflo $t8
    addu $t9, $a0, $t8
    lw $t2, 0x294($t9)
    nop
    sw $t2, 0x10($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t3, 0x2($t0)
    nop
    multu $t3, $s2
    mflo $t4
    addu $t5, $s1, $t4
    lh $t6, -0x1C0($t5)
    nop
    multu $t6, $a1
    mflo $t7
    addu $t8, $a0, $t7
    lw $t9, 0x298($t8)
    nop
    sw $t9, 0x14($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t2, 0x18($t0)
    nop
    sw $t2, 0x94($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t3, 0x1C($t0)
    nop
    sw $t3, 0x98($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t4, 0x20($t0)
    nop
    sw $t4, 0x9C($t0)
    lw $t0, 0x0($s0)
    nop
    lh $t5, 0xA0($t0)
    nop
    addiu $t6, $t5, 0x1
    jal CameraViewByTarget
     sh $t6, 0xA0($t0)
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80070198 CameraCloseViewInit
# WHAT IT DOES: Starts a view that stands still, level, close by.
# HOW: Sets the turns, the eye and nearer, then CameraCloseViewRun, and runs it once.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraCloseViewInit, "ax", @progbits
.globl CameraCloseViewInit
CameraCloseViewInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sh $zero, 0x4($t6)
    lw $t7, 0x0($v0)
    lui $t0, 0x31                        # 0x00310000
    sh $zero, 0x6($t7)
    lw $t8, 0x0($v0)
    lui $t2, 0x90                        # 0x00900000
    sh $zero, 0x8($t8)
    lw $t9, 0x0($v0)
    lui $t4, 0x67                        # 0x00670000
    sw $zero, 0x18($t9)
    lw $t1, 0x0($v0)
    lui $t6, %hi(CameraCloseViewRun)
    sw $t0, 0x1C($t1)
    lw $t3, 0x0($v0)
    addiu $t6, $t6, %lo(CameraCloseViewRun)
    sw $t2, 0x20($t3)
    lw $t5, 0x0($v0)
    nop
    sw $t4, 0x24($t5)
    lw $t7, 0x0($v0)
    nop
    sw $t6, 0x2C($t7)
    lw $t8, 0x0($v0)
    nop
    lw $t9, 0x2C($t8)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007022C CameraCloseViewRun
# WHAT IT DOES: Runs the still view of CameraCloseViewInit.
# HOW: CameraViewByAngles turns the eye and the turns into the view.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraCloseViewRun, "ax", @progbits
.globl CameraCloseViewRun
CameraCloseViewRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal CameraViewByAngles
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007024C CameraSnowRideInit
# WHAT IT DOES: Starts the ride over the snow that comes down to the first rider.
# HOW: The eye begins at x 0, 0x1A00000 before the rider; the target is a little
#   above him and stays there. Sets CameraSnowRideRun and runs it once.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraSnowRideInit, "ax", @progbits
.globl CameraSnowRideInit
CameraSnowRideInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $zero, 0x18($t6)
    lw $t7, 0x0($v0)
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    sw $zero, 0x1C($t7)
    lw $t8, 0x24($v1)
    lw $t0, 0x0($v0)
    lui $at, 0xFE60                      # 0xFE600000
    addu $t9, $t8, $at
    sw $t9, 0x20($t0)
    lw $t2, 0x0($v0)
    lw $t1, 0x1C($v1)
    lui $at, 0xF                         # 0x000F0000
    sw $t1, 0xC($t2)
    lw $t3, 0x20($v1)
    lw $t5, 0x0($v0)
    addu $t4, $t3, $at
    sw $t4, 0x10($t5)
    lw $t7, 0x0($v0)
    lw $t6, 0x24($v1)
    lui $t1, 0x1                         # 0x00010000
    sw $t6, 0x14($t7)
    lw $t8, 0x0($v0)
    lui $t3, %hi(CameraSnowRideRun)
    sh $zero, 0xA0($t8)
    lw $t9, 0x0($v0)
    addiu $t3, $t3, %lo(CameraSnowRideRun)
    sw $zero, 0x24($t9)
    lw $t0, 0x0($v0)
    nop
    sw $zero, 0x28($t0)
    lw $t2, 0x0($v0)
    nop
    sw $t1, 0xA4($t2)
    lw $t4, 0x0($v0)
    nop
    sw $t3, 0x2C($t4)
    lw $t5, 0x0($v0)
    nop
    lw $t9, 0x2C($t5)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007031C CameraSnowRideRun
# WHAT IT DOES: Runs the ride over the snow: forward, faster and faster, down
#   from a height to just above the ground.
# HOW: The height falls by a quarter of a sine wave in 64 frames. The speed
#   grows to 0x80000. The ground's height under the eye is added each frame.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraSnowRideRun, "ax", @progbits
.globl CameraSnowRideRun
CameraSnowRideRun:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $v1, 0x0($s0)
    sw $ra, 0x1C($sp)
    lh $a0, 0xA0($v1)
    nop
    slti $at, $a0, 0x400
    beq $at, $zero, 1f
     addiu $t6, $a0, 0x10
    sh $t6, 0xA0($v1)
    lw $t7, 0x0($s0)
    nop
    lh $a0, 0xA0($t7)
    nop
1:
    jal Sine
     nop
    subu $t8, $zero, $v0
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    lw $t1, 0x0($s0)
    sll $t9, $t9, 10
    lui $at, 0xC0                        # 0x00C00000
    addu $t0, $t9, $at
    sw $t0, 0xA8($t1)
    lw $v1, 0x0($s0)
    lui $at, 0x8                         # 0x00080000
    lw $a3, 0xA4($v1)
    nop
    slt $at, $a3, $at
    beq $at, $zero, 2f
     ori $at, $zero, 0x8000
    addu $t2, $a3, $at
    sw $t2, 0xA4($v1)
    lw $v1, 0x0($s0)
    nop
    lw $a3, 0xA4($v1)
    nop
2:
    lw $t3, 0x20($v1)
    move $a0, $zero
    addu $t4, $t3, $a3
    sw $t4, 0x20($v1)
    lw $v1, 0x0($s0)
    nop
    lw $a1, 0x18($v1)
    lw $a2, 0x20($v1)
    jal GroundCellFind
     nop
    lw $v1, 0x0($s0)
    sll $a0, $v0, 16
    sra $t5, $a0, 16
    lw $a1, 0x18($v1)
    lw $a2, 0x20($v1)
    jal GroundHeight
     move $a0, $t5
    lw $v1, 0x0($s0)
    lui $at, 0xE                         # 0x000E0000
    lw $t6, 0xA8($v1)
    nop
    addu $t7, $v0, $t6
    addu $t8, $t7, $at
    jal CameraViewByTarget
     sw $t8, 0x1C($v1)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8007042C CameraHighViewInit
# WHAT IT DOES: Starts a second view that stands still, higher and tilted down.
# HOW: As CameraCloseViewInit with its own numbers, and CameraHighViewRun.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraHighViewInit, "ax", @progbits
.globl CameraHighViewInit
CameraHighViewInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t7, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x70
    sh $t6, 0x4($t7)
    lw $t8, 0x0($v0)
    lui $t1, 0x49                        # 0x00490000
    sh $zero, 0x6($t8)
    lw $t9, 0x0($v0)
    lui $t3, 0x90                        # 0x00900000
    sh $zero, 0x8($t9)
    lw $t0, 0x0($v0)
    lui $t5, 0x50                        # 0x00500000
    sw $zero, 0x18($t0)
    lw $t2, 0x0($v0)
    lui $t7, %hi(CameraHighViewRun)
    sw $t1, 0x1C($t2)
    lw $t4, 0x0($v0)
    addiu $t7, $t7, %lo(CameraHighViewRun)
    sw $t3, 0x20($t4)
    lw $t6, 0x0($v0)
    nop
    sw $t5, 0x24($t6)
    lw $t8, 0x0($v0)
    nop
    sw $t7, 0x2C($t8)
    lw $t9, 0x0($v0)
    nop
    lw $t9, 0x2C($t9)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800704C4 CameraHighViewRun
# WHAT IT DOES: Runs the still view of CameraHighViewInit.
# HOW: CameraViewByAngles turns the eye and the turns into the view.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraHighViewRun, "ax", @progbits
.globl CameraHighViewRun
CameraHighViewRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal CameraViewByAngles
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
