# The start signal: a sign with three lamps that comes down in front of each
# rider, counts, and goes up again.

.set noreorder
.set noat
.set nomacro

# @routine 80048310 StartSignalLoad
# WHAT IT DOES: Loads the start signal's pictures.
# HOW: They come from the common picture file.
# Entry: the task. Exit: nothing.
.section .text.StartSignalLoad, "ax", @progbits
.globl StartSignalLoad
StartSignalLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal CourseThingsLoadLargeFile
     addu $s0, $a0, $zero
    lui $a0, %hi(StartSignalFree)
    addiu $a0, $a0, %lo(StartSignalFree)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(StartSignalBuild)
    jal TaskRunStep
     addiu $a0, $a0, %lo(StartSignalBuild)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80048350 StartSignalBuild
# WHAT IT DOES: Puts the start signal together.
# HOW: Pictures 2 and 3 are the sign, 6 is a dark lamp; each piece has corners of its own.
# Entry: the task. Exit: nothing.
.section .text.StartSignalBuild, "ax", @progbits
.globl StartSignalBuild
StartSignalBuild:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addiu $a0, $s1, 0x4
    lw $a1, 0x0($s1)
    li $a2, 0x2
    li $s0, 0x2
    li $s2, 0x44
    jal WorldPictureSetFrame
     addu $s3, $v0, $zero
    lw $a1, 0x0($s1)
    addiu $a0, $s1, 0x24
    jal WorldPictureSetFrame
     li $a2, 0x3
    addu $a0, $s1, $s2
1:
    lw $a1, 0x0($s1)
    li $a2, 0x6
    addiu $s2, $s2, 0x20
    jal WorldPictureSetFrame
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x5
    bne $v0, $zero, 1b
     addu $a0, $s1, $s2
    sh $zero, 0xAA($s1)
    addu $s0, $zero, $zero
    li $a0, 0x180
    addu $v1, $s1, $zero
2:
    lw $v0, 0x44($s3)
    addiu $s0, $s0, 0x1
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x40
    sw $v0, 0x4($v1)
    slti $v0, $s0, 0x5
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x20
    lui $a0, %hi(StartSignalLower)
    addiu $a0, $a0, %lo(StartSignalLower)
    jal TaskRunStep
     sh $zero, 0xAC($s1)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004841C StartSignalLower
# WHAT IT DOES: The start signal comes down in front of its rider.
# HOW: Its height over him follows a sine; it is drawn in his view only.
# Entry: the task. Exit: nothing.
.section .text.StartSignalLower, "ax", @progbits
.globl StartSignalLower
StartSignalLower:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     li $v1, 0x800
    lhu $v0, 0xAC($s2)
    addiu $v0, $v0, 0x40
    sh $v0, 0xAC($s2)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 1f
     nop
    lui $a0, %hi(StartSignalCount)
    addiu $a0, $a0, %lo(StartSignalCount)
    jal TaskSetStep
     sh $zero, 0xA8($s2)
1:
    lh $a0, 0xAC($s2)
    jal Sine
     nop
    li $v1, 0x2000
    subu $v1, $v1, $v0
    sll $v1, $v1, 10
    lui $v0, 0x20                        # 0x00200000
    addu $v1, $v1, $v0
    addu $a1, $zero, $zero
    addu $a0, $s2, $zero
2:
    lw $v0, 0xA4($s2)
    lw $v0, 0x434($v0)
    sw $v0, 0x8($a0)
    lw $v0, 0xA4($s2)
    lw $v0, 0x438($v0)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lw $v0, 0xA4($s2)
    lw $v0, 0x43C($v0)
    addiu $a1, $a1, 0x1
    sw $v0, 0x10($a0)
    slti $v0, $a1, 0x5
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x20
    addu $s0, $zero, $zero
    li $s1, 0x4
3:
    lw $v0, 0xA4($s2)
    addu $a1, $s2, $s1
    lbu $a0, 0xBB8($v0)
    addiu $s1, $s1, 0x20
    jal WorldPictureShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x2
    bne $v0, $zero, 3b
     nop
    li $s0, 0x2
    li $s1, 0x44
4:
    lw $v0, 0xA4($s2)
    addu $a1, $s2, $s1
    lbu $a0, 0xBB8($v0)
    addiu $s1, $s1, 0x20
    jal WidePictureShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x5
    bne $v0, $zero, 4b
     nop
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80048540 StartSignalCount
# WHAT IT DOES: The start signal counts.
# HOW: Goes through the table of waits and lamp pictures. The first rider's signal makes the sounds: one at each lit
#   lamp, another at the start. The last step counts the signal off the race's number. It does not stop in a pause.
# Entry: the task. Exit: the race's count of signals.
.section .text.StartSignalCount, "ax", @progbits
.globl StartSignalCount
StartSignalCount:
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0xA8($s2)
    bne $v0, $zero, 4f
     addu $v1, $v0, $zero
    lhu $v0, 0xAA($s2)
    addiu $v0, $v0, 0x1
    sh $v0, 0xAA($s2)
    sll $v0, $v0, 16
    sra $v0, $v0, 15
    lui $at, %hi(start_signal_steps)
    addu $at, $at, $v0
    lbu $v0, %lo(start_signal_steps)($at)
    li $s0, 0x2
    li $s1, 0x44
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sh $v0, 0xA8($s2)
1:
    lh $v0, 0xAA($s2)
    addu $a0, $s2, $s1
    lw $a1, 0x0($s2)
    sll $v0, $v0, 1
    lui $a2, %hi(start_signal_steps+0x1)
    addu $a2, $a2, $v0
    lbu $a2, %lo(start_signal_steps+0x1)($a2)
    addiu $s1, $s1, 0x20
    jal WorldPictureSetFrame
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x5
    bne $v0, $zero, 1b
     li $v0, -0x1
    lh $v1, 0xA8($s2)
    bne $v1, $v0, 2f
     nop
    jal SceneMemory
     nop
    lbu $v1, 0x79($v0)
    lui $a0, %hi(StartSignalRaise)
    addiu $a0, $a0, %lo(StartSignalRaise)
    addiu $v1, $v1, -0x1
    jal TaskSetStep
     sb $v1, 0x79($v0)
2:
    lw $v0, 0xA4($s2)
    lbu $v0, 0xBB8($v0)
    bnel $v0, $zero, 5f
     addu $s0, $zero, $zero
    lh $v0, 0xAA($s2)
    sll $v0, $v0, 1
    lui $v1, %hi(start_signal_steps+0x1)
    addu $v1, $v1, $v0
    lbu $v1, %lo(start_signal_steps+0x1)($v1)
    li $v0, 0x7
    bne $v1, $v0, 3f
     li $a0, 0x116
    jal SoundOnceFullEcho
     li $a1, 0x6
3:
    lh $v0, 0xAA($s2)
    sll $v0, $v0, 1
    lui $v1, %hi(start_signal_steps+0x1)
    addu $v1, $v1, $v0
    lbu $v1, %lo(start_signal_steps+0x1)($v1)
    li $v0, 0xB
    bne $v1, $v0, 5f
     addu $s0, $zero, $zero
    li $a0, 0x117
    jal SoundOnceFullEcho
     li $a1, 0x6
    j 5f
     addu $s0, $zero, $zero
4:
    addiu $v0, $v1, -0x1
    sh $v0, 0xA8($s2)
    addu $s0, $zero, $zero
5:
    lui $a0, 0x20                        # 0x00200000
    addu $v1, $s2, $zero
6:
    lw $v0, 0xA4($s2)
    lw $v0, 0x434($v0)
    sw $v0, 0x8($v1)
    lw $v0, 0xA4($s2)
    lw $v0, 0x438($v0)
    addu $v0, $v0, $a0
    sw $v0, 0xC($v1)
    lw $v0, 0xA4($s2)
    lw $v0, 0x43C($v0)
    addiu $s0, $s0, 0x1
    sw $v0, 0x10($v1)
    slti $v0, $s0, 0x5
    bne $v0, $zero, 6b
     addiu $v1, $v1, 0x20
    addu $s0, $zero, $zero
    li $s1, 0x4
7:
    lw $v0, 0xA4($s2)
    addu $a1, $s2, $s1
    lbu $a0, 0xBB8($v0)
    addiu $s1, $s1, 0x20
    jal WorldPictureShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x2
    bne $v0, $zero, 7b
     nop
    li $s0, 0x2
    li $s1, 0x44
8:
    lw $v0, 0xA4($s2)
    addu $a1, $s2, $s1
    lbu $a0, 0xBB8($v0)
    addiu $s1, $s1, 0x20
    jal WidePictureShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x5
    bne $v0, $zero, 8b
     nop
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80048720 StartSignalRaise
# WHAT IT DOES: The start signal goes up again and is gone.
# HOW: The sine runs back.
# Entry: the task. Exit: nothing.
.section .text.StartSignalRaise, "ax", @progbits
.globl StartSignalRaise
StartSignalRaise:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0xAC($s2)
    addiu $v0, $v0, -0x40
    sh $v0, 0xAC($s2)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     nop
    jal TaskEnd
     nop
1:
    jal Sine
     lh $a0, 0xAC($s2)
    li $v1, 0x2000
    subu $v1, $v1, $v0
    sll $v1, $v1, 10
    lui $v0, 0x20                        # 0x00200000
    addu $v1, $v1, $v0
    addu $a1, $zero, $zero
    addu $a0, $s2, $zero
2:
    lw $v0, 0xA4($s2)
    lw $v0, 0x434($v0)
    sw $v0, 0x8($a0)
    lw $v0, 0xA4($s2)
    lw $v0, 0x438($v0)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lw $v0, 0xA4($s2)
    lw $v0, 0x43C($v0)
    addiu $a1, $a1, 0x1
    sw $v0, 0x10($a0)
    slti $v0, $a1, 0x5
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x20
    addu $s0, $zero, $zero
    li $s1, 0x4
3:
    lw $v0, 0xA4($s2)
    addu $a1, $s2, $s1
    lbu $a0, 0xBB8($v0)
    addiu $s1, $s1, 0x20
    jal WorldPictureShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x2
    bne $v0, $zero, 3b
     nop
    li $s0, 0x2
    li $s1, 0x44
4:
    lw $v0, 0xA4($s2)
    addu $a1, $s2, $s1
    lbu $a0, 0xBB8($v0)
    addiu $s1, $s1, 0x20
    jal WidePictureShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x5
    bne $v0, $zero, 4b
     nop
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80048834 StartSignalFree
# WHAT IT DOES: Gives back the start signal's pictures.
# HOW: Frees the file.
# Entry: the task. Exit: nothing.
.section .text.StartSignalFree, "ax", @progbits
.globl StartSignalFree
StartSignalFree:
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

# @routine 80048860 StartSignalMake
# WHAT IT DOES: Sends down the start signal for a rider.
# HOW: Makes its task.
# Entry: the rider. Exit: nothing.
.section .text.StartSignalMake, "ax", @progbits
.globl StartSignalMake
StartSignalMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(StartSignalLoad)
    addiu $a0, $a0, %lo(StartSignalLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xD4
    bnel $v0, $zero, 1f
     sw $s0, 0xA4($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
