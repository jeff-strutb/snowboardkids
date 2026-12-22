# The course itself: its ground and what surrounds it.

.set noreorder
.set noat
.set nomacro

# @routine 80045480 TrackLoad
# WHAT IT DOES: Loads the course's model.
# HOW: Ground, sky and cave use the same two files, each with its own list of parts, and none is turned or moved.
# Entry: the task, its course filled in. Exit: nothing.
.section .text.TrackLoad, "ax", @progbits
.globl TrackLoad
TrackLoad:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    lui $s1, %hi(identity_matrix)
    addiu $s1, $s1, %lo(identity_matrix)
    addu $a1, $s1, $zero
    sw $ra, 0x18($sp)
    jal memcpy
     li $a2, 0x20
    lh $a0, 0xB4($s0)
    jal CourseFirstRecord
     nop
    lh $a0, 0xB4($s0)
    jal CourseLoadPlainFile
     sw $v0, 0x20($s0)
    lh $a0, 0xB4($s0)
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    addiu $a0, $s0, 0x3C
    addu $a1, $s1, $zero
    li $a2, 0x20
    sw $v0, 0x28($s0)
    jal memcpy
     sw $zero, 0x2C($s0)
    lh $a0, 0xB4($s0)
    jal CourseSecondRecord
     nop
    addiu $a0, $s0, 0x78
    lw $v1, 0x24($s0)
    lw $a3, 0x28($s0)
    addu $a1, $s1, $zero
    li $a2, 0x20
    sw $v0, 0x5C($s0)
    sw $zero, 0x68($s0)
    sw $v1, 0x60($s0)
    jal memcpy
     sw $a3, 0x64($s0)
    lw $v1, 0x24($s0)
    lw $a1, 0x28($s0)
    lui $a0, %hi(TrackFree)
    addiu $a0, $a0, %lo(TrackFree)
    lui $v0, %hi(cave_model)
    addiu $v0, $v0, %lo(cave_model)
    sw $v0, 0x98($s0)
    sw $zero, 0xA4($s0)
    sw $v1, 0x9C($s0)
    jal TaskSetEnd
     sw $a1, 0xA0($s0)
    lui $a0, %hi(TrackChooseDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TrackChooseDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80045564 TrackChooseDraw
# WHAT IT DOES: Picks how the course is drawn.
# HOW: Course 1 in the scene marked 0x37 has the cave; all others are drawn plainly.
# Entry: the task. Exit: nothing.
.section .text.TrackChooseDraw, "ax", @progbits
.globl TrackChooseDraw
TrackChooseDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v1, 0xB4($a0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal SceneMark
     nop
    andi $v0, $v0, 0xFF
    li $v1, 0x37
    bne $v0, $v1, 1f
     nop
    lui $a0, %hi(TrackDrawWithCave)
    j 2f
     addiu $a0, $a0, %lo(TrackDrawWithCave)
1:
    lui $a0, %hi(TrackDrawPlain)
    addiu $a0, $a0, %lo(TrackDrawPlain)
2:
    jal TaskRunStep
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800455BC TrackDrawPlain
# WHAT IT DOES: Draws the course in all four views.
# HOW: The sky, where there is one, goes to the views 4 to 7, which are drawn behind the first four.
# Entry: the task. Exit: nothing.
.section .text.TrackDrawPlain, "ax", @progbits
.globl TrackDrawPlain
TrackDrawPlain:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x18($sp)
    addu $a0, $s0, $zero
1:
    jal FullModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lw $v0, 0x5C($s1)
    beq $v0, $zero, 3f
     addu $s0, $zero, $zero
    addiu $a0, $s0, 0x4
2:
    jal CameraModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addiu $a0, $s0, 0x4
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004562C TrackDrawWithCave
# WHAT IT DOES: Draws the course that has a cave.
# HOW: A rider whose piece of ground is number 0x39 or later is inside: his view gets the cave and dark blue fog, the others the sky and the course's fog.
# Entry: the task. Exit: nothing.
.section .text.TrackDrawWithCave, "ax", @progbits
.globl TrackDrawWithCave
TrackDrawWithCave:
    addiu $sp, $sp, -0x50
    sw $s5, 0x3C($sp)
    addu $s5, $a0, $zero
    sw $ra, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x5F($s3)
    blez $v0, 2f
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
1:
    jal FullModelShow
     addu $a1, $s5, $zero
    lbu $v0, 0x5F($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lbu $v0, 0x5F($s3)
2:
    blez $v0, 6f
     addu $s0, $zero, $zero
    li $s7, 0x10
    li $s6, 0x30
    li $s2, 0x64
    li $s1, 0x4
    addu $s4, $zero, $zero
3:
    lw $v0, 0x10($s3)
    addu $v0, $s4, $v0
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x39
    beq $v0, $zero, 4f
     addu $a0, $s1, $zero
    jal CameraModelShow
     addiu $a1, $s5, 0x3C
    lbu $a0, 0x5C($s3)
    jal CourseFactsFind
     nop
    lbu $a3, 0x24($v0)
    lbu $v1, 0x25($v0)
    andi $a0, $s2, 0xFFFF
    sw $v1, 0x10($sp)
    lbu $v0, 0x26($v0)
    li $a1, 0x3E3
    li $a2, 0x3E7
    j 5f
     sw $v0, 0x14($sp)
4:
    jal CameraModelShow
     addiu $a1, $s5, 0x78
    andi $a0, $s2, 0xFFFF
    li $a1, 0x3E3
    li $a2, 0x3E7
    li $a3, 0x10
    sw $s7, 0x10($sp)
    sw $s6, 0x14($sp)
5:
    jal ViewGroupSetFog
     addiu $s2, $s2, 0x1
    addiu $s1, $s1, 0x1
    lbu $v0, 0x5F($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 3b
     addiu $s4, $s4, 0xBE8
6:
    lw $ra, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80045768 TrackFree
# WHAT IT DOES: Gives back the course's model.
# HOW: Frees its two files.
# Entry: the task. Exit: nothing.
.section .text.TrackFree, "ax", @progbits
.globl TrackFree
TrackFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800457A0 TrackMake
# WHAT IT DOES: Puts the course's model on the screen.
# HOW: Makes the task that draws it.
# Entry: the course. Exit: nothing.
.section .text.TrackMake, "ax", @progbits
.globl TrackMake
TrackMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(TrackLoad)
    addiu $a0, $a0, %lo(TrackLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xD2
    bnel $v0, $zero, 1f
     sh $s0, 0xB4($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
