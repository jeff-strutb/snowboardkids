# Five things of course 6 that rise from the ground with an arm when
# a rider comes near and strike at him.

.set noreorder
.set noat
.set nomacro

# @routine 940BB2B0 SnatcherStart
# WHAT IT DOES: Loads a snatcher and puts it in one of its two places.
# HOW: Chance chooses the place.
# Entry: the task, the first of its places filled in. Exit: nothing.
.section .text.SnatcherStart, "ax", @progbits
.globl SnatcherStart
SnatcherStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    jal RandomNext
     addu $s1, $v0, $zero
    lhu $v1, 0xA6($s0)
    andi $v0, $v0, 0x1
    addu $v1, $v1, $v0
    sh $v1, 0xA6($s0)
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    addiu $v0, $v0, 0x90
    sw $v0, 0x20($s0)
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    addiu $v0, $v0, 0xA0
    sw $v0, 0x5C($s0)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    lw $t0, 0x24($s0)
    sw $v0, 0x28($s0)
    lh $v0, 0xA6($s0)
    lw $v1, 0x28($s0)
    addiu $a0, $s0, 0x8C
    sw $zero, 0x2C($s0)
    lw $a3, 0x2C($s0)
    li $a2, 0xC
    lui $a1, %hi(snatcher_spots+0x4)
    addiu $a1, $a1, %lo(snatcher_spots+0x4)
    sw $zero, 0x98($s0)
    sw $zero, 0x9C($s0)
    sw $zero, 0xA0($s0)
    sll $v0, $v0, 4
    addu $a1, $v0, $a1
    sw $t0, 0x60($s0)
    sw $v1, 0x64($s0)
    jal memcpy
     sw $a3, 0x68($s0)
    lh $v0, 0xA6($s0)
    sll $v0, $v0, 4
    lui $a1, %hi(snatcher_spots)
    addu $a1, $a1, $v0
    lhu $a1, %lo(snatcher_spots)($a1)
    lui $a2, %hi(snatcher_spots+0x2)
    addu $a2, $a2, $v0
    lhu $a2, %lo(snatcher_spots+0x2)($a2)
    jal TurnXY
     addiu $a0, $s0, 0x78
    lui $a0, %hi(SnatcherEnd)
    addiu $a0, $a0, %lo(SnatcherEnd)
    jal TaskSetEnd
     sh $zero, 0xA4($s0)
    lui $a0, %hi(SnatcherLurk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SnatcherLurk)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 940BB3B8 SnatcherDraw
# WHAT IT DOES: Draws a snatcher.
# HOW: The body is moved up along its own axes; the arm hangs on it, turned by its swing.
# Entry: the snatcher. Exit: nothing.
.section .text.SnatcherDraw, "ax", @progbits
.globl SnatcherDraw
SnatcherDraw:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x30($sp)
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0x98
    sw $ra, 0x38($sp)
    jal memcpy
     li $a2, 0xC
    addiu $a0, $s0, -0x14
    addiu $a1, $s1, 0x78
    jal XformJoin
     addu $a2, $s1, $zero
    lhu $a1, 0xA4($s1)
    addiu $a0, $sp, 0x10
    jal TurnX
     addu $s0, $zero, $zero
    lui $v0, 0x3                         # 0x0003B333
    ori $v0, $v0, 0xB333
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addiu $a2, $s1, 0x3C
    sw $v0, 0x28($sp)
    lui $v0, 0x17                        # 0x00170000
    sw $zero, 0x24($sp)
    jal XformJoin
     sw $v0, 0x2C($sp)
    addu $a0, $s0, $zero
1:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 940BB468 SnatcherLurk
# WHAT IT DOES: A snatcher waits, rises when a rider is near and strikes.
# HOW: Near means within 0x1400000 in x and from 0xA00000 before to 0x1400000 behind in z. While one is near it
#   comes up to 0x60000 and swings the arm to -0x600; else it goes back down. A rider the arm touches at both of its
#   sizes is hit and the snatcher sinks away.
# Entry: the task. Exit: nothing.
.section .text.SnatcherLurk, "ax", @progbits
.globl SnatcherLurk
SnatcherLurk:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0x5E($s2)
    addu $s1, $zero, $zero
    blez $v0, 3f
     addu $a3, $zero, $zero
    lw $t3, 0x8C($s0)
    lw $t2, 0x94($s0)
    lui $a2, 0x13F                       # 0x013FFFFF
    ori $a2, $a2, 0xFFFF
    lui $t1, 0x27F                       # 0x027FFFFE
    ori $t1, $t1, 0xFFFE
    lui $t4, 0xFF60                      # 0xFF600000
    addu $t0, $v0, $zero
    lw $a0, 0x10($s2)
1:
    lw $v0, 0x434($a0)
    lw $v1, 0x43C($a0)
    subu $v0, $v0, $t3
    subu $a1, $v1, $t2
    addu $v0, $v0, $a2
    sltu $v0, $t1, $v0
    xori $v0, $v0, 0x1
    slt $v1, $a2, $a1
    xori $v1, $v1, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 2f
     slt $v0, $t4, $a1
    bnel $v0, $zero, 3f
     li $a3, 0x1
2:
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $t0
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xBE8
3:
    beq $a3, $zero, 8f
     nop
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 5f
     lui $v0, 0x6                         # 0x00060000
    lw $v1, 0x9C($s0)
    beq $v1, $v0, 4f
     lui $v0, 0x2                         # 0x00020000
    addu $v0, $v1, $v0
    sw $v0, 0x9C($s0)
4:
    lh $v1, 0xA4($s0)
    li $v0, -0x600
    beq $v1, $v0, 5f
     addu $a0, $v1, $zero
    addiu $v0, $a0, -0x100
    sh $v0, 0xA4($s0)
5:
    jal SnatcherDraw
     addu $a0, $s0, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 12f
     nop
    lbu $v0, 0x5E($s2)
    blez $v0, 12f
     addu $s1, $zero, $zero
    addiu $s3, $s0, 0x50
    addu $s0, $zero, $zero
6:
    addu $a0, $s3, $zero
    lw $a2, 0x10($s2)
    lui $a1, 0x12                        # 0x0012A000
    ori $a1, $a1, 0xA000
    jal TouchPushByBall
     addu $a2, $a2, $s0
    beq $v0, $zero, 7f
     addu $a0, $s3, $zero
    lw $a2, 0x10($s2)
    lui $a1, 0x1E                        # 0x001E3000
    ori $a1, $a1, 0x3000
    jal TouchPushByBall
     addu $a2, $a2, $s0
    beq $v0, $zero, 7f
     nop
    lw $a0, 0x10($s2)
    jal HitAskFall
     addu $a0, $a0, $s0
    addu $a0, $s3, $zero
    jal SoundAt
     li $a1, 0x2A
    lui $a0, %hi(SnatcherSink)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SnatcherSink)
7:
    lbu $v0, 0x5E($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 6b
     addiu $s0, $s0, 0xBE8
    j 12f
     nop
8:
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 11f
     nop
    lw $v1, 0x9C($s0)
    blez $v1, 9f
     lui $v0, 0xFFFE                      # 0xFFFE0000
    addu $v0, $v1, $v0
    sw $v0, 0x9C($s0)
    lw $v1, 0x9C($s0)
9:
    bgez $v1, 10f
     lui $v0, 0x2                         # 0x00020000
    addu $v0, $v1, $v0
    sw $v0, 0x9C($s0)
10:
    lh $v0, 0xA4($s0)
    beq $v0, $zero, 11f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x100
    sh $v0, 0xA4($s0)
11:
    jal SnatcherDraw
     addu $a0, $s0, $zero
12:
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 940BB658 SnatcherSink
# WHAT IT DOES: A snatcher sinks into the ground after a hit.
# HOW: Goes down by 0x8000 a frame to -0x100000, still pushing riders away, and stays away for 300 frames.
# Entry: the task. Exit: nothing.
.section .text.SnatcherSink, "ax", @progbits
.globl SnatcherSink
SnatcherSink:
    addiu $sp, $sp, -0x30
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lw $v1, 0x9C($s2)
    addu $s3, $v0, $zero
    lui $v0, 0xFFF0                      # 0xFFF00000
    beq $v1, $v0, 1f
     li $v0, 0x12C
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 2f
     addu $a0, $s2, $zero
    li $v0, -0x8000
    addu $v0, $v1, $v0
    j 2f
     sw $v0, 0x9C($s2)
1:
    lui $a0, %hi(SnatcherStayAway)
    addiu $a0, $a0, %lo(SnatcherStayAway)
    jal TaskSetStep
     sh $v0, 0xA8($s2)
    addu $a0, $s2, $zero
2:
    jal SnatcherDraw
     sh $zero, 0xA4($s2)
    lbu $v0, 0x5E($s3)
    blez $v0, 4f
     addu $s0, $zero, $zero
    addu $s1, $zero, $zero
3:
    addiu $a0, $s2, 0x50
    lw $a2, 0x10($s3)
    lui $a1, 0x12                        # 0x0012A000
    ori $a1, $a1, 0xA000
    jal TouchPushByBall
     addu $a2, $a2, $s1
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 3b
     addiu $s1, $s1, 0xBE8
4:
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 940BB71C SnatcherStayAway
# WHAT IT DOES: A snatcher stays away, then comes back in one of its two places.
# HOW: Chance chooses the place.
# Entry: the task. Exit: nothing.
.section .text.SnatcherStayAway, "ax", @progbits
.globl SnatcherStayAway
SnatcherStayAway:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0xA8($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0xA8($s0)
1:
    lh $v0, 0xA8($s0)
    bne $v0, $zero, 2f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1
    lhu $v1, 0xA6($s0)
    addiu $a0, $s0, 0x8C
    li $a2, 0xC
    lui $a1, %hi(snatcher_spots+0x4)
    addiu $a1, $a1, %lo(snatcher_spots+0x4)
    andi $v1, $v1, 0xFE
    addu $v0, $v0, $v1
    sll $v1, $v0, 4
    addu $a1, $v1, $a1
    jal memcpy
     sh $v0, 0xA6($s0)
    lh $v0, 0xA6($s0)
    sll $v0, $v0, 4
    lui $a1, %hi(snatcher_spots)
    addu $a1, $a1, $v0
    lhu $a1, %lo(snatcher_spots)($a1)
    lui $a2, %hi(snatcher_spots+0x2)
    addu $a2, $a2, $v0
    lhu $a2, %lo(snatcher_spots+0x2)($a2)
    jal TurnXY
     addiu $a0, $s0, 0x78
    lui $a0, %hi(SnatcherLurk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SnatcherLurk)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 940BB7D0 SnatcherEnd
# WHAT IT DOES: Gives back the memory of a snatcher.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.SnatcherEnd, "ax", @progbits
.globl SnatcherEnd
SnatcherEnd:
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
