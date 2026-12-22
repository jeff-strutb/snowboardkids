# The two counts of the game of shooting snowmen: the shots left and the
# hits.

.set noreorder
.set noat
.set nomacro

# @routine 8004EA54 ShotCountInit
# WHAT IT DOES: Starts the panel that shows how many shots are left.
# HOW: Two pictures of one sheet, and the numbers.
# Entry: the panel, its rider already set. Exit: nothing.
.section .text.ShotCountInit, "ax", @progbits
.globl ShotCountInit
ShotCountInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal CourseThingsLoadSecondSmall
     nop
    sw $v0, 0x4($s0)
    lw $v1, 0x4($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    li $v0, 0x2
    sh $v0, 0x8($s0)
    li $v0, -0x88
    sh $v0, 0x0($s0)
    li $v0, -0x60
    sh $v0, 0x2($s0)
    li $v0, 0x3
    sh $v0, 0x14($s0)
    li $v0, -0x84
    sh $v0, 0xC($s0)
    li $v0, -0x54
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    sh $v0, 0xE($s0)
    jal LoadPacked
     sw $v1, 0x10($s0)
    lui $a0, %hi(ShotCountEnd)
    addiu $a0, $a0, %lo(ShotCountEnd)
    jal TaskSetEnd
     sw $v0, 0x18($s0)
    lui $a0, %hi(ShotCountShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ShotCountShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004EAF0 ShotCountShow
# WHAT IT DOES: Shows how many shots are left.
# HOW: Writes the number and draws the two pictures.
# Entry: the panel. Exit: nothing.
.section .text.ShotCountShow, "ax", @progbits
.globl ShotCountShow
ShotCountShow:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s0, 0x30($sp)
    lw $v0, 0x1C($s1)
    lbu $a2, 0xBD3($v0)
    lui $a1, %hi(D_8009E8A8)
    addiu $a1, $a1, %lo(D_8009E8A8)
    jal sprintf
     addiu $a0, $sp, 0x20
    lw $v0, 0x18($s1)
    sw $v0, 0x10($sp)
    lw $v0, 0x1C($s1)
    addiu $a0, $sp, 0x20
    li $a1, -0x70
    lbu $v0, 0xBB8($v0)
    li $a2, -0x54
    li $a3, 0xFF
    sw $zero, 0x18($sp)
    addiu $v0, $v0, 0x8
    jal MarkTextDraw
     sw $v0, 0x14($sp)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $s0, %hi(SheetSpriteDraw)
    addiu $s0, $s0, %lo(SheetSpriteDraw)
    addu $a2, $s0, $zero
    jal DrawAdd
     addu $a3, $s1, $zero
    li $a0, 0x8
    addu $a1, $zero, $zero
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s1, 0xC
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004EB90 ShotCountEnd
# WHAT IT DOES: Ends the panel that shows how many shots are left.
# HOW: Gives the pictures and the numbers back.
# Entry: the panel. Exit: nothing.
.section .text.ShotCountEnd, "ax", @progbits
.globl ShotCountEnd
ShotCountEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x18($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x18($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004EBC8 ShotCountMake
# WHAT IT DOES: Shows how many shots a rider has left.
# HOW: Makes the panel's task.
# Entry: the rider. Exit: nothing.
.section .text.ShotCountMake, "ax", @progbits
.globl ShotCountMake
ShotCountMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(ShotCountInit)
    addiu $a0, $a0, %lo(ShotCountInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 1f
     sw $s0, 0x1C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004EC08 HitCountInit
# WHAT IT DOES: Starts the panel that counts the hits.
# HOW: During the game it stands in a corner, at the goal in the middle.
# Entry: the panel, its at_goal already set. Exit: nothing.
.section .text.HitCountInit, "ax", @progbits
.globl HitCountInit
HitCountInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x5A($v0)
    jal CourseThingsLoadSecondSmall
     sh $v0, 0x12($s0)
    lh $v1, 0x14($s0)
    sw $v0, 0x8($s0)
    li $v0, 0x1
    bne $v1, $zero, 1f
     sh $v0, 0xC($s0)
    li $v0, 0x68
    sh $v0, 0x4($s0)
    j 2f
     li $v0, -0x60
1:
    li $v0, -0x48
    sh $v0, 0x4($s0)
    li $v0, -0x38
2:
    sh $v0, 0x6($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sh $zero, 0x10($s0)
    lui $a0, %hi(HitCountEnd)
    addiu $a0, $a0, %lo(HitCountEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(HitCountShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(HitCountShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004ECA4 HitCountShow
# WHAT IT DOES: Shows the count of hits.
# HOW: For nine frames after a new hit the number changes its color every frame.
# Entry: the panel. Exit: nothing.
.section .text.HitCountShow, "ax", @progbits
.globl HitCountShow
HitCountShow:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    jal SceneMemory
     sw $s1, 0x3C($sp)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addiu $a3, $s0, 0x4
    jal DrawAdd
     addu $s1, $v0, $zero
    lh $v1, 0x12($s0)
    lbu $v0, 0x5A($s1)
    beq $v1, $v0, 1f
     li $v0, 0x9
    sh $v0, 0x10($s0)
    lbu $v0, 0x5A($s1)
    sh $v0, 0x12($s0)
1:
    lhu $v0, 0x10($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     addiu $a0, $sp, 0x20
    lbu $a2, 0x5A($s1)
    lui $a1, %hi(D_8009E89C)
    j 3f
     addiu $a1, $a1, %lo(D_8009E89C)
2:
    lbu $a2, 0x5A($s1)
    lui $a1, %hi(D_8009E8A0)
    addiu $a1, $a1, %lo(D_8009E8A0)
3:
    jal sprintf
     nop
    lh $v0, 0x10($s0)
    beq $v0, $zero, 4f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x10($s0)
4:
    addiu $a0, $sp, 0x20
    lhu $a1, 0x4($s0)
    lhu $a2, 0x6($s0)
    lw $v1, 0x0($s0)
    li $a3, 0xFF
    li $v0, 0x8
    sw $v0, 0x14($sp)
    li $v0, 0x1
    sw $v0, 0x18($sp)
    addiu $a1, $a1, 0x10
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $a2, $a2, 0x10
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal MarkTextDraw
     sw $v1, 0x10($sp)
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8004ED94 HitCountEnd
# WHAT IT DOES: Ends the panel that counts the hits.
# HOW: Gives the picture and the numbers back.
# Entry: the panel. Exit: nothing.
.section .text.HitCountEnd, "ax", @progbits
.globl HitCountEnd
HitCountEnd:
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

# @routine 8004EDCC HitCountMake
# WHAT IT DOES: Shows the count of hits.
# HOW: Makes the panel's task; the one at the goal is of another kind, so it stays when the race's panels end.
# Entry: 0 during the game, 1 at the goal. Exit: nothing.
.section .text.HitCountMake, "ax", @progbits
.globl HitCountMake
HitCountMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sll $a0, $a0, 16
    bne $a0, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(HitCountInit)
    addiu $a0, $a0, %lo(HitCountInit)
    j 2f
     addu $a1, $zero, $zero
1:
    lui $a0, %hi(HitCountInit)
    addiu $a0, $a0, %lo(HitCountInit)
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
