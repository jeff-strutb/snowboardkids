# The panels that stand by a rider's view during a race: his place, the two
# things he holds, his lap and his coins. With one or two views the panels are
# large, with more they are small.

.set noreorder
.set noat
.set nomacro

# @routine 8004C170 PlacePanelInit
# WHAT IT DOES: Starts the sign that shows a rider's place.
# HOW: Finds the rider, sets where the sign stands for this number of views, and loads the large or the small pictures.
# Entry: the panel, its who already set. Exit: nothing.
.section .text.PlacePanelInit, "ax", @progbits
.globl PlacePanelInit
PlacePanelInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a0, 0x10($s0)
    addu $a1, $v0, $zero
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    lw $a0, 0x10($a1)
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a0, $a0, $v0
    sw $a0, 0xC($s0)
    lbu $v1, 0x5F($a1)
    slti $v0, $v1, 0x3
    beq $v0, $zero, 2f
     nop
    beq $v1, $zero, 2f
     li $v0, -0x88
    sh $v0, 0x0($s0)
    li $v0, 0x40
    sh $v0, 0x2($s0)
    lbu $v1, 0x5F($a1)
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $v0, 0x10
    sh $v0, 0x2($s0)
1:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3940
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x3D10
    j 3f
     li $a2, 0x888
2:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3D10
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x3EF0
    li $a2, 0x288
    li $v0, -0x44
    sh $v0, 0x0($s0)
    li $v0, 0x20
    sh $v0, 0x2($s0)
3:
    jal LoadPacked
     nop
    lui $a0, %hi(PlacePanelEnd)
    addiu $a0, $a0, %lo(PlacePanelEnd)
    jal TaskSetEnd
     sw $v0, 0x4($s0)
    lui $a0, %hi(PlacePanelShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PlacePanelShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004C254 PlacePanelShow
# WHAT IT DOES: Shows a rider's place.
# HOW: The place is the picture's number.
# Entry: the panel. Exit: nothing.
.section .text.PlacePanelShow, "ax", @progbits
.globl PlacePanelShow
PlacePanelShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sw $ra, 0x10($sp)
    lw $v0, 0xC($a3)
    lw $a0, 0x10($a3)
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    lbu $v0, 0xBC4($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    jal DrawAdd
     sh $v0, 0x8($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004C294 PlacePanelEnd
# WHAT IT DOES: Ends the sign that shows a rider's place.
# HOW: Gives its pictures back.
# Entry: the panel. Exit: nothing.
.section .text.PlacePanelEnd, "ax", @progbits
.globl PlacePanelEnd
PlacePanelEnd:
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

# @routine 8004C2C0 ItemPanelInit
# WHAT IT DOES: Starts the two boxes that show what a rider holds, and how many shots he has left.
# HOW: Sets places and pictures for the number of views; the count is a picture in the large panel and a letter in the small one.
# Entry: the panel, its who already set. Exit: nothing.
.section .text.ItemPanelInit, "ax", @progbits
.globl ItemPanelInit
ItemPanelInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $a0, 0x38($s0)
    addu $s1, $v0, $zero
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    lw $a0, 0x10($s1)
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a0, $a0, $v0
    sw $a0, 0x34($s0)
    lbu $v1, 0x5F($s1)
    slti $v0, $v1, 0x3
    beq $v0, $zero, 3f
     nop
    beq $v1, $zero, 3f
     li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, -0x88
    li $v0, -0x20
    sh $v0, 0x0($s0)
    li $v0, -0x60
    sh $v0, 0x2($s0)
    sh $zero, 0xC($s0)
    j 2f
     sh $v0, 0xE($s0)
1:
    li $v1, -0x30
    sh $v0, 0x0($s0)
    li $v0, -0x68
    sh $v1, 0x2($s0)
    sh $v0, 0xC($s0)
    sh $v1, 0xE($s0)
2:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3EF0
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x58E0
    jal LoadPacked
     li $a2, 0x2608
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lhu $v1, 0x0($s0)
    lhu $a3, 0x2($s0)
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    sw $v0, 0x4($s0)
    sw $v0, 0x10($s0)
    addiu $v1, $v1, 0x18
    addiu $a3, $a3, 0x10
    sh $v1, 0x18($s0)
    jal LoadPacked
     sh $a3, 0x1A($s0)
    j 4f
     sw $v0, 0x1C($s0)
3:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x58E0
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6420
    li $a2, 0xB08
    li $v0, -0x10
    sh $v0, 0x0($s0)
    li $v0, -0x30
    sh $v0, 0x2($s0)
    sh $zero, 0xC($s0)
    jal LoadPacked
     sh $v0, 0xE($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3EF0
    lhu $v1, 0x0($s0)
    lhu $a3, 0x2($s0)
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x58E0
    li $a2, 0x2608
    sw $v0, 0x4($s0)
    sw $v0, 0x10($s0)
    addiu $v0, $s0, 0x30
    sh $zero, 0x28($s0)
    sw $v0, 0x2C($s0)
    addiu $v1, $v1, 0x8
    addiu $a3, $a3, 0x8
    sh $v1, 0x24($s0)
    jal LoadPacked
     sh $a3, 0x26($s0)
    sw $v0, 0x1C($s0)
    sb $zero, 0x31($s0)
4:
    lbu $v0, 0x5F($s1)
    sltiu $v0, $v0, 0x3
    lui $a0, %hi(ItemPanelShowSmall)
    beq $v0, $zero, 5f
     addiu $a0, $a0, %lo(ItemPanelShowSmall)
    lui $a0, %hi(ItemPanelShowLarge)
    addiu $a0, $a0, %lo(ItemPanelShowLarge)
5:
    jal TaskRunStep
     nop
    lui $a0, %hi(ItemPanelEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(ItemPanelEnd)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004C46C ItemPanelShowLarge
# WHAT IT DOES: Shows what a rider holds, in the large boxes.
# HOW: The count is drawn when there is one. A box whose thing is new gets a flash, and the rider's mark for that is cleared.
# Entry: the panel. Exit: nothing.
.section .text.ItemPanelShowLarge, "ax", @progbits
.globl ItemPanelShowLarge
ItemPanelShowLarge:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s1, 0x1C($sp)
    lw $v0, 0x34($s0)
    lbu $v0, 0xBD3($v0)
    beq $v0, $zero, 1f
     addu $a1, $zero, $zero
    lw $a0, 0x38($s0)
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addiu $a3, $s0, 0x18
    sh $v0, 0x20($s0)
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
1:
    addu $a1, $zero, $zero
    lui $s1, %hi(SheetSpriteDraw)
    addiu $s1, $s1, %lo(SheetSpriteDraw)
    addu $a2, $s1, $zero
    lw $v0, 0x34($s0)
    lw $a0, 0x38($s0)
    addu $a3, $s0, $zero
    lbu $v0, 0xBD2($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    jal DrawAdd
     sh $v0, 0x8($s0)
    lw $v0, 0x34($s0)
    lbu $v0, 0xBD8($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     addu $a2, $zero, $zero
    lh $a0, 0x0($s0)
    lh $a1, 0x2($s0)
    lw $a3, 0x38($s0)
    sw $zero, 0x10($sp)
    addiu $a0, $a0, -0x8
    addiu $a1, $a1, -0x8
    jal BoxFlashMake
     addiu $a3, $a3, 0x8
    lw $v1, 0x34($s0)
    lbu $v0, 0xBD8($v1)
    andi $v0, $v0, 0xFE
    sb $v0, 0xBD8($v1)
2:
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    lw $v0, 0x34($s0)
    lw $a0, 0x38($s0)
    addiu $a3, $s0, 0xC
    lbu $v0, 0xBD4($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    addiu $v0, $v0, 0x7
    jal DrawAdd
     sh $v0, 0x14($s0)
    lw $v0, 0x34($s0)
    lbu $v0, 0xBD8($v0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 3f
     li $a2, 0x1
    lh $a0, 0xC($s0)
    lh $a1, 0xE($s0)
    lw $a3, 0x38($s0)
    sw $zero, 0x10($sp)
    addiu $a0, $a0, -0x8
    addiu $a1, $a1, -0x8
    jal BoxFlashMake
     addiu $a3, $a3, 0x8
    lw $v1, 0x34($s0)
    lbu $v0, 0xBD8($v1)
    andi $v0, $v0, 0xFD
    sb $v0, 0xBD8($v1)
3:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004C5A8 ItemPanelShowSmall
# WHAT IT DOES: Shows what a rider holds, in the small boxes.
# HOW: As ItemPanelShowLarge, with the count as a letter and small flashes.
# Entry: the panel. Exit: nothing.
.section .text.ItemPanelShowSmall, "ax", @progbits
.globl ItemPanelShowSmall
ItemPanelShowSmall:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s1, 0x1C($sp)
    lw $v0, 0x34($s0)
    lbu $v0, 0xBD3($v0)
    beq $v0, $zero, 1f
     addu $a1, $zero, $zero
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    lw $a0, 0x38($s0)
    addiu $a3, $s0, 0x24
    addiu $v0, $v0, 0x30
    sb $v0, 0x30($s0)
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
1:
    addu $a1, $zero, $zero
    lui $s1, %hi(SheetSpriteDraw)
    addiu $s1, $s1, %lo(SheetSpriteDraw)
    addu $a2, $s1, $zero
    lw $v0, 0x34($s0)
    lw $a0, 0x38($s0)
    addu $a3, $s0, $zero
    lbu $v0, 0xBD2($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    jal DrawAdd
     sh $v0, 0x8($s0)
    lw $v0, 0x34($s0)
    lbu $v0, 0xBD8($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     addu $a2, $zero, $zero
    lh $a0, 0x0($s0)
    lh $a1, 0x2($s0)
    lw $a3, 0x38($s0)
    li $v0, 0x1
    sw $v0, 0x10($sp)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    jal BoxFlashMake
     addiu $a3, $a3, 0x8
    lw $v1, 0x34($s0)
    lbu $v0, 0xBD8($v1)
    andi $v0, $v0, 0xFE
    sb $v0, 0xBD8($v1)
2:
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    lw $v0, 0x34($s0)
    lw $a0, 0x38($s0)
    addiu $a3, $s0, 0xC
    lbu $v0, 0xBD4($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    addiu $v0, $v0, 0x7
    jal DrawAdd
     sh $v0, 0x14($s0)
    lw $v0, 0x34($s0)
    lbu $v0, 0xBD8($v0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 3f
     li $a2, 0x1
    lh $a0, 0xC($s0)
    lh $a1, 0xE($s0)
    lw $a3, 0x38($s0)
    li $v0, 0x1
    sw $v0, 0x10($sp)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    jal BoxFlashMake
     addiu $a3, $a3, 0x8
    lw $v1, 0x34($s0)
    lbu $v0, 0xBD8($v1)
    andi $v0, $v0, 0xFD
    sb $v0, 0xBD8($v1)
3:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004C6F0 ItemPanelEnd
# WHAT IT DOES: Ends the boxes that show what a rider holds.
# HOW: Gives both sets of pictures back.
# Entry: the panel. Exit: nothing.
.section .text.ItemPanelEnd, "ax", @progbits
.globl ItemPanelEnd
ItemPanelEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x1C($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x1C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004C728 LapPanelInit
# WHAT IT DOES: Starts the panel that shows a rider's lap and how many there are.
# HOW: With one view it is four pictures in a row, else a small sign and a line of letters.
# Entry: the panel, its who already set. Exit: nothing.
.section .text.LapPanelInit, "ax", @progbits
.globl LapPanelInit
LapPanelInit:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a0, 0x48($s1)
    addu $s2, $v0, $zero
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    lw $a0, 0x10($s2)
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a0, $a0, $v0
    sw $a0, 0x44($s1)
    lbu $v1, 0x5F($s2)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, -0x30
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6420
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x65C0
    li $a2, 0x168
    li $v0, -0x88
    sh $v0, 0x0($s1)
    li $v0, -0x60
    jal LoadPacked
     sh $v0, 0x2($s1)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lhu $v1, 0x0($s1)
    lhu $a3, 0x2($s1)
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    sw $v0, 0x4($s1)
    sh $zero, 0x8($s1)
    addiu $v1, $v1, 0x1C
    sh $v1, 0xC($s1)
    jal LoadPacked
     sh $a3, 0xE($s1)
    lhu $v1, 0xC($s1)
    lhu $a2, 0x2($s1)
    lw $a3, 0x4($s1)
    lhu $a0, 0x2($s1)
    sw $v0, 0x10($s1)
    lw $a1, 0x10($s1)
    addiu $v1, $v1, 0x8
    sh $v1, 0x18($s1)
    lhu $v1, 0x18($s1)
    li $v0, 0x1
    sb $v0, 0x16($s1)
    li $v0, 0x1
    sh $v0, 0x20($s1)
    sh $a2, 0x1A($s1)
    sw $a3, 0x1C($s1)
    sh $a0, 0x26($s1)
    sw $a1, 0x28($s1)
    addiu $v1, $v1, 0x8
    sh $v1, 0x24($s1)
    lbu $v0, 0x74($s2)
    li $v1, 0x3
    sb $v1, 0x2E($s1)
    addiu $v0, $v0, 0x1
    j 5f
     sh $v0, 0x2C($s1)
1:
    sh $v0, 0x2($s1)
    lbu $v1, 0x5F($s2)
    li $v0, 0x2
    bne $v1, $v0, 2f
     li $v0, -0x18
    lhu $v1, 0x2($s1)
    sh $v0, 0x0($s1)
    sh $zero, 0x30($s1)
    j 4f
     sh $v1, 0x32($s1)
2:
    lw $v0, 0x48($s1)
    slti $v0, $v0, 0x2
    bne $v0, $zero, 3f
     li $v0, -0x44
    li $v0, 0x2C
3:
    sh $v0, 0x0($s1)
    lhu $v0, 0x2($s1)
    lhu $v1, 0x0($s1)
    addiu $v0, $v0, 0x8
    sh $v1, 0x30($s1)
    sh $v0, 0x32($s1)
4:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x65C0
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6670
    jal LoadPacked
     li $a2, 0x98
    addiu $s0, $s1, 0x3C
    addu $a0, $s0, $zero
    sw $v0, 0x4($s1)
    sh $zero, 0x8($s1)
    sw $zero, 0x10($s1)
    lbu $a3, 0x74($s2)
    lui $a1, %hi(D_8009E868)
    addiu $a1, $a1, %lo(D_8009E868)
    li $a2, 0x1
    jal sprintf
     addiu $a3, $a3, 0x1
    li $v0, 0x1
    sh $v0, 0x34($s1)
    sw $s0, 0x38($s1)
5:
    lui $a0, %hi(LapPanelEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(LapPanelEnd)
    lbu $v1, 0x5F($s2)
    li $v0, 0x1
    lui $a0, %hi(LapPanelShowSmall)
    bne $v1, $v0, 6f
     addiu $a0, $a0, %lo(LapPanelShowSmall)
    lui $a0, %hi(LapPanelShowLarge)
    addiu $a0, $a0, %lo(LapPanelShowLarge)
6:
    jal TaskRunStep
     nop
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004C928 LapPanelShowLarge
# WHAT IT DOES: Shows a rider's lap in the large panel.
# HOW: Draws the sign, the lap, the stroke and the number of laps.
# Entry: the panel. Exit: nothing.
.section .text.LapPanelShowLarge, "ax", @progbits
.globl LapPanelShowLarge
LapPanelShowLarge:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $a1, $zero, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $a0, 0x48($s0)
    lui $s1, %hi(SheetSpriteDraw)
    addiu $s1, $s1, %lo(SheetSpriteDraw)
    addu $a2, $s1, $zero
    addu $a3, $s0, $zero
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    addu $a1, $zero, $zero
    lui $s2, %hi(SheetSpriteDrawPalette)
    addiu $s2, $s2, %lo(SheetSpriteDrawPalette)
    addu $a2, $s2, $zero
    lw $v0, 0x44($s0)
    lw $a0, 0x48($s0)
    addiu $a3, $s0, 0xC
    lbu $v0, 0xBC5($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    addiu $v0, $v0, 0x1
    jal DrawAdd
     sh $v0, 0x14($s0)
    addu $a1, $zero, $zero
    lw $a0, 0x48($s0)
    addu $a2, $s1, $zero
    addiu $a3, $s0, 0x18
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    addu $a1, $zero, $zero
    lw $a0, 0x48($s0)
    addu $a2, $s2, $zero
    addiu $a3, $s0, 0x24
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004C9E8 LapPanelShowSmall
# WHAT IT DOES: Shows a rider's lap in the small panel.
# HOW: Writes the lap over the line's first letter and draws the sign and the line.
# Entry: the panel. Exit: nothing.
.section .text.LapPanelShowSmall, "ax", @progbits
.globl LapPanelShowSmall
LapPanelShowSmall:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $a1, $zero, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0x48($s0)
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addu $a3, $s0, $zero
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    addu $a1, $zero, $zero
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    lw $v0, 0x44($s0)
    lw $a0, 0x48($s0)
    addiu $a3, $s0, 0x30
    lbu $v0, 0xBC5($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    addiu $v0, $v0, 0x31
    jal DrawAdd
     sb $v0, 0x3C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004CA58 LapPanelEnd
# WHAT IT DOES: Ends the panel that shows a rider's lap.
# HOW: Gives both sets of pictures back.
# Entry: the panel. Exit: nothing.
.section .text.LapPanelEnd, "ax", @progbits
.globl LapPanelEnd
LapPanelEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x10($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004CA90 CoinPanelInit
# WHAT IT DOES: Starts the panel that shows a rider's coins.
# HOW: Sets the places for the number of views; the large panel writes with number pictures, the small one with small letters.
# Entry: the panel, its who already set. Exit: nothing.
.section .text.CoinPanelInit, "ax", @progbits
.globl CoinPanelInit
CoinPanelInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lh $a0, 0x2C($s0)
    addu $s1, $v0, $zero
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    lw $a0, 0x10($s1)
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a0, $a0, $v0
    sw $a0, 0x28($s0)
    lbu $v1, 0x5F($s1)
    slti $v0, $v1, 0x3
    beql $v0, $zero, 5f
     li $v0, 0x12
    beq $v1, $zero, 4f
     li $a0, 0x50
    sh $a0, 0x4($s0)
    lbu $v1, 0x5F($s1)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    j 3f
     sh $a0, 0x6($s0)
1:
    lh $v0, 0x2C($s0)
    bne $v0, $zero, 2f
     li $v0, 0x20
    li $v0, -0x30
2:
    sh $v0, 0x6($s0)
3:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    jal LoadPacked
     li $a2, 0x508
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lhu $v1, 0x4($s0)
    lhu $a3, 0x6($s0)
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    li $a2, 0x388
    j 6f
     sw $v0, 0x0($s0)
4:
    li $v0, 0x12
5:
    sh $v0, 0x14($s0)
    lhu $v1, 0x14($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    li $v0, 0x28
    sh $v0, 0x16($s0)
    lhu $a3, 0x16($s0)
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    li $a2, 0x388
    li $v0, 0x1
    sh $v0, 0x18($s0)
    addiu $v0, $s0, 0x20
    sw $zero, 0x0($s0)
    sw $v0, 0x1C($s0)
6:
    addiu $v1, $v1, 0x28
    sh $v1, 0x8($s0)
    jal LoadPacked
     sh $a3, 0xA($s0)
    sw $v0, 0xC($s0)
    lui $a0, %hi(CoinPanelEnd)
    addiu $a0, $a0, %lo(CoinPanelEnd)
    jal TaskSetEnd
     sh $zero, 0x2E($s0)
    lbu $v0, 0x5F($s1)
    sltiu $v0, $v0, 0x3
    lui $a0, %hi(CoinPanelShowSmall)
    beq $v0, $zero, 7f
     addiu $a0, $a0, %lo(CoinPanelShowSmall)
    lui $a0, %hi(CoinPanelShowLarge)
    addiu $a0, $a0, %lo(CoinPanelShowLarge)
7:
    jal TaskRunStep
     nop
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004CBF0 CoinPanelShowLarge
# WHAT IT DOES: Shows a rider's coins in the large panel, with a turning coin.
# HOW: Another color stands for 100 or more, enough for an item box. The coin has six pictures, two frames each.
# Entry: the panel. Exit: nothing.
.section .text.CoinPanelShowLarge, "ax", @progbits
.globl CoinPanelShowLarge
CoinPanelShowLarge:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    lw $v0, 0x28($s0)
    lw $a2, 0xB6C($v0)
    slti $v0, $a2, 0x64
    beq $v0, $zero, 1f
     addiu $a0, $s0, 0x20
    lui $a1, %hi(D_8009E870)
    j 2f
     addiu $a1, $a1, %lo(D_8009E870)
1:
    lui $a1, %hi(D_8009E878)
    addiu $a1, $a1, %lo(D_8009E878)
2:
    jal sprintf
     nop
    lw $v0, 0x0($s0)
    lh $a1, 0x4($s0)
    lh $a2, 0x6($s0)
    sw $v0, 0x10($sp)
    lhu $v0, 0x2C($s0)
    addiu $a0, $s0, 0x20
    li $a3, 0xFF
    sw $zero, 0x18($sp)
    addiu $v0, $v0, 0x8
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    jal MarkTextDraw
     sw $v0, 0x14($sp)
    lhu $v0, 0x2E($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x2E($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xC
    beql $v0, $zero, 3f
     sh $zero, 0x2E($s0)
3:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    lhu $a0, 0x2C($s0)
    addiu $a3, $s0, 0x8
    lhu $v0, 0x2E($s0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    sll $v0, $v0, 16
    sra $v0, $v0, 17
    jal DrawAdd
     sh $v0, 0x10($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004CCC4 CoinPanelShowSmall
# WHAT IT DOES: Shows a rider's coins in the small panel, with a turning coin.
# HOW: As CoinPanelShowLarge, with small letters.
# Entry: the panel. Exit: nothing.
.section .text.CoinPanelShowSmall, "ax", @progbits
.globl CoinPanelShowSmall
CoinPanelShowSmall:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x28($s0)
    lw $v0, 0xB6C($v0)
    slti $v0, $v0, 0x64
    bne $v0, $zero, 1f
     li $v0, 0x1
    li $v0, 0x2
1:
    sh $v0, 0x18($s0)
    lw $v0, 0x28($s0)
    lw $a2, 0xB6C($v0)
    lui $a1, %hi(D_8009E880)
    addiu $a1, $a1, %lo(D_8009E880)
    jal sprintf
     addiu $a0, $s0, 0x20
    addu $a1, $zero, $zero
    lhu $a0, 0x2C($s0)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    addiu $a3, $s0, 0x14
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    lhu $v0, 0x2E($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x2E($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xC
    beql $v0, $zero, 2f
     sh $zero, 0x2E($s0)
2:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawHalf)
    addiu $a2, $a2, %lo(SheetSpriteDrawHalf)
    lhu $a0, 0x2C($s0)
    addiu $a3, $s0, 0x8
    lhu $v0, 0x2E($s0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    sll $v0, $v0, 16
    sra $v0, $v0, 17
    jal DrawAdd
     sh $v0, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004CD88 CoinPanelEnd
# WHAT IT DOES: Ends the panel that shows a rider's coins.
# HOW: Gives the letters and the coin's pictures back.
# Entry: the panel. Exit: nothing.
.section .text.CoinPanelEnd, "ax", @progbits
.globl CoinPanelEnd
CoinPanelEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    sw $v0, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
