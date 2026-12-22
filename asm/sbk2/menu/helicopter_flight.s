# The helicopter: its rotor, its nose going down for flying, and its floating
# up and down. And one more way to move a figure that nothing uses.

.set noreorder
.set noat
.set nomacro

# @routine 80007E40 HelicopterStart
# WHAT IT DOES: Starts the helicopter's flight and loads its rotor.
# HOW: The rotor's files are the figure's own.
# Entry: the task's work. Exit: nothing.
.section .text.HelicopterStart, "ax", @progbits
.globl HelicopterStart
HelicopterStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    sw $ra, 0x14($sp)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x0($s0)
    jal ActorLoadLists
     nop
    lw $a0, 0x0($s0)
    jal ActorLoadTextures
     sw $v0, 0x28($s0)
    lui $a0, %hi(HelicopterEnd)
    addiu $a0, $a0, %lo(HelicopterEnd)
    sw $v0, 0x2C($s0)
    lui $v0, %hi(rotor_lists)
    addiu $v0, $v0, %lo(rotor_lists)
    sw $v0, 0x24($s0)
    ori $v0, $zero, 0xA3D7
    sw $zero, 0x30($s0)
    sb $zero, 0x44($s0)
    sw $zero, 0x48($s0)
    jal TaskSetEnd
     sw $v0, 0x4C($s0)
    lui $a0, %hi(HelicopterUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(HelicopterUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80007EC8 HelicopterUpdate
# WHAT IT DOES: Moves the helicopter in its place and draws its rotor.
# HOW: Action 1 lifts the nose and 2 lowers it, by a twelfth of what is left; 3 begins the floating, a swing about its
#   height, and 4 ends it. Without floating the height is a sixteenth of what it was, the other way.
# Entry: the task's work. Exit: nothing.
# @table 8009DD70 HelicopterUpdate_table
.section .text.HelicopterUpdate, "ax", @progbits
.globl HelicopterUpdate
HelicopterUpdate:
    addiu $sp, $sp, -0x70
    sw $s1, 0x64($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s0, 0x60($sp)
    lw $a0, 0x0($s1)
    lb $v1, 0x3C($a0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
    j 13f
     nop
1:
    lb $v1, 0x3D($a0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 3f
     sll $v0, $v1, 2
    lui $at, %hi(HelicopterUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(HelicopterUpdate_table)($at)
    jr $v0
     nop
2:
    lh $a0, 0x42($s1)
    lui $v1, 0x2AAA                      # 0x2AAAAAAB
    ori $v1, $v1, 0xAAAB
    subu $v0, $zero, $a0
    mult $v0, $v1
    sra $v0, $v0, 31
    mfhi $a3
    sra $v1, $a3, 1
    subu $v1, $v1, $v0
    bne $v1, $zero, 5f
     addu $v0, $a0, $zero
3:
    j 8f
     sh $zero, 0x42($s1)
4:
    lui $v1, 0x2AAA                      # 0x2AAAAAAB
    lh $a0, 0x42($s1)
    ori $v1, $v1, 0xAAAB
    li $v0, 0x1C7
    subu $v0, $v0, $a0
    mult $v0, $v1
    sra $v0, $v0, 31
    mfhi $a3
    sra $v1, $a3, 1
    subu $v1, $v1, $v0
    bne $v1, $zero, 5f
     addu $v0, $a0, $zero
    li $v0, 0x1C7
    j 8f
     sh $v0, 0x42($s1)
5:
    addu $v0, $v0, $v1
    j 8f
     sh $v0, 0x42($s1)
6:
    li $v0, 0x1
    j 8f
     sb $v0, 0x44($s1)
7:
    ori $v0, $zero, 0xA3D7
    sb $zero, 0x44($s1)
    sw $v0, 0x4C($s1)
8:
    lb $v0, 0x44($s1)
    beq $v0, $zero, 10f
     nop
    lw $v0, 0x48($s1)
    lw $v1, 0x4C($s1)
    addu $v0, $v0, $v1
    blez $v0, 9f
     sw $v0, 0x48($s1)
    lw $v0, 0x4C($s1)
    addiu $v0, $v0, -0x1062
    j 12f
     sw $v0, 0x4C($s1)
9:
    lw $v0, 0x4C($s1)
    addiu $v0, $v0, 0x1062
    j 12f
     sw $v0, 0x4C($s1)
10:
    lw $v0, 0x48($s1)
    subu $v0, $zero, $v0
    bltzl $v0, 11f
     addiu $v0, $v0, 0xF
11:
    sra $v0, $v0, 4
    sw $v0, 0x48($s1)
12:
    lw $a0, 0x0($s1)
    lhu $a1, 0x42($s1)
    jal TurnX
     addiu $a0, $a0, 0xF0
    lw $v0, 0x0($s1)
    sw $zero, 0x104($v0)
    lw $v1, 0x0($s1)
    lw $v0, 0x48($s1)
    sw $v0, 0x108($v1)
    lw $v0, 0x0($s1)
    sw $zero, 0x10C($v0)
    lhu $v0, 0x40($s1)
    addiu $a0, $sp, 0x10
    addiu $v0, $v0, 0x2AA
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x40($s1)
    lui $v0, 0x49                        # 0x00499999
    ori $v0, $v0, 0x9999
    addiu $a0, $sp, 0x10
    sw $zero, 0x24($sp)
    sw $v0, 0x28($sp)
    sw $zero, 0x2C($sp)
    lw $a1, 0x0($s1)
    addiu $s0, $sp, 0x30
    addu $a2, $s0, $zero
    jal XformJoin
     addiu $a1, $a1, 0xF0
    addu $a0, $s0, $zero
    lw $a1, 0x0($s1)
    addiu $s0, $s1, 0x4
    addu $a2, $s0, $zero
    jal XformJoin
     addiu $a1, $a1, 0x18
    lw $a0, 0x0($s1)
    jal ActorDrawModel
     addu $a1, $s0, $zero
13:
    lw $ra, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x70
.section .rodata.HelicopterUpdate_table, "a", @progbits
HelicopterUpdate_table:
    .word 3b
    .word 2b
    .word 4b
    .word 6b
    .word 7b

# @routine 800080B8 HelicopterEnd
# WHAT IT DOES: Gives back the rotor's files.
# HOW: The vertices, then the pictures.
# Entry: the task's work. Exit: nothing.
.section .text.HelicopterEnd, "ax", @progbits
.globl HelicopterEnd
HelicopterEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x28($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800080F0 FigureLeanStart
# WHAT IT DOES: Starts a figure's leaning and moving away. Nothing is known to reach it.
# HOW: Sets the task's routines.
# Entry: nothing. Exit: nothing.
.section .text.FigureLeanStart, "ax", @progbits
.globl FigureLeanStart
FigureLeanStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(FigureLeanEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(FigureLeanEnd)
    lui $a0, %hi(FigureLeanUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(FigureLeanUpdate)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000811C FigureLeanUpdate
# WHAT IT DOES: Leans a figure forward and moves it on while its action is 1.
# HOW: Its turn is cleared first in each frame, so it does not get further than one step.
# Entry: the task's work. Exit: nothing.
.section .text.FigureLeanUpdate, "ax", @progbits
.globl FigureLeanUpdate
FigureLeanUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $a0, 0x0($s0)
    lb $v0, 0x3C($a0)
    li $s1, 0x1
    bne $v0, $s1, 1f
     addiu $a0, $a0, 0xF0
    jal TaskEnd
     nop
    j 2f
     nop
1:
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x0($s0)
    lb $v0, 0x3D($a0)
    beq $v0, $zero, 2f
     nop
    bne $v0, $s1, 2f
     addiu $a0, $a0, 0xF0
    jal TurnX
     ori $a1, $zero, 0xFCE4
    lw $v0, 0x0($s0)
    lw $v1, 0x10C($v0)
    lui $a0, 0x6                         # 0x00066666
    ori $a0, $a0, 0x6666
    addu $v1, $v1, $a0
    sw $v1, 0x10C($v0)
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800081B0 FigureLeanEnd
# WHAT IT DOES: Nothing; called when the task has ended.
# HOW: Returns.
# Entry: the task's work. Exit: nothing.
.section .text.FigureLeanEnd, "ax", @progbits
.globl FigureLeanEnd
FigureLeanEnd:
    jr $ra
     nop
