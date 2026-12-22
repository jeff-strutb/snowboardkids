# A thing that swings and sounds in one place of course 4 and pushes
# riders with its lower end.

.set noreorder
.set noat
.set nomacro

# @routine 920BB2B0 SwingingBellLoad
# WHAT IT DOES: Loads the swinging thing and hangs it in its place.
# HOW: Its lower end is 0x1960000 below. The course setup starts it on course 4.
# Entry: the task. Exit: nothing.
.section .text.SwingingBellLoad, "ax", @progbits
.globl SwingingBellLoad
SwingingBellLoad:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addu $s1, $v0, $zero
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    addiu $v0, $v0, 0xA0
    sw $v0, 0x20($s0)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    lui $a0, %hi(SwingingBellEnd)
    addiu $a0, $a0, %lo(SwingingBellEnd)
    sw $v0, 0x28($s0)
    lui $v0, 0x3E9                       # 0x03E90000
    sw $v0, 0x14($s0)
    lui $v0, 0x1D50                      # 0x1D500000
    sw $v0, 0x18($s0)
    lui $v0, 0xF846                      # 0xF8460000
    sw $v0, 0x1C($s0)
    lui $v0, 0xFE6A                      # 0xFE6A0000
    sw $zero, 0x2C($s0)
    sh $zero, 0x3C($s0)
    sw $zero, 0x48($s0)
    sw $zero, 0x40($s0)
    jal TaskSetEnd
     sw $v0, 0x44($s0)
    lui $a0, %hi(SwingingBellRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SwingingBellRun)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 920BB350 SwingingBellRun
# WHAT IT DOES: Swings, pushes riders with the lower end and draws it.
# HOW: It swings by a sixteenth of a sine; it sounds each time it goes through the middle.
# Entry: the task. Exit: nothing.
.section .text.SwingingBellRun, "ax", @progbits
.globl SwingingBellRun
SwingingBellRun:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x76($s0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x3C($s1)
    addiu $v0, $v0, 0x40
    sh $v0, 0x3C($s1)
1:
    jal Sine
     lh $a0, 0x3C($s1)
    addu $a0, $s1, $zero
    sra $v0, $v0, 4
    andi $a1, $v0, 0xFFFF
    jal TurnZY
     ori $a2, $zero, 0xF800
    addiu $a0, $s1, 0x40
    addu $a1, $s1, $zero
    jal PointThroughXform
     addiu $a2, $sp, 0x10
    addiu $a0, $sp, 0x10
    lui $a1, 0x50                        # 0x00500000
    lui $a2, 0x10                        # 0x00100000
    jal TouchPushByBar
     li $a3, -0x800
    lbu $v0, 0x76($s0)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
    lhu $v0, 0x3C($s1)
    andi $v0, $v0, 0xFFF
    bne $v0, $zero, 3f
     addu $a0, $s0, $zero
    addiu $a0, $sp, 0x10
    jal SoundAt
     li $a1, 0x27
    addu $s0, $zero, $zero
2:
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 920BB420 SwingingBellEnd
# WHAT IT DOES: Gives back the memory of the swinging thing.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.SwingingBellEnd, "ax", @progbits
.globl SwingingBellEnd
SwingingBellEnd:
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
