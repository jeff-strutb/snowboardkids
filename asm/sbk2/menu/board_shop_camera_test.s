# A tool left in the game: moves the board shop's camera with the pad and
# writes where it is.

.set noreorder
.set noat
.set nomacro

# @routine 8002ED90 ShopCameraTestStart
# WHAT IT DOES: Starts the camera test. Nothing is known to reach it.
# HOW: Sets both to 0 and places the two lines of text.
# Entry: the task. Exit: nothing.
.section .text.ShopCameraTestStart, "ax", @progbits
.globl ShopCameraTestStart
ShopCameraTestStart:
    addiu $sp, $sp, -0x18
    li $v1, -0x80
    li $v0, -0x58
    sw $ra, 0x10($sp)
    sh $v0, 0x2($a0)
    addiu $v0, $a0, 0x3E
    sw $v0, 0x8($a0)
    li $v0, -0x50
    sh $v0, 0xE($a0)
    addiu $v0, $a0, 0x1E
    sw $zero, 0x18($a0)
    sh $zero, 0x1C($a0)
    sh $v1, 0x0($a0)
    sh $zero, 0x4($a0)
    sh $v1, 0xC($a0)
    sh $zero, 0x10($a0)
    sw $v0, 0x14($a0)
    lui $a0, %hi(ShopCameraTestUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ShopCameraTestUpdate)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002EDEC ShopCameraTestUpdate
# WHAT IT DOES: Moves the shop's camera up, down and round with the pad and shows its values.
# HOW: Makes the camera again each frame from the height and the tilt.
# Entry: the task. Exit: nothing.
.section .text.ShopCameraTestUpdate, "ax", @progbits
.globl ShopCameraTestUpdate
ShopCameraTestUpdate:
    addiu $sp, $sp, -0x58
    sw $s3, 0x4C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    lui $v1, %hi(first_pad_pressed)
    lw $v1, %lo(first_pad_pressed)($v1)
    addu $s0, $v0, $zero
    andi $v0, $v1, 0x10
    beql $v0, $zero, 1f
     andi $v0, $v1, 0x20
    lhu $v0, 0x1C($s3)
    j 2f
     addiu $v0, $v0, 0x1
1:
    beq $v0, $zero, 3f
     nop
    lhu $v0, 0x1C($s3)
    addiu $v0, $v0, -0x1
2:
    sh $v0, 0x1C($s3)
3:
    lhu $v0, 0x1C($s3)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x1C($s3)
    lui $v1, %hi(second_pad_pressed)
    lw $v1, %lo(second_pad_pressed)($v1)
    andi $v0, $v1, 0x800
    beql $v0, $zero, 4f
     andi $v0, $v1, 0x400
    lw $v0, 0x18($s3)
    j 5f
     addiu $v0, $v0, -0x1
4:
    beq $v0, $zero, 6f
     nop
    lw $v0, 0x18($s3)
    addiu $v0, $v0, 0x1
5:
    sw $v0, 0x18($s3)
6:
    lw $a2, 0x18($s3)
    addiu $a0, $sp, 0x20
    sw $zero, 0x10($sp)
    lh $v0, 0x1C($s3)
    addu $a1, $zero, $zero
    lui $a3, 0x60                        # 0x00600000
    sw $zero, 0x18($sp)
    sll $a2, $a2, 16
    jal XformOrbit
     sw $v0, 0x14($sp)
    lhu $a0, 0xDA($s0)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    lw $a2, 0x18($s3)
    addiu $s2, $s3, 0x3E
    lui $a1, %hi(D_8009E450)
    addiu $a1, $a1, %lo(D_8009E450)
    jal sprintf
     addu $a0, $s2, $zero
    lh $a2, 0x1C($s3)
    addiu $s1, $s3, 0x1E
    lui $a1, %hi(D_8009E460)
    addiu $a1, $a1, %lo(D_8009E460)
    jal sprintf
     addu $a0, $s1, $zero
    li $a0, 0x8
    li $a1, 0x7
    lui $s0, %hi(SmallLettersDraw)
    addiu $s0, $s0, %lo(SmallLettersDraw)
    addu $a2, $s0, $zero
    addu $a3, $s3, $zero
    sw $s2, 0x8($s3)
    jal DrawAdd
     sw $s1, 0x14($s3)
    li $a0, 0x8
    li $a1, 0x7
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s3, 0xC
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58
