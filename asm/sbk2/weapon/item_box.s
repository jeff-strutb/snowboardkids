# The item boxes of a course. A rider with 100 coins who touches one gets a
# shot or an item, picked by chance and by his place in the race.

.set noreorder
.set noat
.set nomacro

# @routine 800488A0 ItemBoxPickShot
# WHAT IT DOES: Picks the shot a box gives.
# HOW: Draws a number at the walk of the rider's place in the race and finds the first limit in the table that is not
#   below it; then the walk goes on by its own step.
# Entry: the rider, the boxes. Exit: the shot, 1 to 6.
.section .text.ItemBoxPickShot, "ax", @progbits
.globl ItemBoxPickShot
ItemBoxPickShot:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lbu $v0, 0xBC4($s0)
    addu $s1, $a1, $zero
    addu $v0, $s1, $v0
    jal RandomAt
     lbu $a0, 0x24($v0)
    andi $a2, $v0, 0xFF
    lbu $a1, 0xBC4($s0)
    addu $a0, $zero, $zero
    lui $v1, %hi(shot_chances)
    addiu $v1, $v1, %lo(shot_chances)
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    addu $v1, $v0, $v1
1:
    lbu $v0, 0x0($v1)
    slt $v0, $v0, $a2
    beql $v0, $zero, 2f
     addu $a1, $s1, $a1
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x5
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x1
    addu $a1, $s1, $a1
2:
    lbu $v1, 0x1C($a1)
    li $v0, 0x1
    beq $v1, $v0, 5f
     nop
    slti $v0, $v1, 0x2
    beql $v0, $zero, 3f
     li $v0, 0x2
    beq $v1, $zero, 4f
     nop
    j 9f
     addiu $v0, $a0, 0x1
3:
    beq $v1, $v0, 6f
     nop
    li $v0, 0x3
    beq $v1, $v0, 7f
     addiu $v0, $a0, 0x1
    j 9f
     nop
4:
    lbu $v0, 0x24($a1)
    j 8f
     addiu $v0, $v0, 0x1
5:
    lbu $v0, 0x24($a1)
    j 8f
     addiu $v0, $v0, -0x1
6:
    lbu $v0, 0x24($a1)
    j 8f
     addiu $v0, $v0, 0x3
7:
    lbu $v0, 0x24($a1)
    addiu $v0, $v0, -0x3
8:
    sb $v0, 0x24($a1)
    addiu $v0, $a0, 0x1
9:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004899C ItemBoxPickItem
# WHAT IT DOES: Picks the item a box gives.
# HOW: As ItemBoxPickShot with a table of its own. A rider with bit 24 of his flags gets a number from the common walk
#   and a table that does not look at his place.
# Entry: the rider, the boxes. Exit: the item, 1 to 10.
.section .text.ItemBoxPickItem, "ax", @progbits
.globl ItemBoxPickItem
ItemBoxPickItem:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0xB84($s0)
    lui $v1, 0x100                       # 0x01000000
    and $v0, $v0, $v1
    beq $v0, $zero, 2f
     addu $s1, $a1, $zero
    jal RandomNextSecond
     nop
    andi $a1, $v0, 0xFF
    addu $a2, $zero, $zero
1:
    lui $v0, %hi(item_chances_special)
    addu $v0, $v0, $a2
    lbu $v0, %lo(item_chances_special)($v0)
    slt $v0, $v0, $a1
    beq $v0, $zero, 11f
     addiu $v0, $a2, 0x1
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x9
    bne $v0, $zero, 1b
     addiu $v0, $a2, 0x1
    j 11f
     nop
2:
    lbu $v0, 0xBC4($s0)
    addu $v0, $s1, $v0
    jal RandomAt
     lbu $a0, 0x20($v0)
    andi $a1, $v0, 0xFF
    lbu $a0, 0xBC4($s0)
    addu $a2, $zero, $zero
    lui $v1, %hi(item_chances)
    addiu $v1, $v1, %lo(item_chances)
    sll $v0, $a0, 3
    addu $v0, $v0, $a0
    addu $v1, $v0, $v1
3:
    lbu $v0, 0x0($v1)
    slt $v0, $v0, $a1
    beql $v0, $zero, 4f
     addu $a0, $s1, $a0
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x9
    bne $v0, $zero, 3b
     addiu $v1, $v1, 0x1
    addu $a0, $s1, $a0
4:
    lbu $v1, 0x18($a0)
    li $v0, 0x1
    beq $v1, $v0, 7f
     nop
    slti $v0, $v1, 0x2
    beql $v0, $zero, 5f
     li $v0, 0x2
    beq $v1, $zero, 6f
     nop
    j 11f
     addiu $v0, $a2, 0x1
5:
    beq $v1, $v0, 8f
     nop
    li $v0, 0x3
    beq $v1, $v0, 9f
     addiu $v0, $a2, 0x1
    j 11f
     nop
6:
    lbu $v0, 0x20($a0)
    j 10f
     addiu $v0, $v0, 0x1
7:
    lbu $v0, 0x20($a0)
    j 10f
     addiu $v0, $v0, -0x1
8:
    lbu $v0, 0x20($a0)
    j 10f
     addiu $v0, $v0, 0x3
9:
    lbu $v0, 0x20($a0)
    addiu $v0, $v0, -0x3
10:
    sb $v0, 0x20($a0)
    addiu $v0, $a2, 0x1
11:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80048AE8 ItemBoxRun
# WHAT IT DOES: Runs one item box: sells, opens, and comes back.
# HOW: A rider touches it a little &at the ground. One without the coins only hears a sound, unless is_computer lets him
#   have it for what he has. Item 7 leaves a thing on the course: when too few places for those are free it is
#   turned into item 10. While nobody buys, one number of the common walk is used up each frame. The sign turns
#   half round, the box is gone; then it turns back and the box falls into place from &at. The sign bobs up and
#   down all the time.
# Entry: the box, all boxes. Exit: what the rider holds, the race's free places.
.section .text.ItemBoxRun, "ax", @progbits
.globl ItemBoxRun
ItemBoxRun:
    addiu $sp, $sp, -0x50
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $s4, 0x48($sp)
    addu $s4, $a1, $zero
    sw $ra, 0x4C($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    lb $v1, 0x80($s1)
    addu $s2, $v0, $zero
    li $v0, 0x1
    beq $v1, $v0, 11f
     addu $a1, $v1, $zero
    slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 19f
     nop
1:
    beq $v1, $v0, 13f
     li $v0, 0x3
    beq $v1, $v0, 15f
     nop
    j 19f
     nop
2:
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 19f
     addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    addiu $s3, $s1, 0x50
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    addu $a0, $s0, $zero
    li $a1, -0x1
    lw $v0, 0x14($sp)
    lui $a2, 0x10                        # 0x00100000
    lui $v1, 0x10                        # 0x00100000
    addu $v0, $v0, $v1
    jal TouchFindRider
     sw $v0, 0x14($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 10f
     addiu $a0, $s1, 0x3C
    lbu $v0, 0x80($s1)
    lb $a1, 0x81($s1)
    addiu $v0, $v0, 0x1
    jal BoxBurstMake
     sb $v0, 0x80($s1)
    lw $v0, 0xB6C($s0)
    slti $v0, $v0, 0x64
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    lbu $v0, 0xBDA($s0)
    beql $v0, $zero, 9f
     addu $a0, $s3, $zero
3:
    jal PurseAddCoins
     li $a1, -0x64
    lb $v0, 0x81($s1)
    beq $v0, $zero, 7f
     li $s3, 0x7
    lbu $v0, 0xBD4($s0)
    bne $v0, $s3, 4f
     addu $a0, $s0, $zero
    lbu $v0, 0x5B($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0x5B($s2)
4:
    jal ItemBoxPickItem
     addu $a1, $s4, $zero
    addu $v1, $v0, $zero
    sb $v1, 0xBD4($s0)
    lbu $v0, 0x5B($s2)
    sltiu $v0, $v0, 0x6
    beq $v0, $zero, 5f
     andi $v0, $v1, 0xFF
    bne $v0, $s3, 6f
     li $v0, 0xA
    sb $v0, 0xBD4($s0)
5:
    lbu $v0, 0xBD4($s0)
    bne $v0, $s3, 6f
     nop
    lbu $v0, 0x5B($s2)
    addiu $v0, $v0, -0x1
    sb $v0, 0x5B($s2)
6:
    lbu $v0, 0xBD8($s0)
    ori $v0, $v0, 0x2
    j 8f
     sb $v0, 0xBD8($s0)
7:
    addu $a0, $s0, $zero
    jal ItemBoxPickShot
     addu $a1, $s4, $zero
    lbu $v1, 0xBD8($s0)
    sb $v0, 0xBD2($s0)
    li $v0, 0x3
    sb $v0, 0xBD3($s0)
    ori $v1, $v1, 0x1
    sb $v1, 0xBD8($s0)
8:
    addiu $a0, $s1, 0x50
    jal SoundAt
     li $a1, 0x8
    j 19f
     nop
9:
    jal SoundAt
     li $a1, 0x9
    j 19f
     nop
10:
    lbu $v0, 0x79($s2)
    bne $v0, $zero, 19f
     nop
    jal RandomNextSecond
     nop
    j 19f
     nop
11:
    lh $v1, 0x7C($s1)
    li $v0, 0x1000
    beq $v1, $v0, 12f
     addu $a0, $v1, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 17f
     addiu $v0, $a0, 0x100
    j 16f
     andi $v0, $v0, 0x1FFF
12:
    addiu $v0, $a1, 0x1
    sb $v0, 0x80($s1)
    li $v0, 0x4
    j 19f
     sh $v0, 0x7E($s1)
13:
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 14f
     nop
    lhu $v0, 0x7E($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x7E($s1)
14:
    lh $v0, 0x7E($s1)
    bne $v0, $zero, 19f
     nop
    lbu $v0, 0x80($s1)
    addiu $v0, $v0, 0x1
    j 19f
     sb $v0, 0x80($s1)
15:
    lh $v0, 0x7C($s1)
    beq $v0, $zero, 18f
     addu $v1, $v0, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 17f
     addiu $v0, $v1, 0x100
    andi $v0, $v0, 0x1FFF
16:
    sh $v0, 0x7C($s1)
17:
    lhu $a1, 0x7C($s1)
    jal TurnY
     addu $a0, $s1, $zero
    j 19f
     nop
18:
    lw $v0, 0x78($s1)
    lui $v1, 0x30                        # 0x00300000
    sb $zero, 0x80($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x54($s1)
19:
    lb $v0, 0x80($s1)
    bne $v0, $zero, 22f
     nop
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 20f
     addu $s0, $zero, $zero
    lw $v1, 0x54($s1)
    lw $v0, 0x78($s1)
    slt $v0, $v0, $v1
    beq $v0, $zero, 20f
     lui $v0, 0xFFFA                      # 0xFFFA0000
    addu $v0, $v1, $v0
    sw $v0, 0x54($s1)
    addu $s0, $zero, $zero
20:
    addu $a0, $s0, $zero
21:
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 21b
     addu $a0, $s0, $zero
22:
    lui $a0, %hi(frame_counter)
    lhu $a0, %lo(frame_counter)($a0)
    lw $v0, 0x78($s1)
    sll $a0, $a0, 8
    andi $a0, $a0, 0x1F00
    jal Sine
     sw $v0, 0x18($s1)
    lw $v1, 0x18($s1)
    addu $s0, $zero, $zero
    lui $a0, 0x20                        # 0x00200000
    sll $v0, $v0, 5
    addu $v1, $v1, $a0
    addu $v1, $v1, $v0
    sw $v1, 0x18($s1)
    addu $a0, $s0, $zero
23:
    jal FacingModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 23b
     addu $a0, $s0, $zero
    lw $ra, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80048E34 ItemBoxesLoad
# WHAT IT DOES: Starts the loading of the item boxes and sets up their luck.
# HOW: The model files are common ones, the list belongs to the course. The walks through the random numbers get a
#   start and a step for each place in the race.
# Entry: the task, its set filled in. Exit: nothing.
.section .text.ItemBoxesLoad, "ax", @progbits
.globl ItemBoxesLoad
ItemBoxesLoad:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal CommonLoadPlainFile
     sw $s0, 0x10($sp)
    jal CommonLoadPackedFile
     sw $v0, 0x0($s2)
    lh $v1, 0x14($s2)
    sw $v0, 0x4($s2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(item_box_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(item_box_files)($a0)
    lui $a1, %hi(item_box_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(item_box_files+0x4)($a1)
    lui $a2, %hi(item_box_files+0x8)
    addu $a2, $a2, $v0
    lw $a2, %lo(item_box_files+0x8)($a2)
    jal LoadPacked
     addu $s1, $zero, $zero
    lui $a0, %hi(ItemBoxesFree)
    addiu $a0, $a0, %lo(ItemBoxesFree)
    sw $v0, 0xC($s2)
    jal TaskSetEnd
     sw $zero, 0x8($s2)
1:
    jal RandomNext
     addu $s0, $s2, $s1
    andi $v0, $v0, 0x3
    jal RandomNext
     sb $v0, 0x18($s0)
    andi $v0, $v0, 0x3
    jal RandomNext
     sb $v0, 0x1C($s0)
    jal RandomNext
     sb $v0, 0x20($s0)
    addiu $s1, $s1, 0x1
    sb $v0, 0x24($s0)
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     nop
    lui $a0, %hi(ItemBoxesSetOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ItemBoxesSetOut)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80048F0C ItemBoxPlaceOne
# WHAT IT DOES: Sets up one item box in its place.
# HOW: The sign is not turned, the box faces as the list says; both have a model for each kind.
# Entry: all boxes, which one. Exit: nothing.
.section .text.ItemBoxPlaceOne, "ax", @progbits
.globl ItemBoxPlaceOne
ItemBoxPlaceOne:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $a0, 0x8($s1)
    sll $v1, $s3, 5
    lw $v0, 0x10($s1)
    addu $v1, $v1, $s3
    sll $s0, $s3, 4
    addu $v0, $s0, $v0
    lw $v0, 0x8($v0)
    sll $s2, $v1, 2
    addu $a0, $s2, $a0
    sw $v0, 0x78($a0)
    lw $a0, 0x8($s1)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $a0, $s2, $a0
    lw $a0, 0x8($s1)
    li $a2, 0xC
    lw $a1, 0x10($s1)
    addu $a0, $s2, $a0
    addiu $a0, $a0, 0x14
    addu $a1, $s0, $a1
    jal memcpy
     addiu $a1, $a1, 0x4
    lw $v0, 0x10($s1)
    addu $s0, $s0, $v0
    lh $v0, 0x0($s0)
    bne $v0, $zero, 1f
     nop
    lw $v0, 0x8($s1)
    lui $v1, %hi(shot_sign_model)
    addiu $v1, $v1, %lo(shot_sign_model)
    j 2f
     addu $v0, $s2, $v0
1:
    lw $v0, 0x8($s1)
    lui $v1, %hi(item_sign_model)
    addiu $v1, $v1, %lo(item_sign_model)
    addu $v0, $s2, $v0
2:
    sw $v1, 0x20($v0)
    lw $v1, 0x8($s1)
    sll $v0, $s3, 5
    addu $v0, $v0, $s3
    lw $a0, 0x0($s1)
    sll $s2, $v0, 2
    addu $v1, $s2, $v1
    sw $a0, 0x24($v1)
    lw $v0, 0x8($s1)
    lw $v1, 0x4($s1)
    addu $v0, $s2, $v0
    sw $v1, 0x28($v0)
    lw $v0, 0x8($s1)
    addu $v0, $s2, $v0
    sw $zero, 0x2C($v0)
    lw $v0, 0x10($s1)
    sll $s0, $s3, 4
    lw $a0, 0x8($s1)
    addu $v0, $s0, $v0
    lhu $a1, 0x2($v0)
    addu $a0, $a0, $s2
    jal TurnY
     addiu $a0, $a0, 0x3C
    lw $a0, 0x8($s1)
    li $a2, 0xC
    lw $a1, 0x10($s1)
    addu $a0, $s2, $a0
    addiu $a0, $a0, 0x50
    addu $a1, $s0, $a1
    jal memcpy
     addiu $a1, $a1, 0x4
    lw $v0, 0x10($s1)
    addu $s0, $s0, $v0
    lh $v0, 0x0($s0)
    bne $v0, $zero, 3f
     nop
    lw $v0, 0x8($s1)
    lui $v1, %hi(shot_box_model)
    addiu $v1, $v1, %lo(shot_box_model)
    j 4f
     addu $v0, $s2, $v0
3:
    lw $v0, 0x8($s1)
    lui $v1, %hi(item_box_model)
    addiu $v1, $v1, %lo(item_box_model)
    addu $v0, $s2, $v0
4:
    sw $v1, 0x5C($v0)
    lw $v0, 0x8($s1)
    sll $v1, $s3, 5
    addu $v1, $v1, $s3
    lw $a0, 0x0($s1)
    sll $v1, $v1, 2
    addu $v0, $v1, $v0
    sw $a0, 0x60($v0)
    lw $v0, 0x8($s1)
    lw $a0, 0x4($s1)
    addu $v0, $v1, $v0
    sw $a0, 0x64($v0)
    lw $v0, 0x8($s1)
    addu $v0, $v1, $v0
    sw $zero, 0x68($v0)
    lw $v0, 0x8($s1)
    addu $v0, $v1, $v0
    sb $zero, 0x80($v0)
    lw $v0, 0x8($s1)
    addu $v0, $v1, $v0
    sh $zero, 0x7C($v0)
    lw $a0, 0x10($s1)
    lw $a1, 0x8($s1)
    sll $v0, $s3, 4
    addu $v0, $v0, $a0
    lhu $v0, 0x0($v0)
    addu $v1, $v1, $a1
    sb $v0, 0x81($v1)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80049104 ItemBoxesSetOut
# WHAT IT DOES: Sets out the item boxes once their list is loaded.
# HOW: Counts the list, takes memory for that many and sets up each.
# Entry: the task. Exit: nothing.
.section .text.ItemBoxesSetOut, "ax", @progbits
.globl ItemBoxesSetOut
ItemBoxesSetOut:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s0, 0x18($sp)
    lw $v0, 0xC($s1)
    lw $v1, 0x0($v0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($s1)
    lw $a0, 0x10($s1)
    sh $zero, 0x16($s1)
    lh $v1, 0x0($a0)
    li $v0, -0x1
    beq $v1, $v0, 2f
     addu $v1, $a0, $zero
    li $a0, -0x1
1:
    lhu $v0, 0x16($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x16($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 12
    addu $v0, $v0, $v1
    lh $v0, 0x0($v0)
    bne $v0, $a0, 1b
     nop
2:
    lh $v0, 0x16($s1)
    sll $a0, $v0, 5
    addu $a0, $a0, $v0
    jal TaskGetBlock
     sll $a0, $a0, 2
    lh $v1, 0x16($s1)
    addu $s0, $zero, $zero
    blez $v1, 4f
     sw $v0, 0x8($s1)
    addu $a0, $s1, $zero
3:
    jal ItemBoxPlaceOne
     addu $a1, $s0, $zero
    lh $v0, 0x16($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 3b
     addu $a0, $s1, $zero
4:
    lui $a0, %hi(ItemBoxesRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ItemBoxesRun)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800491CC ItemBoxesRun
# WHAT IT DOES: Runs all item boxes.
# HOW: One after the other.
# Entry: the task. Exit: nothing.
.section .text.ItemBoxesRun, "ax", @progbits
.globl ItemBoxesRun
ItemBoxesRun:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x16($s1)
    blez $v0, 2f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
1:
    lw $a0, 0x8($s1)
    addu $a1, $s1, $zero
    jal ItemBoxRun
     addu $a0, $a0, $s2
    lh $v0, 0x16($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x84
2:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80049230 ItemBoxesFree
# WHAT IT DOES: Gives back the memory of the item boxes.
# HOW: Frees the two model files, the boxes and the list.
# Entry: the task. Exit: nothing.
.section .text.ItemBoxesFree, "ax", @progbits
.globl ItemBoxesFree
ItemBoxesFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    lw $a0, 0x8($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    sw $v0, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80049280 ItemBoxesMake
# WHAT IT DOES: Puts a set of item boxes on the course.
# HOW: Makes their task.
# Entry: which set. Exit: nothing.
.section .text.ItemBoxesMake, "ax", @progbits
.globl ItemBoxesMake
ItemBoxesMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(ItemBoxesLoad)
    addiu $a0, $a0, %lo(ItemBoxesLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xEA
    bnel $v0, $zero, 1f
     sh $s0, 0x14($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
