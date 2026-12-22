# The name of a house, shown where its scene has nothing else yet.

.set noreorder
.set noat
.set nomacro

# @routine 80019CD0 HouseNameStart
# WHAT IT DOES: Takes the name of the house entered.
# HOW: From a table of 20 letters each.
# Entry: the task's work. Exit: nothing.
.section .text.HouseNameStart, "ax", @progbits
.globl HouseNameStart
HouseNameStart:
    lui $v1, %hi(town_house)
    lbu $v1, %lo(town_house)($v1)
    addiu $sp, $sp, -0x18
    li $v0, -0x28
    sw $ra, 0x10($sp)
    sh $v0, 0x0($a0)
    sh $zero, 0x2($a0)
    sh $zero, 0x4($a0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(house_names)
    addiu $v1, $v1, %lo(house_names)
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lui $a0, %hi(HouseNameDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(HouseNameDraw)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019D24 HouseNameDraw
# WHAT IT DOES: Shows the house's name.
# HOW: Hands it to the text drawing each frame.
# Entry: the task's work. Exit: nothing.
.section .text.HouseNameDraw, "ax", @progbits
.globl HouseNameDraw
HouseNameDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a3, $a0, $zero
    addu $a0, $zero, $zero
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    jal DrawAdd
     li $a1, 0x7
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
