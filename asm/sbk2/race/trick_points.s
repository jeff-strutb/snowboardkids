# The panel with the points altogether in the game of tricks, and the sign in
# the corner that three of the special games have.

.set noreorder
.set noat
.set nomacro

# @routine 8004FD30 TrickPointsInit
# WHAT IT DOES: Starts the panel with the points altogether.
# HOW: During the game it stands at the top, at the goal in the middle.
# Entry: the panel, its at_goal already set. Exit: nothing.
.section .text.TrickPointsInit, "ax", @progbits
.globl TrickPointsInit
TrickPointsInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v0, 0x10($v0)
    lw $v0, 0xB70($v0)
    jal CourseThingsLoadFourthSmall
     sh $v0, 0x12($s0)
    lh $v1, 0x14($s0)
    sw $v0, 0x8($s0)
    li $v0, 0x3
    bne $v1, $zero, 1f
     sh $v0, 0xC($s0)
    li $v0, -0x10
    sh $v0, 0x4($s0)
    j 2f
     li $v0, -0x60
1:
    li $v0, -0x48
    sh $v0, 0x4($s0)
    li $v0, -0x30
2:
    sh $v0, 0x6($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sh $zero, 0x10($s0)
    lui $a0, %hi(TrickPointsEnd)
    addiu $a0, $a0, %lo(TrickPointsEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(TrickPointsShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TrickPointsShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FDD0 TrickPointsShow
# WHAT IT DOES: Shows the points altogether.
# HOW: For nine frames after new points the number changes its color every frame. It is put in the middle; the character that gives the color is not counted.
# Entry: the panel. Exit: nothing.
.section .text.TrickPointsShow, "ax", @progbits
.globl TrickPointsShow
TrickPointsShow:
    addiu $sp, $sp, -0x48
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x40($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addiu $a3, $s1, 0x4
    jal DrawAdd
     addu $s0, $v0, $zero
    lw $v0, 0x10($s0)
    lh $v1, 0x12($s1)
    lw $v0, 0xB70($v0)
    beq $v1, $v0, 1f
     li $v0, 0x9
    sh $v0, 0x10($s1)
    lw $v0, 0x10($s0)
    lw $v0, 0xB70($v0)
    sh $v0, 0x12($s1)
1:
    lhu $v0, 0x10($s1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     nop
    lw $v0, 0x10($s0)
    lw $a2, 0xB70($v0)
    lui $a1, %hi(D_8009E8A8)
    addiu $a1, $a1, %lo(D_8009E8A8)
    jal sprintf
     addiu $a0, $sp, 0x20
    lbu $v0, 0x20($sp)
    addu $t0, $zero, $zero
    beq $v0, $zero, 6f
     addiu $v1, $sp, 0x20
2:
    addiu $v1, $v1, 0x1
    lbu $v0, 0x0($v1)
    bne $v0, $zero, 2b
     addiu $t0, $t0, 0x1
    j 6f
     nop
3:
    lw $v0, 0x10($s0)
    lw $a2, 0xB70($v0)
    lui $a1, %hi(D_8009E928)
    addiu $a1, $a1, %lo(D_8009E928)
    jal sprintf
     addiu $a0, $sp, 0x20
    lbu $v0, 0x20($sp)
    addu $t0, $zero, $zero
    beq $v0, $zero, 5f
     addiu $v1, $sp, 0x20
4:
    addiu $v1, $v1, 0x1
    lbu $v0, 0x0($v1)
    bne $v0, $zero, 4b
     addiu $t0, $t0, 0x1
5:
    addiu $t0, $t0, -0x1
6:
    lh $v0, 0x10($s1)
    beq $v0, $zero, 7f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x10($s1)
7:
    addiu $a0, $sp, 0x20
    lh $a1, 0x4($s1)
    lhu $a2, 0x6($s1)
    lw $v1, 0x0($s1)
    li $a3, 0xFF
    li $v0, 0x8
    sw $v0, 0x14($sp)
    li $v0, 0x1
    sw $v0, 0x18($sp)
    sll $v0, $t0, 2
    addiu $a1, $a1, 0x10
    subu $a1, $a1, $v0
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $a2, $a2, 0x8
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal MarkTextDraw
     sw $v1, 0x10($sp)
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8004FF28 TrickPointsEnd
# WHAT IT DOES: Ends the panel with the points altogether.
# HOW: Gives the picture and the numbers back.
# Entry: the panel. Exit: nothing.
.section .text.TrickPointsEnd, "ax", @progbits
.globl TrickPointsEnd
TrickPointsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x8($s0)
    lw $a0, 0x0($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FF60 TrickPointsMake
# WHAT IT DOES: Shows the points altogether.
# HOW: Makes the panel's task; the one at the goal is of another kind, so it stays when the race's panels end.
# Entry: 0 during the game, 1 at the goal. Exit: nothing.
.section .text.TrickPointsMake, "ax", @progbits
.globl TrickPointsMake
TrickPointsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sll $a0, $a0, 16
    bne $a0, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(TrickPointsInit)
    addiu $a0, $a0, %lo(TrickPointsInit)
    j 2f
     addu $a1, $zero, $zero
1:
    lui $a0, %hi(TrickPointsInit)
    addiu $a0, $a0, %lo(TrickPointsInit)
    li $a1, 0x1
2:
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 3f
     sh $s0, 0x14($v0)
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FFB8 CornerSignInit
# WHAT IT DOES: Starts the sign in the corner of the special games.
# HOW: Each of the three games has its own sheet; the sign is two pictures at one place.
# Entry: the sign. Exit: nothing.
.section .text.CornerSignInit, "ax", @progbits
.globl CornerSignInit
CornerSignInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x7A($v0)
    li $v0, 0x5
    beq $v1, $v0, 3f
     nop
    slti $v0, $v1, 0x6
    beq $v0, $zero, 1f
     li $v0, 0x4
    beq $v1, $v0, 2f
     nop
    j 7f
     nop
1:
    li $v0, 0x6
    beq $v1, $v0, 4f
     nop
    j 7f
     nop
2:
    jal CourseThingsLoadThirdSmall
     nop
    j 5f
     sw $v0, 0x4($s0)
3:
    jal CourseThingsLoadSecondSmall
     nop
    sw $v0, 0x4($s0)
    li $v0, 0x4
    sh $v0, 0x8($s0)
    j 6f
     li $v0, 0x5
4:
    jal CourseThingsLoadFourthSmall
     nop
    sw $v0, 0x4($s0)
5:
    li $v0, 0x1
    sh $zero, 0x8($s0)
6:
    sh $v0, 0x14($s0)
7:
    lw $a1, 0x4($s0)
    lui $a0, %hi(CornerSignShow)
    addiu $a0, $a0, %lo(CornerSignShow)
    li $v1, -0x88
    li $v0, 0x40
    sh $v1, 0x0($s0)
    sh $v0, 0x2($s0)
    sh $v1, 0xC($s0)
    sh $v0, 0xE($s0)
    jal TaskRunStep
     sw $a1, 0x10($s0)
    lui $a0, %hi(CornerSignEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(CornerSignEnd)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050098 CornerSignShow
# WHAT IT DOES: Draws the sign in the corner.
# HOW: Asks for both pictures.
# Entry: the sign. Exit: nothing.
.section .text.CornerSignShow, "ax", @progbits
.globl CornerSignShow
CornerSignShow:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    li $a0, 0x8
    addu $a1, $zero, $zero
    sw $s0, 0x10($sp)
    lui $s0, %hi(SheetSpriteDraw)
    addiu $s0, $s0, %lo(SheetSpriteDraw)
    addu $a2, $s0, $zero
    sw $ra, 0x18($sp)
    jal DrawAdd
     addiu $a3, $s1, 0xC
    li $a0, 0x8
    addu $a1, $zero, $zero
    addu $a2, $s0, $zero
    jal DrawAdd
     addu $a3, $s1, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800500F0 CornerSignEnd
# WHAT IT DOES: Ends the sign in the corner.
# HOW: Gives its sheet back.
# Entry: the sign. Exit: nothing.
.section .text.CornerSignEnd, "ax", @progbits
.globl CornerSignEnd
CornerSignEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
