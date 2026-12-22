# Choosing a course: the scene with the list of courses, the view that flies over
# the one under the cursor, and the page that tells what a special course asks.

.set noreorder
.set noat
.set nomacro

# @routine 8001E590 CourseSelectOpenSingle
# WHAT IT DOES: Opens the course scene for one course that is chosen already.
# HOW: Sets single, which leaves the list out and adds the page about the course.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectOpenSingle, "ax", @progbits
.globl CourseSelectOpenSingle
CourseSelectOpenSingle:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneGetMemory
     li $a0, 0xB48
    li $v1, 0x1
    lui $a0, %hi(CourseSelectInit)
    addiu $a0, $a0, %lo(CourseSelectInit)
    jal SceneSetStep
     sb $v1, 0xB45($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001E5C0 CourseSelectOpenList
# WHAT IT DOES: Opens the course scene with the list to choose from.
# HOW: Clears single.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectOpenList, "ax", @progbits
.globl CourseSelectOpenList
CourseSelectOpenList:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneGetMemory
     li $a0, 0xB48
    lui $a0, %hi(CourseSelectInit)
    addiu $a0, $a0, %lo(CourseSelectInit)
    jal SceneSetStep
     sb $zero, 0xB45($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001E5EC CourseSelectInit
# WHAT IT DOES: Sets the course scene up.
# HOW: Loads its files, makes its views and the tasks that draw in them, lists the open courses and puts the cursor on the one played last. A single course gets the two tasks of its page as well.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectInit, "ax", @progbits
.globl CourseSelectInit
CourseSelectInit:
    addiu $sp, $sp, -0x80
    sw $ra, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    sw $s0, 0x48($sp)
    sdc1 $f24, 0x78($sp)
    sdc1 $f22, 0x70($sp)
    sdc1 $f20, 0x68($sp)
    jal SceneMemory
     li $s3, -0x70
    li $a0, 0x3
    jal SongPlay
     addu $s5, $v0, $zero
    li $a0, 0x44
    li $a1, 0x14
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addiu $s0, $sp, 0x20
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lui $a0, 0x44                        # 0x00440000
    addiu $a0, $a0, -0x6000
    lui $a1, 0x44                        # 0x00440000
    addiu $a1, $a1, -0xFB0
    ori $a2, $zero, 0xB198
    sh $zero, 0xB28($s5)
    sb $zero, 0xB2D($s5)
    sb $zero, 0xB2C($s5)
    sb $zero, 0xB2E($s5)
    sb $zero, 0xB32($s5)
    sh $zero, 0xB2A($s5)
    sb $zero, 0xB2F($s5)
    sb $zero, 0xB31($s5)
    sb $zero, 0xB30($s5)
    sb $zero, 0xB44($s5)
    jal LoadPacked
     sw $zero, 0xB24($s5)
    lui $a0, 0x44                        # 0x00440000
    addiu $a0, $a0, -0xFB0
    lui $a1, 0x45                        # 0x00450000
    addiu $a1, $a1, -0x7720
    lui $a2, 0x1                         # 0x00014010
    ori $a2, $a2, 0x4010
    jal LoadPacked
     sw $v0, 0xB10($s5)
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x71D0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6CF0
    li $a2, 0xAE0
    jal LoadPacked
     sw $v0, 0xB14($s5)
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0xB18($s5)
    jal CourseThingsLoadFirstSmall
     sw $v0, 0xB1C($s5)
    addu $a0, $s5, $zero
    li $a1, 0x9
    li $a2, 0x14
    addu $a3, $zero, $zero
    jal MenuViewFullScreen
     sw $v0, 0xB20($s5)
    addu $a0, $s5, $zero
    addu $a1, $zero, $zero
    li $a2, -0x8
    li $a3, -0x98
    li $s2, 0x97
    li $s1, 0x6F
    sw $s3, 0x10($sp)
    sw $s2, 0x14($sp)
    jal ViewSetPlace
     sw $s1, 0x18($sp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x80                        # 0x00800000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xDA($s5)
    jal ViewGroupSetCamera
     addu $a1, $s0, $zero
    addiu $s0, $s5, 0x1D8
    addu $a0, $s0, $zero
    li $a1, 0x8
    li $a2, 0xF
    jal MenuViewFullScreen
     li $a3, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, -0x8
    li $a3, -0x98
    sw $s3, 0x10($sp)
    sw $s2, 0x14($sp)
    jal ViewSetPlace
     sw $s1, 0x18($sp)
    addiu $a0, $s5, 0x938
    li $a1, 0xA
    li $a2, 0x3
    jal MenuViewFullScreen
     li $a3, 0x1
    addiu $s3, $s5, 0x588
    addu $a0, $s3, $zero
    addu $a1, $s5, $zero
    li $a2, 0x4
    li $a3, 0x5
    li $s6, 0x1
    jal ViewAdd
     sw $s6, 0x10($sp)
    addiu $s4, $s5, 0x3B0
    addu $a0, $s4, $zero
    addu $a1, $s3, $zero
    addu $a2, $zero, $zero
    li $a3, 0xA
    jal ViewAdd
     sw $s6, 0x10($sp)
    addu $a0, $s3, $zero
    jal ViewSetGroup
     li $a1, 0x65
    addu $a0, $s4, $zero
    jal ViewSetGroup
     li $a1, 0x64
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0x5C
    li $s2, -0x22
    li $s1, 0x5C
    li $s0, 0x58
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    addu $a0, $s3, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0x5C
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    lui $at, 0x428C                      # 70f
    mtc1 $at, $f20
    lui $at, 0x3FB8                      # 1.4375f
    mtc1 $at, $f22
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f24
    lui $at, 0x457A                      # 4000f
    mtc1 $at, $f0
    mfc1 $a1, $f20
    mfc1 $a2, $f22
    mfc1 $a3, $f24
    addu $a0, $s4, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f0
    mfc1 $a1, $f20
    mfc1 $a2, $f22
    mfc1 $a3, $f24
    addu $a0, $s3, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s3, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s4, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    lui $a0, %hi(CourseSignsInit)
    addiu $a0, $a0, %lo(CourseSignsInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(CourseMapInit)
    addiu $a0, $a0, %lo(CourseMapInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(CoursePictureInit)
    addiu $a0, $a0, %lo(CoursePictureInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    lui $a0, %hi(CourseRiderInit)
    addiu $a0, $a0, %lo(CourseRiderInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    lui $a0, %hi(CourseQuestionInit)
    addiu $a0, $a0, %lo(CourseQuestionInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x21($v1)
    beq $v0, $zero, 1f
     nop
    lbu $v0, 0x4($v1)
    bne $v0, $s6, 1f
     li $a1, 0x1
    lui $a0, %hi(LapsWindowInit)
    addiu $a0, $a0, %lo(LapsWindowInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
1:
    jal CourseSelectListOpen
     addiu $a0, $s5, 0xB33
    sb $v0, 0xB43($s5)
    andi $a0, $v0, 0xFF
    blez $a0, 3f
     addu $v1, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $a1, $a0, $zero
    lbu $a0, 0x7($v0)
    addu $v0, $s5, $v1
2:
    lbu $v0, 0xB33($v0)
    beql $a0, $v0, 4f
     sb $v1, 0xB2C($s5)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a1
    bne $v0, $zero, 2b
     addu $v0, $s5, $v1
3:
    sb $v1, 0xB2C($s5)
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    sb $v0, 0xB30($s5)
    sb $v0, 0xB31($s5)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0xB45($s5)
    lbu $v0, 0x19($v0)
    beq $v1, $zero, 5f
     sb $v0, 0xB46($s5)
    li $v0, 0x5
    sb $zero, 0xB47($s5)
    sb $v0, 0xB2F($s5)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $a0, %hi(CoursePagePatternInit)
    addiu $a0, $a0, %lo(CoursePagePatternInit)
    lbu $v0, 0x7($v0)
    li $a1, 0x1
    addu $a2, $zero, $zero
    sb $v0, 0xB2C($s5)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $a3, 0x64
    sll $v0, $v0, 24
    lbu $v1, 0x7($v1)
    sra $v0, $v0, 24
    addu $v0, $s5, $v0
    jal TaskStart
     sb $v1, 0xB33($v0)
    lui $a0, %hi(CoursePageTextInit)
    addiu $a0, $a0, %lo(CoursePageTextInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
5:
    lui $a0, %hi(CourseSelectWaitLoad)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CourseSelectWaitLoad)
    lw $ra, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    ldc1 $f24, 0x78($sp)
    ldc1 $f22, 0x70($sp)
    ldc1 $f20, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 8001EAB0 CourseSelectWaitLoad
# WHAT IT DOES: Waits until everything is loaded, then lets the picture come up.
# HOW: At least three frames, and no loading left in hand.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectWaitLoad, "ax", @progbits
.globl CourseSelectWaitLoad
CourseSelectWaitLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lhu $v0, 0xB28($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0xB28($s0)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x3
    bne $v0, $zero, 1f
     li $v0, 0x2
    jal RomLoadsLeft
     sh $v0, 0xB28($s0)
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    sh $zero, 0xB28($s0)
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0xE
    lui $a0, %hi(CourseSelectWaitFade)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CourseSelectWaitFade)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001EB1C CourseSelectWaitFade
# WHAT IT DOES: Waits until the picture is bright, then lets the player choose.
# HOW: Asks the fade.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectWaitFade, "ax", @progbits
.globl CourseSelectWaitFade
CourseSelectWaitFade:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(CourseSelectUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CourseSelectUpdate)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001EB4C CourseSelectUpdate
# WHAT IT DOES: Runs the choice of a course.
# HOW: By state. Every pad in the game may move the cursor, but only the first to do so in a frame counts. After a move the old course's tasks end, and nothing new is loaded until three frames after their last loading, so that no memory still in use is given away. A game for several players may choose the laps too.
# Entry: nothing. Exit: nothing.
# @table 8009E1D8 CourseSelectUpdate_table
.section .text.CourseSelectUpdate, "ax", @progbits
.globl CourseSelectUpdate
CourseSelectUpdate:
    addiu $sp, $sp, -0x70
    sw $ra, 0x68($sp)
    sw $s5, 0x64($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    addu $s1, $v0, $zero
    lbu $v1, 0xB2F($s1)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 32f
     sll $v0, $v1, 2
    lui $at, %hi(CourseSelectUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(CourseSelectUpdate_table)($at)
    jr $v0
     nop
1:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    lbu $a2, 0xB2C($s1)
    blez $v0, 5f
     addu $s0, $zero, $zero
    andi $t1, $a2, 0xFF
    lui $t0, 0x1                         # 0x00010800
    ori $t0, $t0, 0x800
    lui $a3, 0x2                         # 0x00020400
    ori $a3, $a3, 0x400
    li $t2, 0x1
    lui $a1, %hi(pads_pressed)
    addiu $a1, $a1, %lo(pads_pressed)
2:
    lb $v0, 0xB2C($s1)
    bne $t1, $v0, 4f
     addu $a0, $v0, $zero
    lw $v1, 0x0($a1)
    and $v0, $v1, $t0
    beq $v0, $zero, 3f
     addiu $v0, $a0, -0x1
    sb $v0, 0xB2C($s1)
    lb $v0, 0xB2C($s1)
    bgez $v0, 4f
     sb $zero, 0xB32($s1)
    lbu $v0, 0xB43($s1)
    addiu $v0, $v0, -0x1
    j 4f
     sb $v0, 0xB2C($s1)
3:
    and $v0, $v1, $a3
    beq $v0, $zero, 4f
     addiu $v0, $a0, 0x1
    sb $v0, 0xB2C($s1)
    lb $v1, 0xB2C($s1)
    lbu $v0, 0xB43($s1)
    addiu $v0, $v0, -0x1
    slt $v0, $v0, $v1
    beq $v0, $zero, 4f
     sb $t2, 0xB32($s1)
    sb $zero, 0xB2C($s1)
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 2b
     addiu $a1, $a1, 0x4
5:
    lb $v0, 0xB2C($s1)
    andi $s0, $a2, 0xFF
    beq $s0, $v0, 6f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    li $s2, 0x1
    addu $v0, $s1, $s0
    sb $s2, 0xB2F($s1)
    sh $zero, 0xB28($s1)
    lbu $v1, 0xB33($v0)
    lb $v0, 0xB2C($s1)
    addu $v0, $s1, $v0
    sb $v1, 0xB31($s1)
    lbu $v1, 0xB33($v0)
    lbu $v0, 0xB2E($s1)
    sltiu $v0, $v0, 0x3
    bne $v0, $zero, 21f
     sb $v1, 0xB30($s1)
    addu $a0, $zero, $zero
    jal TaskEndKind
     sb $zero, 0xB2E($s1)
    addiu $a0, $s1, 0x588
    sb $s2, 0xB44($s1)
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    li $a1, 0xFF
    addu $a2, $zero, $zero
    jal ViewFade
     sw $v0, 0xB24($s1)
    addiu $a0, $s1, 0x3B0
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    j 32f
     nop
6:
    jal CourseSelectShowCourse
     addu $s0, $zero, $zero
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v0, 0x8($a0)
    blez $v0, 32f
     li $s5, 0x1
    li $s3, 0x2
    li $s4, 0x3
    lui $s2, %hi(pads_pressed)
    addiu $s2, $s2, %lo(pads_pressed)
7:
    lbu $v0, 0xB2F($s1)
    bne $v0, $zero, 9f
     nop
    lbu $v0, 0xB2D($s1)
    beq $v0, $s3, 9f
     nop
    lw $v1, 0x0($s2)
    andi $v0, $v1, 0x9000
    beq $v0, $zero, 8f
     andi $v0, $v1, 0x4000
    lbu $v0, 0x21($a0)
    beql $v0, $zero, 9f
     sb $s3, 0xB2F($s1)
    lbu $v0, 0x4($a0)
    bnel $v0, $s5, 9f
     sb $s3, 0xB2F($s1)
    sb $s4, 0xB2F($s1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x19($v0)
    j 9f
     sb $v0, 0xB46($s1)
8:
    beq $v0, $zero, 9f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    sb $s3, 0xB2D($s1)
9:
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v0, 0x8($a0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 7b
     addiu $s2, $s2, 0x4
    j 32f
     nop
10:
    jal CourseSelectShowCourse
     addu $s0, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 32f
     nop
    li $s4, 0x2
    li $s3, 0x1
    lui $s2, %hi(pads_pressed)
    addiu $s2, $s2, %lo(pads_pressed)
11:
    lbu $v0, 0xB2F($s1)
    bne $v0, $s4, 14f
     nop
    lbu $v0, 0xB2D($s1)
    beq $v0, $s3, 14f
     nop
    lw $v1, 0x0($s2)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 12f
     andi $v0, $v1, 0x9000
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    j 14f
     sb $zero, 0xB2F($s1)
12:
    beq $v0, $zero, 14f
     nop
    lb $v0, 0xB2C($s1)
    sb $s3, 0xB2D($s1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    addu $v0, $s1, $v0
    lbu $v0, 0xB33($v0)
    sb $v0, 0x7($v1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x4($v1)
    bne $v0, $zero, 13f
     nop
    lbu $v0, 0x7($v1)
    lui $at, %hi(course_rider_colors)
    addu $at, $at, $v0
    lbu $v0, %lo(course_rider_colors)($at)
    sb $v0, 0x15($v1)
13:
    jal CourseSelectSetLaps
     nop
    li $a0, 0x2D
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
14:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 11b
     addiu $s2, $s2, 0x4
    j 32f
     nop
15:
    jal CourseSelectShowCourse
     nop
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x9000
    beq $v0, $zero, 16f
     andi $v0, $v1, 0x4000
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    addiu $a0, $s1, 0x3B0
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x8
    li $v0, 0x6
    j 32f
     sb $v0, 0xB2F($s1)
16:
    beq $v0, $zero, 32f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    li $v0, 0x2
    j 32f
     sb $v0, 0xB2D($s1)
17:
    jal ViewFadeLeft
     addiu $a0, $s1, 0x3B0
    bne $v0, $zero, 32f
     nop
    jal TaskEndKind
     addu $a0, $zero, $zero
    addiu $s0, $s1, 0x760
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    li $a2, 0xB
    li $v0, 0x1
    sb $v0, 0xB44($s1)
    lui $v1, %hi(frame_made)
    lw $v1, %lo(frame_made)($v1)
    li $a3, 0x12
    li $v0, 0x7
    sb $v0, 0xB2F($s1)
    sw $v1, 0xB24($s1)
    jal ViewAdd
     sw $zero, 0x10($sp)
    addu $a0, $s0, $zero
    jal ViewSetGroup
     li $a1, 0xC
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0x5C
    li $v0, -0x22
    sw $v0, 0x10($sp)
    li $v0, 0x5C
    sw $v0, 0x14($sp)
    li $v0, 0x58
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    addu $a0, $s0, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x8
    j 32f
     nop
18:
    jal ViewFadeLeft
     addiu $a0, $s1, 0x760
    bne $v0, $zero, 32f
     li $v0, 0x8
    sb $v0, 0xB2F($s1)
    li $v0, 0x1
    j 32f
     sb $v0, 0xB47($s1)
19:
    addiu $s0, $s1, 0x760
    jal ViewFadeLeft
     addu $a0, $s0, $zero
    bne $v0, $zero, 32f
     nop
    jal ViewRemove
     addu $a0, $s0, $zero
    li $v0, 0x5
    sb $v0, 0xB2F($s1)
    li $v0, 0x2
    j 32f
     sb $v0, 0xB47($s1)
20:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 22f
     andi $v0, $v1, 0x9000
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    addiu $a0, $s1, 0x760
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x8
    li $v0, 0x9
    sb $v0, 0xB2F($s1)
21:
    j 32f
     sb $zero, 0xB2E($s1)
22:
    beq $v0, $zero, 32f
     li $v0, 0x1
    sb $v0, 0xB2D($s1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x7($v1)
    lui $at, %hi(course_rider_colors)
    addu $at, $at, $v0
    lbu $v0, %lo(course_rider_colors)($at)
    li $a0, 0x2D
    jal SoundOnceFullLowEcho
     sb $v0, 0x15($v1)
    j 32f
     nop
23:
    jal CourseSelectShowCourse
     addu $s0, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 27f
     lbu $a2, 0xB46($s1)
    andi $t1, $a2, 0xFF
    lui $t0, 0x4                         # 0x00040100
    ori $t0, $t0, 0x100
    li $t3, 0x1
    lui $a3, 0x8                         # 0x00080200
    ori $a3, $a3, 0x200
    li $t2, 0x9
    lui $a1, %hi(pads_pressed)
    addiu $a1, $a1, %lo(pads_pressed)
24:
    lbu $a0, 0xB46($s1)
    bne $t1, $a0, 26f
     nop
    lw $v1, 0x0($a1)
    and $v0, $v1, $t0
    beq $v0, $zero, 25f
     addiu $v0, $a0, 0x1
    sb $v0, 0xB46($s1)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0xA
    beql $v0, $zero, 26f
     sb $t3, 0xB46($s1)
    j 26f
     nop
25:
    and $v0, $v1, $a3
    beq $v0, $zero, 26f
     addiu $v0, $a0, -0x1
    sb $v0, 0xB46($s1)
    andi $v0, $v0, 0xFF
    beql $v0, $zero, 26f
     sb $t2, 0xB46($s1)
26:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 24b
     addiu $a1, $a1, 0x4
27:
    lbu $v0, 0xB46($s1)
    beq $a2, $v0, 28f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    j 32f
     nop
28:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 32f
     addu $s0, $zero, $zero
    li $s4, 0x3
    li $s3, 0x2
    lui $s2, %hi(pads_pressed)
    addiu $s2, $s2, %lo(pads_pressed)
29:
    lbu $v0, 0xB2F($s1)
    bne $v0, $s4, 31f
     nop
    lw $v1, 0x0($s2)
    andi $v0, $v1, 0x9000
    beq $v0, $zero, 30f
     andi $v0, $v1, 0x4000
    j 31f
     sb $s3, 0xB2F($s1)
30:
    beq $v0, $zero, 31f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    sb $zero, 0xB2F($s1)
31:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 29b
     addiu $s2, $s2, 0x4
32:
    lbu $v0, 0xB44($s1)
    beq $v0, $zero, 33f
     nop
    jal TaskRoom
     addu $a0, $zero, $zero
    li $v1, 0x44
    bne $v0, $v1, 33f
     lui $a1, 0xFFF                       # 0x0FFFFFFF
    ori $a1, $a1, 0xFFFF
    lui $a0, 0x7FF                       # 0x07FFFFFF
    lui $v1, %hi(frame_made)
    lw $v1, %lo(frame_made)($v1)
    lw $v0, 0xB24($s1)
    ori $a0, $a0, 0xFFFF
    addiu $v1, $v1, -0x5
    subu $v0, $v0, $v1
    and $v0, $v0, $a1
    sltu $a0, $a0, $v0
    bnel $a0, $zero, 33f
     sb $zero, 0xB44($s1)
33:
    lbu $v0, 0xB2D($s1)
    beq $v0, $zero, 36f
     nop
    jal SongFadeOut
     li $a0, 0xA
    lbu $v1, 0xB2D($s1)
    li $v0, 0x2
    bne $v1, $v0, 34f
     addu $a0, $zero, $zero
    li $a1, 0xFF
    j 35f
     li $a2, 0x8
34:
    li $a1, 0xFF
    li $a2, 0x10
35:
    jal ViewFade
     nop
    lui $a0, %hi(CourseSelectClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CourseSelectClose)
36:
    lw $ra, 0x68($sp)
    lw $s5, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x70
.section .rodata.CourseSelectUpdate_table, "a", @progbits
CourseSelectUpdate_table:
    .word 1b
    .word 32b
    .word 10b
    .word 23b
    .word 32b
    .word 15b
    .word 17b
    .word 18b
    .word 20b
    .word 19b

# @routine 8001F25C CourseSelectClose
# WHAT IT DOES: Closes the course scene once it is dark.
# HOW: Ends its views and gives its files back. leaving tells the result.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectClose, "ax", @progbits
.globl CourseSelectClose
CourseSelectClose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 2f
     nop
    jal ViewRemove
     addu $a0, $s0, $zero
    jal ViewRemove
     addiu $a0, $s0, 0x3B0
    jal ViewRemove
     addiu $a0, $s0, 0x588
    jal ViewRemove
     addiu $a0, $s0, 0x1D8
    jal ViewRemove
     addiu $a0, $s0, 0x938
    lw $a0, 0xB10($s0)
    jal BlockFree
     nop
    lw $a0, 0xB14($s0)
    jal BlockFree
     sw $v0, 0xB10($s0)
    lw $a0, 0xB18($s0)
    jal BlockFree
     sw $v0, 0xB14($s0)
    lw $a0, 0xB1C($s0)
    jal BlockFree
     sw $v0, 0xB18($s0)
    lw $a0, 0xB20($s0)
    jal BlockFree
     sw $v0, 0xB1C($s0)
    lbu $v1, 0xB2D($s0)
    sw $v0, 0xB20($s0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(CourseSelectReturnOn)
    jal SceneEnd
     addiu $a0, $a0, %lo(CourseSelectReturnOn)
    lbu $v0, 0xB45($s0)
    beq $v0, $zero, 2f
     nop
    jal ViewRemove
     addiu $a0, $s0, 0x760
    j 2f
     nop
1:
    lui $a0, %hi(CourseSelectReturnBack)
    jal SceneEnd
     addiu $a0, $a0, %lo(CourseSelectReturnBack)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001F33C CourseSelectReturnOn
# WHAT IT DOES: Tells the scene that opened this one that a course is chosen.
# HOW: Its result is 1.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectReturnOn, "ax", @progbits
.globl CourseSelectReturnOn
CourseSelectReturnOn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001F358 CourseSelectReturnBack
# WHAT IT DOES: Tells the scene that opened this one that the player went back.
# HOW: Its result is 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectReturnBack, "ax", @progbits
.globl CourseSelectReturnBack
CourseSelectReturnBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001F374 CourseSelectSetLaps
# WHAT IT DOES: Writes down how many laps the chosen course is raced for.
# HOW: Alone it is three, and one on every fourth course and on the special ones; otherwise what was chosen.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectSetLaps, "ax", @progbits
.globl CourseSelectSetLaps
CourseSelectSetLaps:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    lbu $v1, 0x4($a1)
    addu $a0, $v0, $zero
    bne $v1, $zero, 3f
     lbu $v0, 0x7($a1)
    andi $a0, $v0, 0xFF
    xori $v1, $a0, 0x3
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x7
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 1f
     li $v1, 0x1
    xori $v1, $a0, 0xB
    sltiu $v1, $v1, 0x1
    sltiu $v0, $a0, 0xC
    xori $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 2f
     li $v1, 0x1
1:
    sb $v1, 0x19($a1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    j 4f
     sb $v1, 0x8($v0)
2:
    li $v0, 0x3
    sb $v0, 0x19($a1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $v0, 0x1
    j 4f
     sb $v0, 0x8($v1)
3:
    lbu $v0, 0xB46($a0)
    sb $v0, 0x19($a1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0xB46($a0)
    sb $v0, 0x22($v1)
4:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001F42C CourseSelectShowCourse
# WHAT IT DOES: Brings the course under the cursor into its view.
# HOW: Nothing for three frames, then it sets the view's light, depth and fog for the course and starts the flight over it, and once everything is loaded the view fades in.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectShowCourse, "ax", @progbits
.globl CourseSelectShowCourse
CourseSelectShowCourse:
    addiu $sp, $sp, -0x30
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0xB44($s2)
    bne $v0, $zero, 5f
     nop
    lbu $v1, 0xB2E($s2)
    andi $a0, $v1, 0xFF
    sltiu $v0, $a0, 0x3
    beq $v0, $zero, 3f
     addiu $v0, $v1, 0x1
    sb $v0, 0xB2E($s2)
    andi $v0, $v0, 0xFF
    li $v1, 0x3
    bne $v0, $v1, 5f
     nop
    lb $v0, 0xB2C($s2)
    addu $v0, $s2, $v0
    lbu $s3, 0xB33($v0)
    andi $s0, $s3, 0xFF
    jal CourseFactsFind
     addu $a0, $s0, $zero
    li $a0, 0x64
    li $a1, 0x1
    addu $s1, $v0, $zero
    addiu $a2, $s1, 0x18
    jal ViewGroupSetLights
     addiu $a3, $s1, 0x20
    li $v0, 0xB
    bne $s0, $v0, 1f
     addiu $a0, $s2, 0x3B0
    lui $a1, 0x4248                      # 0x42480000
    lui $a2, 0x3FAA                      # 0x3FAAAAAB
    ori $a2, $a2, 0xAAAB
    lui $a3, 0x4120                      # 0x41200000
    lui $at, 0x447A                      # 1000f
    mtc1 $at, $f0
    addiu $s0, $s2, 0x3B0
    addu $a0, $s0, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    lbu $a3, 0x24($s1)
    lbu $v0, 0x25($s1)
    li $a0, 0x64
    sw $v0, 0x10($sp)
    lbu $v0, 0x26($s1)
    li $a1, 0x384
    li $a2, 0x3E7
    jal ViewGroupSetFog
     sw $v0, 0x14($sp)
    jal SnowfallMakeForScene
     addu $a0, $s0, $zero
    j 2f
     nop
1:
    lui $a1, 0x4248                      # 0x42480000
    lui $a2, 0x3FAA                      # 0x3FAAAAAB
    ori $a2, $a2, 0xAAAB
    lui $a3, 0x4120                      # 0x41200000
    lui $at, 0x457A                      # 4000f
    mtc1 $at, $f0
    nop
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    lbu $a3, 0x24($s1)
    lbu $v0, 0x25($s1)
    li $a0, 0x64
    sw $v0, 0x10($sp)
    lbu $v0, 0x26($s1)
    li $a1, 0x3E3
    li $a2, 0x3E7
    jal ViewGroupSetFog
     sw $v0, 0x14($sp)
2:
    lui $a0, %hi(CourseFlightInit)
    addiu $a0, $a0, %lo(CourseFlightInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    jal CourseSceneryMake
     addu $a0, $s3, $zero
    lbu $v0, 0xB2E($s2)
    addiu $v0, $v0, 0x1
    j 5f
     sb $v0, 0xB2E($s2)
3:
    sltiu $v0, $a0, 0x6
    beq $v0, $zero, 4f
     addiu $v0, $v1, 0x1
    j 5f
     sb $v0, 0xB2E($s2)
4:
    jal RomLoadsLeft
     nop
    bne $v0, $zero, 5f
     addiu $a0, $s2, 0x588
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addiu $a0, $s2, 0x3B0
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x14
5:
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8001F5EC CourseSelectListOpen
# WHAT IT DOES: Lists the courses that are open.
# HOW: Alone from the first twelve, by what the player has reached; for several players from fifteen, by a table of its own. A course that is closed writes a 0 at its own place, which the next open one or nothing overwrites.
# Entry: room for sixteen numbers. Exit: how many are open.
.section .text.CourseSelectListOpen, "ax", @progbits
.globl CourseSelectListOpen
CourseSelectListOpen:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x8
    lbu $v0, 0x4($v0)
    addu $a1, $zero, $zero
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xF
    ori $a3, $v0, 0xC
    beq $a3, $zero, 6f
     addu $v1, $zero, $zero
    addu $a2, $a0, $zero
1:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x4($v0)
    bne $v0, $zero, 2f
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $v1
    lbu $v0, 0x10($v0)
    bne $v0, $zero, 3f
     andi $v0, $a1, 0xFF
    j 5f
     sb $zero, 0x0($a2)
2:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $v1
    lbu $v0, 0x20($v0)
    beq $v0, $zero, 4f
     andi $v0, $a1, 0xFF
3:
    addu $v0, $a0, $v0
    sb $v1, 0x0($v0)
    j 5f
     addiu $a1, $a1, 0x1
4:
    sb $zero, 0x0($a2)
5:
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a3
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x1
6:
    andi $v0, $a1, 0xFF
    jr $ra
     addiu $sp, $sp, 0x8
