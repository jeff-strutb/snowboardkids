# The camera of a cutscene. Each of its values goes to a new one within a
# number of frames, slowing down over the last sixteen.

.set noreorder
.set noat
.set nomacro

# @routine 860B5B30 CutsceneCameraLock
# WHAT IT DOES: Fixes the camera's height or lets it go.
# HOW: Sets the mark.
# Entry: the camera, 1 or 0. Exit: nothing.
.section .text.CutsceneCameraLock, "ax", @progbits
.globl CutsceneCameraLock
CutsceneCameraLock:
    jr $ra
     sb $a1, 0x71($a0)

# @routine 860B5B38 CutsceneCameraMake
# WHAT IT DOES: Makes a camera.
# HOW: Takes memory for it and clears it.
# Entry: the view it is for. Exit: the camera.
.section .text.CutsceneCameraMake, "ax", @progbits
.globl CutsceneCameraMake
CutsceneCameraMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    li $a0, 0x74
    sw $ra, 0x18($sp)
    jal TaskGetBlock
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    addu $a0, $s0, $zero
    jal CutsceneCameraInit
     andi $a1, $s1, 0xFFFF
    addu $v0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B5B7C CutsceneCameraInit
# WHAT IT DOES: Clears a camera.
# HOW: Sets all to 0 but the view; the matrix is left.
# Entry: the camera, the view. Exit: nothing.
.section .text.CutsceneCameraInit, "ax", @progbits
.globl CutsceneCameraInit
CutsceneCameraInit:
    sh $zero, 0x20($a0)
    sh $zero, 0x22($a0)
    sh $zero, 0x24($a0)
    sh $zero, 0x26($a0)
    sh $zero, 0x28($a0)
    sh $zero, 0x2A($a0)
    sh $zero, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $zero, 0x30($a0)
    sh $zero, 0x32($a0)
    sw $zero, 0x34($a0)
    sw $zero, 0x38($a0)
    sw $zero, 0x3C($a0)
    sw $zero, 0x40($a0)
    sw $zero, 0x44($a0)
    sw $zero, 0x48($a0)
    sw $zero, 0x4C($a0)
    sw $zero, 0x50($a0)
    sw $zero, 0x54($a0)
    sh $zero, 0x58($a0)
    sh $zero, 0x5A($a0)
    sh $zero, 0x5C($a0)
    sh $zero, 0x5E($a0)
    sh $zero, 0x60($a0)
    sh $zero, 0x62($a0)
    sw $zero, 0x64($a0)
    sw $zero, 0x68($a0)
    sh $zero, 0x6C($a0)
    sh $a1, 0x6E($a0)
    sb $zero, 0x70($a0)
    jr $ra
     sb $zero, 0x71($a0)

# @routine 860B5BFC CutsceneCameraFree
# WHAT IT DOES: Gives a camera's memory back.
# HOW: Frees it.
# Entry: the camera. Exit: nothing.
.section .text.CutsceneCameraFree, "ax", @progbits
.globl CutsceneCameraFree
CutsceneCameraFree:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal BlockFree
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B5C18 CutsceneCameraApply
# WHAT IT DOES: Works out the camera's matrix and gives it to its view and to the sounds.
# HOW: Its place first, with the shaking added, then the tilt, then the turn.
# Entry: the camera. Exit: nothing.
.section .text.CutsceneCameraApply, "ax", @progbits
.globl CutsceneCameraApply
CutsceneCameraApply:
    addiu $sp, $sp, -0xA0
    sw $s1, 0x94($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x9C($sp)
    sw $s2, 0x98($sp)
    sw $s0, 0x90($sp)
    lw $v0, 0x34($s1)
    lui $s2, %hi(ground_pull_x)
    addiu $s2, $s2, %lo(ground_pull_x)
    sw $v0, 0x0($s2)
    lw $v0, 0x38($s1)
    lw $v1, 0x64($s1)
    addu $v0, $v0, $v1
    lui $at, %hi(ground_pull_y)
    sw $v0, %lo(ground_pull_y)($at)
    lw $v0, 0x3C($s1)
    lui $at, %hi(ground_pull_z)
    sw $v0, %lo(ground_pull_z)($at)
    lhu $a1, 0x22($s1)
    addiu $s0, $sp, 0x70
    jal TurnY
     addu $a0, $s0, $zero
    addiu $a0, $s2, -0x14
    addu $a1, $s0, $zero
    addiu $s2, $sp, 0x30
    addu $a2, $s2, $zero
    sw $zero, 0x84($sp)
    sw $zero, 0x88($sp)
    jal XformJoin
     sw $zero, 0x8C($sp)
    lhu $a1, 0x20($s1)
    addiu $s0, $sp, 0x50
    jal TurnX
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    addiu $a2, $sp, 0x10
    sw $zero, 0x64($sp)
    sw $zero, 0x68($sp)
    jal XformJoin
     sw $zero, 0x6C($sp)
    addu $a0, $s1, $zero
    addiu $s0, $sp, 0x10
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    jal SoundAddEar
     addu $a0, $s0, $zero
    lhu $a0, 0x6E($s1)
    jal ViewGroupSetCamera
     addu $a1, $s0, $zero
    lw $ra, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 860B5CFC CutsceneCameraSteer
# WHAT IT DOES: Moves the camera with the sticks of controllers 1 and 4, for whoever made the scenes. Nothing is known to reach it.
# HOW: R, Z and L on the first choose what its stick moves; the fourth, pushed left or right, moves it sideways, and Z there puts it back in the middle. With the height fixed there is less to choose.
# Entry: the camera. Exit: nothing.
.section .text.CutsceneCameraSteer, "ax", @progbits
.globl CutsceneCameraSteer
CutsceneCameraSteer:
    lb $v1, 0x71($a0)
    beq $v1, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 6f
     nop
    j 12f
     nop
1:
    lui $v0, %hi(pads_pressed+0xC)
    lw $v0, %lo(pads_pressed+0xC)($v0)
    andi $v0, $v0, 0x2000
    beq $v0, $zero, 2f
     nop
    j 3f
     sw $zero, 0x34($a0)
2:
    lui $v0, %hi(pads_stick_x+0x3)
    lb $v0, %lo(pads_stick_x+0x3)($v0)
    lw $v1, 0x34($a0)
    sll $v0, $v0, 12
    addu $v1, $v1, $v0
    sw $v1, 0x34($a0)
3:
    lui $v1, %hi(pads_held)
    lw $v1, %lo(pads_held)($v1)
    andi $v0, $v1, 0x10
    bne $v0, $zero, 11f
     andi $v0, $v1, 0x2000
    beq $v0, $zero, 4f
     andi $v0, $v1, 0x20
    lui $v0, %hi(pads_stick_y)
    lb $v0, %lo(pads_stick_y)($v0)
    lw $v1, 0x3C($a0)
    sll $v0, $v0, 12
    subu $v1, $v1, $v0
    j 12f
     sw $v1, 0x3C($a0)
4:
    beq $v0, $zero, 5f
     nop
    lui $v0, %hi(pads_stick_y)
    lbu $v0, %lo(pads_stick_y)($v0)
    lhu $v1, 0x20($a0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    subu $v1, $v1, $v0
    andi $v1, $v1, 0x1FFF
    j 12f
     sh $v1, 0x20($a0)
5:
    lui $v0, %hi(pads_stick_x)
    lbu $v0, %lo(pads_stick_x)($v0)
    lhu $v1, 0x22($a0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    subu $v1, $v1, $v0
    andi $v1, $v1, 0x1FFF
    j 12f
     sh $v1, 0x22($a0)
6:
    lui $v0, %hi(pads_pressed+0xC)
    lw $v0, %lo(pads_pressed+0xC)($v0)
    andi $v0, $v0, 0x2000
    beq $v0, $zero, 7f
     nop
    j 10f
     sw $zero, 0x34($a0)
7:
    lui $v0, %hi(pads_held+0xC)
    lw $v0, %lo(pads_held+0xC)($v0)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 8f
     nop
    lui $v0, %hi(pads_stick_x+0x3)
    lb $v0, %lo(pads_stick_x+0x3)($v0)
    lw $v1, 0x34($a0)
    j 9f
     sll $v0, $v0, 16
8:
    lui $v0, %hi(pads_stick_x+0x3)
    lb $v0, %lo(pads_stick_x+0x3)($v0)
    lw $v1, 0x34($a0)
    sll $v0, $v0, 12
9:
    addu $v1, $v1, $v0
    sw $v1, 0x34($a0)
10:
    lui $v0, %hi(pads_held)
    lw $v0, %lo(pads_held)($v0)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 12f
     nop
11:
    lui $v0, %hi(pads_stick_y)
    lb $v0, %lo(pads_stick_y)($v0)
    lw $v1, 0x38($a0)
    sll $v0, $v0, 12
    addu $v1, $v1, $v0
    sw $v1, 0x38($a0)
12:
    jr $ra
     nop

# @routine 860B5E64 CutsceneCameraPlace
# WHAT IT DOES: Puts the camera somewhere at once, all but its place from left to right.
# HOW: Sets each value and where it goes to alike, and clears the moves.
# Entry: the camera, its turn, its tilt, its height, its distance. Exit: nothing.
.section .text.CutsceneCameraPlace, "ax", @progbits
.globl CutsceneCameraPlace
CutsceneCameraPlace:
    lw $v0, 0x10($sp)
    sh $a1, 0x20($a0)
    sh $a2, 0x22($a0)
    sh $a1, 0x24($a0)
    sh $a2, 0x26($a0)
    sh $zero, 0x28($a0)
    sh $zero, 0x2A($a0)
    sh $zero, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $zero, 0x30($a0)
    sh $zero, 0x32($a0)
    sw $a3, 0x38($a0)
    sw $a3, 0x44($a0)
    sw $zero, 0x4C($a0)
    sw $zero, 0x50($a0)
    sw $zero, 0x54($a0)
    sh $zero, 0x5A($a0)
    sh $zero, 0x5C($a0)
    sh $zero, 0x60($a0)
    sh $zero, 0x62($a0)
    sb $zero, 0x70($a0)
    sw $v0, 0x3C($a0)
    jr $ra
     sw $v0, 0x48($a0)

# @routine 860B5EC4 CutsceneCameraReset
# WHAT IT DOES: Puts the camera somewhere at once.
# HOW: Uses CutsceneCameraPlace and sets the place from left to right.
# Entry: the camera, its turn, its tilt, its height, its distance, its side. Exit: nothing.
.section .text.CutsceneCameraReset, "ax", @progbits
.globl CutsceneCameraReset
CutsceneCameraReset:
    addiu $sp, $sp, -0x28
    lw $v0, 0x38($sp)
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x1C($sp)
    lw $s1, 0x3C($sp)
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    sw $ra, 0x20($sp)
    jal CutsceneCameraPlace
     sw $v0, 0x10($sp)
    sw $s1, 0x34($s0)
    sw $s1, 0x40($s0)
    sw $zero, 0x4C($s0)
    sh $zero, 0x58($s0)
    sh $zero, 0x5E($s0)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B5F20 CutsceneCameraFollow
# WHAT IT DOES: Puts the camera level with a figure from left to right. Nothing is known to reach it.
# HOW: Copies the figure's x.
# Entry: the camera, the figure. Exit: nothing.
.section .text.CutsceneCameraFollow, "ax", @progbits
.globl CutsceneCameraFollow
CutsceneCameraFollow:
    lw $v0, 0x2C($a1)
    jr $ra
     sw $v0, 0x34($a0)

# @routine 860B5F2C CutsceneCameraTurn
# WHAT IT DOES: Starts turning the camera.
# HOW: Goes the shorter way round.
# Entry: the camera, the angle, the frames. Exit: nothing.
.section .text.CutsceneCameraTurn, "ax", @progbits
.globl CutsceneCameraTurn
CutsceneCameraTurn:
    lhu $v0, 0x20($a0)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x20($a0)
    lh $a3, 0x20($a0)
    andi $a1, $a1, 0x1FFF
    sb $zero, 0x70($a0)
    subu $v1, $a1, $a3
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 1f
     sh $a1, 0x24($a0)
    j 2f
     addiu $v0, $a3, 0x2000
1:
    slti $v0, $v1, -0x1000
    beq $v0, $zero, 3f
     addiu $v0, $a3, -0x2000
2:
    subu $v1, $a1, $v0
3:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    div $zero, $v1, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 5f
     nop
    break 6
5:
    mflo $v0
    sh $a2, 0x2C($a0)
    sh $a2, 0x30($a0)
    jr $ra
     sh $v0, 0x28($a0)

# @routine 860B5FB0 CutsceneCameraTilt
# WHAT IT DOES: Starts tilting the camera.
# HOW: Goes the shorter way round.
# Entry: the camera, the angle, the frames. Exit: nothing.
.section .text.CutsceneCameraTilt, "ax", @progbits
.globl CutsceneCameraTilt
CutsceneCameraTilt:
    lhu $v0, 0x22($a0)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x22($a0)
    lh $a3, 0x22($a0)
    andi $a1, $a1, 0x1FFF
    sb $zero, 0x70($a0)
    subu $v1, $a1, $a3
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 1f
     sh $a1, 0x26($a0)
    j 2f
     addiu $v0, $a3, 0x2000
1:
    slti $v0, $v1, -0x1000
    beq $v0, $zero, 3f
     addiu $v0, $a3, -0x2000
2:
    subu $v1, $a1, $v0
3:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    div $zero, $v1, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 5f
     nop
    break 6
5:
    mflo $v0
    sh $a2, 0x2E($a0)
    sh $a2, 0x32($a0)
    jr $ra
     sh $v0, 0x2A($a0)

# @routine 860B6034 CutsceneCameraMoveX
# WHAT IT DOES: Starts moving the camera from left to right.
# HOW: Works out the step.
# Entry: the camera, the place, the frames. Exit: nothing.
.section .text.CutsceneCameraMoveX, "ax", @progbits
.globl CutsceneCameraMoveX
CutsceneCameraMoveX:
    lw $v1, 0x34($a0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    subu $v1, $a1, $v1
    div $zero, $v1, $v0
    bne $v0, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v0, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 2f
     nop
    break 6
2:
    mflo $v1
    sb $zero, 0x70($a0)
    sw $a1, 0x40($a0)
    sh $a2, 0x58($a0)
    sh $a2, 0x5E($a0)
    jr $ra
     sw $v1, 0x4C($a0)

# @routine 860B6088 CutsceneCameraMoveY
# WHAT IT DOES: Starts moving the camera up or down.
# HOW: Works out the step.
# Entry: the camera, the height, the frames. Exit: nothing.
.section .text.CutsceneCameraMoveY, "ax", @progbits
.globl CutsceneCameraMoveY
CutsceneCameraMoveY:
    lw $v1, 0x38($a0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    subu $v1, $a1, $v1
    div $zero, $v1, $v0
    bne $v0, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v0, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 2f
     nop
    break 6
2:
    mflo $v1
    sb $zero, 0x70($a0)
    sw $a1, 0x44($a0)
    sh $a2, 0x5A($a0)
    sh $a2, 0x60($a0)
    jr $ra
     sw $v1, 0x50($a0)

# @routine 860B60DC CutsceneCameraMoveZ
# WHAT IT DOES: Starts moving the camera nearer or away.
# HOW: Works out the step.
# Entry: the camera, the distance, the frames. Exit: nothing.
.section .text.CutsceneCameraMoveZ, "ax", @progbits
.globl CutsceneCameraMoveZ
CutsceneCameraMoveZ:
    lw $v1, 0x3C($a0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    subu $v1, $a1, $v1
    div $zero, $v1, $v0
    bne $v0, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v0, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 2f
     nop
    break 6
2:
    mflo $v1
    sb $zero, 0x70($a0)
    sw $a1, 0x48($a0)
    sh $a2, 0x5C($a0)
    sh $a2, 0x62($a0)
    jr $ra
     sw $v1, 0x54($a0)

# @routine 860B6130 CutsceneCameraRotate
# WHAT IT DOES: Tilts the camera on at an even speed for some frames.
# HOW: Without a speed or frames it goes back to plain moving.
# Entry: the camera, the speed, the frames. Exit: nothing.
.section .text.CutsceneCameraRotate, "ax", @progbits
.globl CutsceneCameraRotate
CutsceneCameraRotate:
    addu $a3, $a1, $zero
    addu $v1, $a2, $zero
    sll $a1, $a1, 16
    sltiu $a1, $a1, 0x1
    sll $a2, $a2, 16
    sltiu $a2, $a2, 0x1
    or $a1, $a1, $a2
    beq $a1, $zero, 1f
     li $v0, 0x1
    sb $zero, 0x70($a0)
    sh $zero, 0x2A($a0)
    sh $zero, 0x2E($a0)
    j 2f
     sh $zero, 0x32($a0)
1:
    sb $v0, 0x70($a0)
    sh $a3, 0x2A($a0)
    sh $v1, 0x2E($a0)
    sh $v1, 0x32($a0)
2:
    jr $ra
     nop

# @routine 860B6180 CutsceneCameraShake
# WHAT IT DOES: Starts shaking the camera.
# HOW: Notes how far and how long.
# Entry: the camera, how far, the frames. Exit: nothing.
.section .text.CutsceneCameraShake, "ax", @progbits
.globl CutsceneCameraShake
CutsceneCameraShake:
    sb $zero, 0x70($a0)
    sw $a1, 0x68($a0)
    jr $ra
     sh $a2, 0x6C($a0)

# @routine 860B6190 CutsceneCameraMoveUpdate
# WHAT IT DOES: Moves the camera on for a frame.
# HOW: Each value takes its step; in its last sixteen frames it goes a part of the way that is left instead, an eighth for the angles and a sixth for the places, and never more than its step. An angle stops when that part is under a thirty-second of its step. The shaking puts the camera up in one frame and down in the next.
# Entry: the camera. Exit: 1 while it moves, else 0.
.section .text.CutsceneCameraMoveUpdate, "ax", @progbits
.globl CutsceneCameraMoveUpdate
CutsceneCameraMoveUpdate:
    lh $v0, 0x30($a0)
    addiu $sp, $sp, -0x28
    slti $v0, $v0, 0x11
    bne $v0, $zero, 1f
     addu $t0, $zero, $zero
    lhu $v0, 0x20($a0)
    lhu $v1, 0x28($a0)
    j 12f
     addu $v0, $v0, $v1
1:
    lh $a2, 0x24($a0)
    lh $v1, 0x20($a0)
    subu $a1, $a2, $v1
    slti $v0, $a1, 0x1001
    bnel $v0, $zero, 2f
     slti $v0, $a1, -0x1000
    j 3f
     addiu $v0, $v1, 0x2000
2:
    beq $v0, $zero, 4f
     nop
    addiu $v0, $v1, -0x2000
3:
    subu $a1, $a2, $v0
4:
    bgez $a1, 5f
     addu $v0, $a1, $zero
    addiu $v0, $a1, 0x7
5:
    lh $a2, 0x28($a0)
    sra $a1, $v0, 3
    bgez $a1, 6f
     addu $v1, $a1, $zero
    subu $v1, $zero, $v1
6:
    bgez $a2, 7f
     addu $v0, $a2, $zero
    subu $v0, $zero, $v0
7:
    slt $v0, $v0, $v1
    bnel $v0, $zero, 8f
     addu $a1, $a2, $zero
8:
    addu $v0, $a2, $zero
    bgez $a1, 9f
     addu $v1, $a1, $zero
    subu $v1, $zero, $v1
9:
    bltzl $v0, 10f
     addiu $v0, $v0, 0x1F
10:
    sra $v0, $v0, 5
    bltzl $v0, 11f
     subu $v0, $zero, $v0
11:
    slt $v0, $v1, $v0
    bne $v0, $zero, 13f
     nop
    lhu $v0, 0x20($a0)
    addu $v0, $v0, $a1
12:
    sh $v0, 0x20($a0)
13:
    lh $v0, 0x32($a0)
    slti $v0, $v0, 0x11
    bne $v0, $zero, 14f
     nop
    lhu $v0, 0x22($a0)
    lhu $v1, 0x2A($a0)
    j 25f
     addu $v0, $v0, $v1
14:
    lh $a2, 0x26($a0)
    lh $v1, 0x22($a0)
    subu $a1, $a2, $v1
    slti $v0, $a1, 0x1001
    bnel $v0, $zero, 15f
     slti $v0, $a1, -0x1000
    j 16f
     addiu $v0, $v1, 0x2000
15:
    beq $v0, $zero, 17f
     nop
    addiu $v0, $v1, -0x2000
16:
    subu $a1, $a2, $v0
17:
    bgez $a1, 18f
     addu $v0, $a1, $zero
    addiu $v0, $a1, 0x7
18:
    lh $a2, 0x2A($a0)
    sra $a1, $v0, 3
    bgez $a1, 19f
     addu $v1, $a1, $zero
    subu $v1, $zero, $v1
19:
    bgez $a2, 20f
     addu $v0, $a2, $zero
    subu $v0, $zero, $v0
20:
    slt $v0, $v0, $v1
    bnel $v0, $zero, 21f
     addu $a1, $a2, $zero
21:
    addu $v0, $a2, $zero
    bgez $a1, 22f
     addu $v1, $a1, $zero
    subu $v1, $zero, $v1
22:
    bltzl $v0, 23f
     addiu $v0, $v0, 0x1F
23:
    sra $v0, $v0, 5
    bltzl $v0, 24f
     subu $v0, $zero, $v0
24:
    slt $v0, $v1, $v0
    bne $v0, $zero, 26f
     nop
    lhu $v0, 0x22($a0)
    addu $v0, $v0, $a1
25:
    sh $v0, 0x22($a0)
26:
    lh $v0, 0x5E($a0)
    slti $v0, $v0, 0x11
    bne $v0, $zero, 27f
     lui $v1, 0x2AAA                      # 0x2AAA0000
    lw $v0, 0x34($a0)
    lw $v1, 0x4C($a0)
    j 31f
     addu $v0, $v0, $v1
27:
    lw $v0, 0x40($a0)
    lw $a3, 0x34($a0)
    ori $v1, $v1, 0xAAAB
    subu $v0, $v0, $a3
    mult $v0, $v1
    lw $a2, 0x4C($a0)
    sra $v0, $v0, 31
    mfhi $t1
    subu $a1, $t1, $v0
    nop
    bgez $a1, 28f
     addu $v1, $a1, $zero
    subu $v1, $zero, $v1
28:
    bgez $a2, 29f
     addu $v0, $a2, $zero
    subu $v0, $zero, $v0
29:
    slt $v0, $v0, $v1
    bnel $v0, $zero, 30f
     addu $a1, $a2, $zero
30:
    addu $v0, $a3, $a1
31:
    sw $v0, 0x34($a0)
    lh $v0, 0x60($a0)
    slti $v0, $v0, 0x11
    bne $v0, $zero, 32f
     lui $v1, 0x2AAA                      # 0x2AAA0000
    lw $v0, 0x38($a0)
    lw $v1, 0x50($a0)
    j 36f
     addu $v0, $v0, $v1
32:
    lw $v0, 0x44($a0)
    lw $a3, 0x38($a0)
    ori $v1, $v1, 0xAAAB
    subu $v0, $v0, $a3
    mult $v0, $v1
    lw $a2, 0x50($a0)
    sra $v0, $v0, 31
    mfhi $t1
    subu $a1, $t1, $v0
    nop
    bgez $a1, 33f
     addu $v1, $a1, $zero
    subu $v1, $zero, $v1
33:
    bgez $a2, 34f
     addu $v0, $a2, $zero
    subu $v0, $zero, $v0
34:
    slt $v0, $v0, $v1
    bnel $v0, $zero, 35f
     addu $a1, $a2, $zero
35:
    addu $v0, $a3, $a1
36:
    sw $v0, 0x38($a0)
    lh $v0, 0x62($a0)
    slti $v0, $v0, 0x11
    bnel $v0, $zero, 37f
     lui $v1, 0x2AAA                      # 0x2AAA0000
    lw $v0, 0x3C($a0)
    lw $v1, 0x54($a0)
    j 41f
     addu $v0, $v0, $v1
37:
    lw $v0, 0x48($a0)
    lw $a3, 0x3C($a0)
    ori $v1, $v1, 0xAAAB
    subu $v0, $v0, $a3
    mult $v0, $v1
    lw $a2, 0x54($a0)
    sra $v0, $v0, 31
    mfhi $t1
    subu $a1, $t1, $v0
    nop
    bgez $a1, 38f
     addu $v1, $a1, $zero
    subu $v1, $zero, $v1
38:
    bgez $a2, 39f
     addu $v0, $a2, $zero
    subu $v0, $zero, $v0
39:
    slt $v0, $v0, $v1
    bnel $v0, $zero, 40f
     addu $a1, $a2, $zero
40:
    addu $v0, $a3, $a1
41:
    sw $v0, 0x3C($a0)
    lh $v0, 0x30($a0)
    blez $v0, 42f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x30($a0)
    li $t0, 0x1
42:
    lh $v0, 0x32($a0)
    blez $v0, 43f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x32($a0)
    li $t0, 0x1
43:
    lh $v0, 0x5E($a0)
    blez $v0, 44f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x5E($a0)
    li $t0, 0x1
44:
    lh $v0, 0x60($a0)
    blez $v0, 45f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x60($a0)
    li $t0, 0x1
45:
    lh $v0, 0x62($a0)
    blez $v0, 46f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x62($a0)
    li $t0, 0x1
46:
    lh $v0, 0x6C($a0)
    blezl $v0, 49f
     sw $zero, 0x64($a0)
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 47f
     nop
    lw $v0, 0x68($a0)
    j 48f
     sw $v0, 0x64($a0)
47:
    lw $v0, 0x68($a0)
    subu $v0, $zero, $v0
    sw $v0, 0x64($a0)
48:
    lhu $v0, 0x6C($a0)
    li $t0, 0x1
    addiu $v0, $v0, -0x1
    sh $v0, 0x6C($a0)
49:
    addu $v0, $t0, $zero
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B6544 CutsceneCameraRotateUpdate
# WHAT IT DOES: Tilts the camera on at its even speed for a frame.
# HOW: When the frames are over it rests.
# Entry: the camera. Exit: 0.
.section .text.CutsceneCameraRotateUpdate, "ax", @progbits
.globl CutsceneCameraRotateUpdate
CutsceneCameraRotateUpdate:
    addu $a1, $a0, $zero
    lh $v0, 0x32($a1)
    beq $v0, $zero, 1f
     addiu $sp, $sp, -0x8
    lhu $v0, 0x22($a1)
    lhu $v1, 0x2A($a1)
    lh $a0, 0x32($a1)
    addu $v0, $v0, $v1
    sh $v0, 0x22($a1)
    blez $a0, 2f
     addu $v0, $a0, $zero
    addiu $v0, $v0, -0x1
    j 2f
     sh $v0, 0x32($a1)
1:
    li $v0, 0x2
    sb $v0, 0x70($a1)
2:
    addu $v0, $zero, $zero
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 860B6590 CutsceneCameraUpdate
# WHAT IT DOES: Runs the camera for one frame.
# HOW: By its mode. With its height fixed, that is set again first.
# Entry: the camera. Exit: 1 while it moves, else 0.
.section .text.CutsceneCameraUpdate, "ax", @progbits
.globl CutsceneCameraUpdate
CutsceneCameraUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lb $v0, 0x71($a0)
    li $a2, 0x1
    bne $v0, $a2, 1f
     addu $a1, $zero, $zero
    lui $v0, 0x16                        # 0x00166666
    ori $v0, $v0, 0x6666
    sw $v0, 0x44($a0)
    sw $v0, 0x38($a0)
1:
    lb $v1, 0x70($a0)
    beq $v1, $a2, 2f
     nop
    slti $v0, $v1, 0x2
    beql $v0, $zero, 4f
     sll $v0, $a1, 16
    bnel $v1, $zero, 4f
     sll $v0, $a1, 16
    jal CutsceneCameraMoveUpdate
     nop
    j 3f
     addu $a1, $v0, $zero
2:
    jal CutsceneCameraRotateUpdate
     nop
    addu $a1, $v0, $zero
3:
    sll $v0, $a1, 16
4:
    lw $ra, 0x10($sp)
    sra $v0, $v0, 16
    jr $ra
     addiu $sp, $sp, 0x18
