# Moving pictures of course 9: one that flies past every few seconds
# and five that rise and fall in the riders' way.

.set noreorder
.set noat
.set nomacro

# @routine 8B0BBC64 PassingSpriteStart
# WHAT IT DOES: Starts a picture that flies past.
# HOW: Its line has fixed ends; it starts higher by what its maker chose. The flight takes 180 frames.
# Entry: the task, its rise filled in. Exit: nothing.
.section .text.PassingSpriteStart, "ax", @progbits
.globl PassingSpriteStart
PassingSpriteStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadSecondFile
     li $a0, 0x9
    addiu $a0, $s0, 0x8
    sw $v0, 0x0($s0)
    lui $v0, %hi(passing_sprite_corners)
    addiu $v0, $v0, %lo(passing_sprite_corners)
    sw $v0, 0x4($s0)
    li $v0, 0xFF
    lui $a1, %hi(passing_sprite_from)
    addiu $a1, $a1, %lo(passing_sprite_from)
    li $a2, 0xC
    jal memcpy
     sb $v0, 0x1E($s0)
    lw $v1, 0xC($s0)
    lw $a1, 0x24($s0)
    lui $a0, %hi(PassingSpriteEnd)
    addiu $a0, $a0, %lo(PassingSpriteEnd)
    li $v0, 0xB4
    sh $v0, 0x28($s0)
    addu $v1, $v1, $a1
    jal TaskSetEnd
     sw $v1, 0xC($s0)
    lui $a0, %hi(PassingSpriteFly)
    jal TaskRunStep
     addiu $a0, $a0, %lo(PassingSpriteFly)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BBCE8 PassingSpriteEnd
# WHAT IT DOES: Gives back the pictures of the one that flies past.
# HOW: Frees them.
# Entry: the task. Exit: nothing.
.section .text.PassingSpriteEnd, "ax", @progbits
.globl PassingSpriteEnd
PassingSpriteEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BBD14 PassingSpriteFly
# WHAT IT DOES: Flies the picture along its line and draws it.
# HOW: Each frame it goes what is left divided by the frames left. The rise is added to where it is,
#   not to the end, so a higher one comes down lower than the line's end.
# Entry: the task. Exit: nothing.
.section .text.PassingSpriteFly, "ax", @progbits
.globl PassingSpriteFly
PassingSpriteFly:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 8f
     addiu $a0, $s1, 0x4
    lhu $v0, 0x28($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x28($s1)
    sll $v0, $v0, 16
    sra $a0, $v0, 16
    bne $a0, $zero, 1f
     nop
    jal TaskEnd
     nop
    j 10f
     nop
1:
    lui $v0, %hi(passing_sprite_to)
    lw $v0, %lo(passing_sprite_to)($v0)
    lw $v1, 0x8($s1)
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $v0
    lw $a0, 0xC($s1)
    addu $v1, $v1, $v0
    sw $v1, 0x8($s1)
    lw $v1, 0x24($s1)
    lui $v0, %hi(passing_sprite_to+0x4)
    lw $v0, %lo(passing_sprite_to+0x4)($v0)
    lh $a1, 0x28($s1)
    addu $v1, $a0, $v1
    subu $v0, $v0, $v1
    div $zero, $v0, $a1
    bne $a1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    mflo $v0
    lw $v1, 0x10($s1)
    addu $a0, $a0, $v0
    sw $a0, 0xC($s1)
    lui $v0, %hi(passing_sprite_to+0x8)
    lw $v0, %lo(passing_sprite_to+0x8)($v0)
    lh $a0, 0x28($s1)
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    addu $v1, $v1, $v0
    sw $v1, 0x10($s1)
    addiu $a0, $s1, 0x4
8:
    lw $a1, 0x0($s1)
    addu $s0, $zero, $zero
    jal WorldPictureSetFrame
     li $a2, 0x5
    addu $a0, $s0, $zero
9:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 9b
     addu $a0, $s0, $zero
10:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8B0BBE84 PassingSpriteMakerStart
# WHAT IT DOES: Starts the task that sends the pictures past.
# HOW: The first comes after 180 frames.
# Entry: the task. Exit: nothing.
.section .text.PassingSpriteMakerStart, "ax", @progbits
.globl PassingSpriteMakerStart
PassingSpriteMakerStart:
    addiu $sp, $sp, -0x18
    li $v0, 0xB4
    sw $ra, 0x10($sp)
    sh $v0, 0x0($a0)
    lui $a0, %hi(PassingSpriteMakerRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PassingSpriteMakerRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BBEAC PassingSpriteMakerRun
# WHAT IT DOES: Sends a picture past every 180 to 211 frames.
# HOW: Chance chooses its height and the next wait.
# Entry: the task. Exit: nothing.
.section .text.PassingSpriteMakerRun, "ax", @progbits
.globl PassingSpriteMakerRun
PassingSpriteMakerRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0x0($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x0($s1)
    sll $v0, $v0, 16
    bne $v0, $zero, 2f
     addu $a1, $zero, $zero
    lui $a0, %hi(PassingSpriteStart)
    addiu $a0, $a0, %lo(PassingSpriteStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 13
    sw $v1, 0x24($s0)
1:
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0xB4
    sh $v0, 0x0($s1)
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8B0BBF4C BobbingSpriteStart
# WHAT IT DOES: Starts one of the five pictures that rise and fall.
# HOW: Picture 7 has corners of its own.
# Entry: the task, which one filled in. Exit: nothing.
.section .text.BobbingSpriteStart, "ax", @progbits
.globl BobbingSpriteStart
BobbingSpriteStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadSecondFile
     li $a0, 0x9
    lh $v1, 0x24($s0)
    sw $v0, 0x0($s0)
    lui $v0, %hi(drifting_corners_first)
    addiu $v0, $v0, %lo(drifting_corners_first)
    sw $v0, 0x4($s0)
    sll $v1, $v1, 1
    lui $at, %hi(bobbing_sprite_pictures)
    addu $at, $at, $v1
    lh $v1, %lo(bobbing_sprite_pictures)($at)
    li $v0, 0x7
    bne $v1, $v0, 1f
     nop
    lui $v0, %hi(drifting_corners_second)
    addiu $v0, $v0, %lo(drifting_corners_second)
    sw $v0, 0x4($s0)
1:
    lui $a0, %hi(BobbingSpriteEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(BobbingSpriteEnd)
    lui $a0, %hi(BobbingSpriteRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BobbingSpriteRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BBFC8 BobbingSpriteRun
# WHAT IT DOES: Moves one of the five up and down, keeps riders out of it and draws it.
# HOW: Place, picture, speed and height of the movement come from tables; two of them do not move.
# Entry: the task. Exit: nothing.
.section .text.BobbingSpriteRun, "ax", @progbits
.globl BobbingSpriteRun
BobbingSpriteRun:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     addiu $s0, $s2, 0x8
    lh $v0, 0x24($s2)
    lhu $v1, 0x26($s2)
    sll $v0, $v0, 1
    lui $at, %hi(bobbing_sprite_speeds)
    addu $at, $at, $v0
    lhu $v0, %lo(bobbing_sprite_speeds)($at)
    addu $v1, $v1, $v0
    sh $v1, 0x26($s2)
1:
    addu $a0, $s0, $zero
    lh $v0, 0x24($s2)
    li $a2, 0xC
    lui $v1, %hi(bobbing_sprite_places)
    addiu $v1, $v1, %lo(bobbing_sprite_places)
    sll $a1, $v0, 1
    addu $a1, $a1, $v0
    sll $a1, $a1, 2
    jal memcpy
     addu $a1, $a1, $v1
    lh $a0, 0x26($s2)
    jal Sine
     addu $s1, $zero, $zero
    lh $v1, 0x24($s2)
    sll $v1, $v1, 1
    lui $at, %hi(bobbing_sprite_heights)
    addu $at, $at, $v1
    lh $v1, %lo(bobbing_sprite_heights)($at)
    mult $v0, $v1
    mflo $v0
    lh $a0, 0x24($s2)
    lw $v1, 0xC($s2)
    lw $a1, 0x0($s2)
    sll $a0, $a0, 1
    addu $v1, $v1, $v0
    sw $v1, 0xC($s2)
    lui $a2, %hi(bobbing_sprite_pictures)
    addu $a2, $a2, $a0
    lh $a2, %lo(bobbing_sprite_pictures)($a2)
    jal WorldPictureSetFrame
     addiu $a0, $s2, 0x4
    addu $a0, $s0, $zero
    lui $a1, 0x14                        # 0x00140000
    jal TouchHitByPost
     lui $a2, 0x30                        # 0x00300000
    addu $a0, $s1, $zero
2:
    jal WorldPictureShow
     addiu $a1, $s2, 0x4
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s1, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8B0BC0D0 BobbingSpriteEnd
# WHAT IT DOES: Gives back the pictures of one of the five.
# HOW: Frees them.
# Entry: the task. Exit: nothing.
.section .text.BobbingSpriteEnd, "ax", @progbits
.globl BobbingSpriteEnd
BobbingSpriteEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BC0FC BobbingSpritesMake
# WHAT IT DOES: Makes one of the five pictures that rise and fall.
# HOW: Makes the task and tells it its number.
# Entry: which one, 0 to 4. Exit: nothing.
.section .text.BobbingSpritesMake, "ax", @progbits
.globl BobbingSpritesMake
BobbingSpritesMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(BobbingSpriteStart)
    addiu $a0, $a0, %lo(BobbingSpriteStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    bnel $v0, $zero, 1f
     sh $s0, 0x24($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
