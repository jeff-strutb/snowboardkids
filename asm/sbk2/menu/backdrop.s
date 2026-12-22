# The places the menus' and scenes' actors stand in (a town, a mountain, a
# beach): the ground and sky models, their light, and the small things that
# move in them.

.set noreorder
.set noat
.set nomacro

# @routine 80000450 PlaceShow
# WHAT IT DOES: Shows a place or hides it.
# HOW: Sets its mark.
# Entry: the place, 1 or 0. Exit: nothing.
.section .text.PlaceShow, "ax", @progbits
.globl PlaceShow
PlaceShow:
    jr $ra
     sb $a1, 0x87($a0)

# @routine 80000458 PlaceKindCount
# WHAT IT DOES: Tells how many kinds of place there are. Nothing is known to reach it.
# HOW: A constant; the table's last one, OPENING, has no model.
# Entry: nothing. Exit: 14.
.section .text.PlaceKindCount, "ax", @progbits
.globl PlaceKindCount
PlaceKindCount:
    jr $ra
     li $v0, 0xE

# @routine 80000460 PlaceLight
# WHAT IT DOES: Lights a view as its place asks.
# HOW: Three lights of the place's colour: a full one, one at a quarter of its brightness and one at half, both without colour. The table gives the ambient light.
# Entry: the place, room for the lights, room for the ambient colour. Exit: both filled.
.section .text.PlaceLight, "ax", @progbits
.globl PlaceLight
PlaceLight:
    addiu $sp, $sp, -0x18
    addu $t2, $a0, $zero
    addu $t0, $a1, $zero
    sw $ra, 0x10($sp)
    lh $v1, 0x84($t2)
    addu $a3, $a2, $zero
    lui $a1, 0x5555                      # 0x55550000
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(place_kinds)
    addiu $v1, $v1, %lo(place_kinds)
    addu $a2, $v0, $v1
    lbu $v0, 0x34($a2)
    lbu $v1, 0x35($a2)
    lbu $a0, 0x36($a2)
    ori $a1, $a1, 0x5556
    addu $v0, $v0, $v1
    addu $v0, $v0, $a0
    mult $v0, $a1
    sra $v0, $v0, 31
    mfhi $t3
    subu $v0, $t3, $v0
    addu $a1, $v0, $zero
    srl $v0, $a1, 31
    addu $v0, $a1, $v0
    bgez $a1, 1f
     sra $t1, $v0, 1
    addiu $a1, $a1, 0x3
1:
    li $v1, 0x7F
    sb $zero, 0x4($t0)
    sb $v1, 0x5($t0)
    sb $v1, 0x6($t0)
    lbu $v0, 0x34($a2)
    sb $v0, 0x0($t0)
    lbu $v0, 0x35($a2)
    sb $v0, 0x1($t0)
    lbu $a0, 0x36($a2)
    sra $v0, $a1, 2
    sb $v0, 0x8($t0)
    sb $v0, 0x9($t0)
    sb $v0, 0xA($t0)
    li $v0, -0x7F
    sb $v1, 0xC($t0)
    sb $v1, 0xD($t0)
    sb $zero, 0xE($t0)
    sb $v0, 0x14($t0)
    sb $v1, 0x15($t0)
    sb $zero, 0x16($t0)
    sb $t1, 0x10($t0)
    sb $t1, 0x11($t0)
    sb $t1, 0x12($t0)
    sb $a0, 0x2($t0)
    lbu $v0, 0x38($a2)
    sb $v0, 0x0($a3)
    lbu $v0, 0x39($a2)
    sb $v0, 0x1($a3)
    lbu $v0, 0x3A($a2)
    sb $v0, 0x2($a3)
    lw $v0, 0x0($t2)
    lhu $a0, 0xDA($v0)
    li $a1, 0x3
    jal ViewGroupSetLights
     addu $a2, $t0, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000056C PlaceOpen
# WHAT IT DOES: Sets a place up: loads its models and makes the tasks of the things that move in it.
# HOW: Ground and sky share the loaded files. A kind whose mark is not 0xFFFF gets no model; no kind in the table is like that.
# Entry: the place, its kind, the view it is drawn in. Exit: 0, or 1 when it got no model.
.section .text.PlaceOpen, "ax", @progbits
.globl PlaceOpen
PlaceOpen:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    li $v0, 0x1
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sh $a1, 0x84($s0)
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sb $v0, 0x87($s0)
    sll $v0, $a1, 4
    subu $v0, $v0, $a1
    sll $v0, $v0, 2
    lui $v1, %hi(place_kinds)
    addiu $v1, $v1, %lo(place_kinds)
    addu $s3, $v0, $v1
    sw $a2, 0x0($s0)
    sb $zero, 0x86($s0)
    lhu $v1, 0x32($s3)
    ori $v0, $zero, 0xFFFF
    bne $v1, $v0, 5f
     li $v0, 0x1
    lw $a0, 0x8($s3)
    jal LoadPlain
     lw $a1, 0xC($s3)
    sw $v0, 0x4($s0)
    lw $a0, 0x10($s3)
    lw $a1, 0x14($s3)
    jal LoadPacked
     lw $a2, 0x18($s3)
    addiu $a0, $s0, 0xC
    lui $s1, %hi(identity_matrix)
    addiu $s1, $s1, %lo(identity_matrix)
    addu $a1, $s1, $zero
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x8($s0)
    lw $v0, 0x4($s0)
    lw $v1, 0x8($s0)
    sw $zero, 0x38($s0)
    sw $v0, 0x30($s0)
    sw $v1, 0x34($s0)
    lw $v0, 0x1C($s3)
    sw $v0, 0x2C($s0)
    lw $v0, 0x24($s3)
    beq $v0, $zero, 1f
     addiu $a0, $s0, 0x48
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x4($s0)
    lw $v1, 0x8($s0)
    sw $v0, 0x6C($s0)
    sw $v1, 0x70($s0)
    lw $v0, 0x24($s3)
    j 2f
     sw $v0, 0x68($s0)
1:
    sw $zero, 0x68($s0)
    sw $zero, 0x70($s0)
    sw $zero, 0x6C($s0)
2:
    sw $zero, 0x74($s0)
    lh $v0, 0x30($s3)
    blez $v0, 6f
     addu $s1, $zero, $zero
    addu $s2, $zero, $zero
3:
    lw $v0, 0x2C($s3)
    addu $a1, $zero, $zero
    addu $v0, $s2, $v0
    lw $a0, 0x0($v0)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    beq $v0, $zero, 4f
     nop
    sw $s0, 0x0($v0)
    sb $s1, 0x4($v0)
    sb $zero, 0x5($v0)
4:
    lh $v0, 0x30($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0x24
    j 7f
     addu $v0, $zero, $zero
5:
    sw $zero, 0x4($s0)
    sw $zero, 0x8($s0)
    sw $zero, 0x30($s0)
    sw $zero, 0x34($s0)
    sw $zero, 0x38($s0)
    sw $zero, 0x2C($s0)
    sw $zero, 0x6C($s0)
    sw $zero, 0x70($s0)
    sw $zero, 0x68($s0)
    j 7f
     sw $zero, 0x74($s0)
6:
    addu $v0, $zero, $zero
7:
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80000710 PlaceClose
# WHAT IT DOES: Gives a place's memory back and ends the things in it.
# HOW: Frees both files; the tasks see the mark and end themselves.
# Entry: the place. Exit: nothing.
.section .text.PlaceClose, "ax", @progbits
.globl PlaceClose
PlaceClose:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x4($s0)
    beq $v0, $zero, 1f
     li $v0, 0x1
    lw $a0, 0x8($s0)
    jal BlockFree
     nop
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    sw $v0, 0x4($s0)
    li $v0, 0x1
1:
    sb $v0, 0x86($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80000760 PlaceDraw
# WHAT IT DOES: Draws a place's ground and sky.
# HOW: Asks for each in the place's view, if it is loaded and the place is shown.
# Entry: the place. Exit: nothing.
.section .text.PlaceDraw, "ax", @progbits
.globl PlaceDraw
PlaceDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lb $v0, 0x87($s0)
    beq $v0, $zero, 2f
     nop
    lw $v0, 0x30($s0)
    beq $v0, $zero, 1f
     nop
    lw $v0, 0x0($s0)
    lhu $a0, 0x16($v0)
    jal ModelShow
     addiu $a1, $s0, 0xC
1:
    lw $v0, 0x6C($s0)
    beq $v0, $zero, 2f
     nop
    lw $v0, 0x0($s0)
    lhu $a0, 0x16($v0)
    jal FullModelShow
     addiu $a1, $s0, 0x48
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800007C4 PlaceDrawModel
# WHAT IT DOES: Draws a model that stands in a place.
# HOW: Asks for it in the place's view, if the place is shown.
# Entry: the place, the model. Exit: nothing.
.section .text.PlaceDrawModel, "ax", @progbits
.globl PlaceDrawModel
PlaceDrawModel:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lb $v0, 0x87($a0)
    beq $v0, $zero, 1f
     nop
    lw $v0, 0x0($a0)
    jal ModelShow
     lhu $a0, 0x16($v0)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800007F0 PlaceSpinnerStart
# WHAT IT DOES: Starts a thing in the town that turns round and round.
# HOW: Takes its model and spot from the place's table and loads the place's files for itself.
# Entry: the task. Exit: nothing.
.section .text.PlaceSpinnerStart, "ax", @progbits
.globl PlaceSpinnerStart
PlaceSpinnerStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s1)
    lh $v0, 0x84($v0)
    lui $a0, %hi(PlaceSpinnerEnd)
    addiu $a0, $a0, %lo(PlaceSpinnerEnd)
    lb $v1, 0x4($s1)
    sll $s0, $v0, 4
    subu $s0, $s0, $v0
    sll $s0, $s0, 2
    lui $v0, %hi(place_kinds)
    addiu $v0, $v0, %lo(place_kinds)
    addu $s0, $s0, $v0
    sll $v0, $v1, 3
    lw $s2, 0x2C($s0)
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    jal TaskSetEnd
     addu $s2, $s2, $v0
    addiu $a0, $s1, 0x8
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x8($s0)
    jal LoadPlain
     lw $a1, 0xC($s0)
    sw $v0, 0x2C($s1)
    lw $a0, 0x10($s0)
    lw $a1, 0x14($s0)
    jal LoadPacked
     lw $a2, 0x18($s0)
    sw $v0, 0x30($s1)
    sw $zero, 0x34($s1)
    lw $v0, 0x4($s2)
    sw $v0, 0x28($s1)
    lw $v0, 0x8($s2)
    sw $v0, 0x1C($s1)
    lw $v0, 0xC($s2)
    sw $v0, 0x20($s1)
    lw $v0, 0x10($s2)
    lui $a0, %hi(PlaceSpinnerUpdate)
    addiu $a0, $a0, %lo(PlaceSpinnerUpdate)
    sh $zero, 0x44($s1)
    jal TaskSetStep
     sw $v0, 0x24($s1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800008D0 PlaceSpinnerUpdate
# WHAT IT DOES: Turns such a thing and draws it, until its place ends.
# HOW: The table gives the angle it turns by in a frame.
# Entry: the task. Exit: nothing.
.section .text.PlaceSpinnerUpdate, "ax", @progbits
.globl PlaceSpinnerUpdate
PlaceSpinnerUpdate:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $a1, 0x0($s1)
    lh $v0, 0x84($a1)
    lb $a0, 0x4($s1)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a0, 3
    addu $v0, $v0, $a0
    lui $at, %hi(place_kinds+0x2C)
    addu $at, $at, $v1
    lw $v1, %lo(place_kinds+0x2C)($at)
    lb $a0, 0x86($a1)
    sll $v0, $v0, 2
    beq $a0, $zero, 1f
     addu $s0, $v1, $v0
    jal TaskEnd
     nop
1:
    lw $v0, 0x14($s0)
    lhu $v1, 0x44($s1)
    addiu $s0, $s1, 0x8
    addu $a0, $s0, $zero
    addu $v1, $v1, $v0
    andi $a1, $v1, 0xFFFF
    jal TurnY
     sh $v1, 0x44($s1)
    lw $a0, 0x0($s1)
    jal PlaceDrawModel
     addu $a1, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80000968 PlaceSpinnerEnd
# WHAT IT DOES: Gives back the memory of a thing that turned.
# HOW: Frees both files.
# Entry: the task. Exit: nothing.
.section .text.PlaceSpinnerEnd, "ax", @progbits
.globl PlaceSpinnerEnd
PlaceSpinnerEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x30($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x30($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800009A0 PlaceSwingStart
# WHAT IT DOES: Starts a thing in the town that swings to and fro, as a sign does.
# HOW: As PlaceSpinnerStart; its spot is set when it is drawn.
# Entry: the task. Exit: nothing.
.section .text.PlaceSwingStart, "ax", @progbits
.globl PlaceSwingStart
PlaceSwingStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s1)
    lh $v0, 0x84($v0)
    lui $a0, %hi(PlaceSwingEnd)
    addiu $a0, $a0, %lo(PlaceSwingEnd)
    lb $v1, 0x4($s1)
    sll $s0, $v0, 4
    subu $s0, $s0, $v0
    sll $s0, $s0, 2
    lui $v0, %hi(place_kinds)
    addiu $v0, $v0, %lo(place_kinds)
    addu $s0, $s0, $v0
    sll $v0, $v1, 3
    lw $s2, 0x2C($s0)
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    jal TaskSetEnd
     addu $s2, $s2, $v0
    addiu $a0, $s1, 0x8
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x8($s0)
    jal LoadPlain
     lw $a1, 0xC($s0)
    sw $v0, 0x2C($s1)
    lw $a0, 0x10($s0)
    lw $a1, 0x14($s0)
    jal LoadPacked
     lw $a2, 0x18($s0)
    sw $v0, 0x30($s1)
    sw $zero, 0x34($s1)
    lw $v0, 0x4($s2)
    lui $a0, %hi(PlaceSwingUpdate)
    addiu $a0, $a0, %lo(PlaceSwingUpdate)
    sh $zero, 0x44($s1)
    jal TaskSetStep
     sw $v0, 0x28($s1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80000A68 PlaceSwingUpdate
# WHAT IT DOES: Swings such a thing and draws it, until its place ends.
# HOW: State 0 swings away until the angle passes the limit, state 1 back until it passes the other one. A step below 0 starts to the other side.
# Entry: the task. Exit: nothing.
.section .text.PlaceSwingUpdate, "ax", @progbits
.globl PlaceSwingUpdate
PlaceSwingUpdate:
    addiu $sp, $sp, -0x60
    sw $s1, 0x54($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s0, 0x50($sp)
    lw $a1, 0x0($s1)
    lh $v0, 0x84($a1)
    lb $a0, 0x4($s1)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a0, 3
    addu $v0, $v0, $a0
    lui $at, %hi(place_kinds+0x2C)
    addu $at, $at, $v1
    lw $v1, %lo(place_kinds+0x2C)($at)
    lb $a0, 0x86($a1)
    sll $v0, $v0, 2
    beq $a0, $zero, 1f
     addu $s2, $v1, $v0
    jal TaskEnd
     nop
1:
    lb $v1, 0x5($s1)
    beq $v1, $zero, 2f
     li $v0, 0x1
    beq $v1, $v0, 5f
     nop
    j 7f
     nop
2:
    lw $v0, 0x18($s2)
    lhu $v1, 0x44($s1)
    addu $a0, $v1, $v0
    sh $a0, 0x44($s1)
    lw $v0, 0x18($s2)
    blez $v0, 3f
     sll $v0, $a0, 16
    lw $v1, 0x1C($s2)
    sra $v0, $v0, 16
    slt $v1, $v1, $v0
    beq $v1, $zero, 7f
     li $v0, 0x1
    j 4f
     nop
3:
    lw $v1, 0x1C($s2)
    sra $v0, $v0, 16
    subu $v1, $zero, $v1
    slt $v0, $v0, $v1
    beq $v0, $zero, 7f
     li $v0, 0x1
4:
    j 7f
     sb $v0, 0x5($s1)
5:
    lw $v0, 0x18($s2)
    lhu $v1, 0x44($s1)
    subu $a0, $v1, $v0
    sh $a0, 0x44($s1)
    lw $v0, 0x18($s2)
    blez $v0, 6f
     sll $v0, $a0, 16
    lw $v1, 0x1C($s2)
    sra $v0, $v0, 16
    subu $v1, $zero, $v1
    slt $v0, $v0, $v1
    beq $v0, $zero, 7f
     nop
    j 7f
     sb $zero, 0x5($s1)
6:
    lw $v1, 0x1C($s2)
    sra $v0, $v0, 16
    slt $v1, $v1, $v0
    bnel $v1, $zero, 7f
     sb $zero, 0x5($s1)
7:
    lhu $a1, 0x16($s2)
    jal TurnY
     addiu $a0, $sp, 0x10
    lhu $a1, 0x44($s1)
    addiu $s0, $sp, 0x30
    jal TurnZ
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    addiu $s0, $s1, 0x8
    jal XformJoin
     addu $a2, $s0, $zero
    lw $v0, 0x8($s2)
    lw $a0, 0x0($s1)
    sw $v0, 0x1C($s1)
    lw $v0, 0xC($s2)
    sw $v0, 0x20($s1)
    lw $v0, 0x10($s2)
    addu $a1, $s0, $zero
    jal PlaceDrawModel
     sw $v0, 0x24($s1)
    lw $ra, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80000BF4 PlaceSwingEnd
# WHAT IT DOES: Gives back the memory of a thing that swung.
# HOW: Frees both files.
# Entry: the task. Exit: nothing.
.section .text.PlaceSwingEnd, "ax", @progbits
.globl PlaceSwingEnd
PlaceSwingEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x30($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x30($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80000C2C PlacePictureStart
# WHAT IT DOES: Starts the moving picture that stands in the mountain place.
# HOW: Loads the sprite the place's table names.
# Entry: the task. Exit: nothing.
.section .text.PlacePictureStart, "ax", @progbits
.globl PlacePictureStart
PlacePictureStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s1)
    lh $v0, 0x84($v0)
    lui $a0, %hi(PlacePictureEnd)
    addiu $a0, $a0, %lo(PlacePictureEnd)
    lb $a1, 0x4($s1)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a1, 3
    lui $s0, %hi(place_kinds+0x2C)
    addu $s0, $s0, $v1
    lw $s0, %lo(place_kinds+0x2C)($s0)
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    jal TaskSetEnd
     addu $s0, $s0, $v0
    lh $a1, 0x16($s0)
    jal SpriteOpen
     addiu $a0, $s1, 0x8
    lui $a0, %hi(PlacePictureUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PlacePictureUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80000CAC PlacePictureUpdate
# WHAT IT DOES: Plays that picture over and over and draws it, until its place ends.
# HOW: State 0 starts the row the table names, state 1 steps it.
# Entry: the task. Exit: nothing.
.section .text.PlacePictureUpdate, "ax", @progbits
.globl PlacePictureUpdate
PlacePictureUpdate:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s1, 0x2C($sp)
    lw $a1, 0x0($s0)
    lh $v0, 0x84($a1)
    lb $a0, 0x4($s0)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a0, 3
    addu $v0, $v0, $a0
    lui $at, %hi(place_kinds+0x2C)
    addu $at, $at, $v1
    lw $v1, %lo(place_kinds+0x2C)($at)
    lb $a0, 0x86($a1)
    sll $v0, $v0, 2
    beq $a0, $zero, 1f
     addu $s1, $v1, $v0
    jal TaskEnd
     nop
1:
    lb $v1, 0x5($s0)
    beq $v1, $zero, 2f
     li $v0, 0x1
    beq $v1, $v0, 3f
     addiu $a0, $s0, 0x8
    j 4f
     nop
2:
    addiu $a0, $s0, 0x8
    lh $a2, 0x1A($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    li $v0, 0x1
    j 4f
     sb $v0, 0x5($s0)
3:
    jal SpriteAdvance
     lui $a1, 0x1                         # 0x00010000
4:
    lw $v1, 0x0($s0)
    lb $v0, 0x87($v1)
    beq $v0, $zero, 5f
     nop
    lw $v0, 0x0($v1)
    lw $v1, 0x10($s1)
    lhu $a1, 0x16($v0)
    sw $v1, 0x10($sp)
    lw $v0, 0x1C($s1)
    sw $v0, 0x14($sp)
    lw $v0, 0x1C($s1)
    sw $zero, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v0, 0x18($sp)
    lw $a2, 0x8($s1)
    lw $a3, 0xC($s1)
    jal SpriteDraw
     addiu $a0, $s0, 0x8
5:
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80000DA4 PlacePictureEnd
# WHAT IT DOES: Gives back that picture's memory.
# HOW: Hands the sprite on.
# Entry: the task. Exit: nothing.
.section .text.PlacePictureEnd, "ax", @progbits
.globl PlacePictureEnd
PlacePictureEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80000DC0 PlaceStillStart
# WHAT IT DOES: Starts a thing in the jungle that stands still.
# HOW: As PlaceSwingStart, without an angle.
# Entry: the task. Exit: nothing.
.section .text.PlaceStillStart, "ax", @progbits
.globl PlaceStillStart
PlaceStillStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s1)
    lh $v0, 0x84($v0)
    lui $a0, %hi(PlaceStillEnd)
    addiu $a0, $a0, %lo(PlaceStillEnd)
    lb $v1, 0x4($s1)
    sll $s0, $v0, 4
    subu $s0, $s0, $v0
    sll $s0, $s0, 2
    lui $v0, %hi(place_kinds)
    addiu $v0, $v0, %lo(place_kinds)
    addu $s0, $s0, $v0
    sll $v0, $v1, 3
    lw $s2, 0x2C($s0)
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    jal TaskSetEnd
     addu $s2, $s2, $v0
    addiu $a0, $s1, 0x8
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x8($s0)
    jal LoadPlain
     lw $a1, 0xC($s0)
    sw $v0, 0x2C($s1)
    lw $a0, 0x10($s0)
    lw $a1, 0x14($s0)
    jal LoadPacked
     lw $a2, 0x18($s0)
    sw $v0, 0x30($s1)
    sw $zero, 0x34($s1)
    lw $v0, 0x4($s2)
    lui $a0, %hi(PlaceStillUpdate)
    addiu $a0, $a0, %lo(PlaceStillUpdate)
    jal TaskSetStep
     sw $v0, 0x28($s1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80000E84 PlaceStillUpdate
# WHAT IT DOES: Draws such a thing, until its place ends.
# HOW: Sets its spot from the table each time.
# Entry: the task. Exit: nothing.
.section .text.PlaceStillUpdate, "ax", @progbits
.globl PlaceStillUpdate
PlaceStillUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $a1, 0x0($s0)
    lh $v0, 0x84($a1)
    lb $a0, 0x4($s0)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a0, 3
    addu $v0, $v0, $a0
    lui $at, %hi(place_kinds+0x2C)
    addu $at, $at, $v1
    lw $v1, %lo(place_kinds+0x2C)($at)
    lb $a0, 0x86($a1)
    sll $v0, $v0, 2
    beq $a0, $zero, 1f
     addu $s1, $v1, $v0
    jal TaskEnd
     nop
1:
    lw $v0, 0x8($s1)
    lw $a0, 0x0($s0)
    sw $v0, 0x1C($s0)
    lw $v0, 0xC($s1)
    sw $v0, 0x20($s0)
    lw $v0, 0x10($s1)
    addiu $a1, $s0, 0x8
    jal PlaceDrawModel
     sw $v0, 0x24($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80000F14 PlaceStillEnd
# WHAT IT DOES: Gives back the memory of a thing that stood still.
# HOW: Frees both files.
# Entry: the task. Exit: nothing.
.section .text.PlaceStillEnd, "ax", @progbits
.globl PlaceStillEnd
PlaceStillEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x30($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x30($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80000F4C PlaceSlidingStart
# WHAT IT DOES: Starts a thing in the jungle whose texture slides over it, as on running water.
# HOW: Loads the place's files and the pictures the table names; step and limit there are the texture's speed.
# Entry: the task. Exit: nothing.
.section .text.PlaceSlidingStart, "ax", @progbits
.globl PlaceSlidingStart
PlaceSlidingStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s1)
    lh $v0, 0x84($v0)
    lui $a0, %hi(PlaceSlidingEnd)
    addiu $a0, $a0, %lo(PlaceSlidingEnd)
    lb $v1, 0x4($s1)
    sll $s0, $v0, 4
    subu $s0, $s0, $v0
    sll $s0, $s0, 2
    lui $v0, %hi(place_kinds)
    addiu $v0, $v0, %lo(place_kinds)
    addu $s0, $s0, $v0
    sll $v0, $v1, 3
    lw $s2, 0x2C($s0)
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    jal TaskSetEnd
     addu $s2, $s2, $v0
    addiu $a0, $s1, 0x8
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x8($s0)
    jal LoadPlain
     lw $a1, 0xC($s0)
    sw $v0, 0x2C($s1)
    lw $a0, 0x10($s0)
    lw $a1, 0x14($s0)
    jal LoadPacked
     lw $a2, 0x18($s0)
    sw $v0, 0x30($s1)
    sw $zero, 0x34($s1)
    lw $v0, 0x4($s2)
    sw $v0, 0x28($s1)
    jal SpriteSheetLoad
     lh $a0, 0x16($s2)
    sw $v0, 0x44($s1)
    sh $zero, 0x4C($s1)
    sh $zero, 0x4E($s1)
    lw $v0, 0x18($s2)
    sh $v0, 0x50($s1)
    lw $v0, 0x1C($s2)
    lui $a0, %hi(PlaceSlidingUpdate)
    addiu $a0, $a0, %lo(PlaceSlidingUpdate)
    sh $zero, 0x54($s1)
    sh $zero, 0x56($s1)
    sh $zero, 0x58($s1)
    jal TaskSetStep
     sh $v0, 0x52($s1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80001040 PlaceSlidingUpdate
# WHAT IT DOES: Slides that texture on and draws the thing, until its place ends.
# HOW: The texture's place wraps at 256, 64 dots.
# Entry: the task. Exit: nothing.
.section .text.PlaceSlidingUpdate, "ax", @progbits
.globl PlaceSlidingUpdate
PlaceSlidingUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $a1, 0x0($s0)
    lh $v0, 0x84($a1)
    lb $a0, 0x4($s0)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a0, 3
    addu $v0, $v0, $a0
    lui $at, %hi(place_kinds+0x2C)
    addu $at, $at, $v1
    lw $v1, %lo(place_kinds+0x2C)($at)
    lb $a0, 0x86($a1)
    sll $v0, $v0, 2
    beq $a0, $zero, 1f
     addu $s1, $v1, $v0
    jal TaskEnd
     nop
1:
    lhu $v0, 0x4C($s0)
    lhu $a0, 0x50($s0)
    lhu $v1, 0x4E($s0)
    lhu $a1, 0x52($s0)
    addu $v0, $v0, $a0
    sh $v0, 0x4C($s0)
    lbu $v0, 0x4D($s0)
    addu $v1, $v1, $a1
    sh $v1, 0x4E($s0)
    lbu $v1, 0x4F($s0)
    sh $v0, 0x4C($s0)
    sh $v1, 0x4E($s0)
    lw $v0, 0x8($s1)
    lw $v1, 0x0($s0)
    sw $v0, 0x1C($s0)
    lw $v0, 0xC($s1)
    sw $v0, 0x20($s0)
    lw $v0, 0x10($s1)
    sw $v0, 0x24($s0)
    lb $v0, 0x87($v1)
    beq $v0, $zero, 2f
     nop
    lw $v0, 0x0($v1)
    lhu $a0, 0x16($v0)
    jal SlidingAdd
     addiu $a1, $s0, 0x8
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80001114 PlaceSlidingEnd
# WHAT IT DOES: Gives the memory of the thing with the sliding texture back.
# HOW: Frees the pictures and both files.
# Entry: the task. Exit: nothing.
.section .text.PlaceSlidingEnd, "ax", @progbits
.globl PlaceSlidingEnd
PlaceSlidingEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x44($s0)
    lw $a0, 0x30($s0)
    jal BlockFree
     sw $v0, 0x44($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x30($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80001158 PlacePuffSourceStart
# WHAT IT DOES: Starts the place in the jungle that puffs rise from.
# HOW: Loads their sprite, so that it stays while puffs come and go.
# Entry: the task. Exit: nothing.
.section .text.PlacePuffSourceStart, "ax", @progbits
.globl PlacePuffSourceStart
PlacePuffSourceStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s1)
    lh $v0, 0x84($v0)
    lui $a0, %hi(PlacePuffSourceEnd)
    addiu $a0, $a0, %lo(PlacePuffSourceEnd)
    lb $a1, 0x4($s1)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a1, 3
    lui $s0, %hi(place_kinds+0x2C)
    addu $s0, $s0, $v1
    lw $s0, %lo(place_kinds+0x2C)($s0)
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    jal TaskSetEnd
     addu $s0, $s0, $v0
    lh $a1, 0x16($s0)
    jal SpriteOpen
     addiu $a0, $s1, 0x8
    lui $a0, %hi(PlacePuffSourceUpdate)
    addiu $a0, $a0, %lo(PlacePuffSourceUpdate)
    jal TaskSetStep
     sh $zero, 0x54($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800011DC PlacePuffSourceUpdate
# WHAT IT DOES: Makes puffs, until its place ends.
# HOW: One each time the wait is over. The wait is only ever set to 0, so it makes one a frame as long as there are tasks.
# Entry: the task. Exit: nothing.
.section .text.PlacePuffSourceUpdate, "ax", @progbits
.globl PlacePuffSourceUpdate
PlacePuffSourceUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lw $v0, 0x0($s0)
    lb $v0, 0x86($v0)
    beq $v0, $zero, 1f
     nop
    jal TaskEnd
     nop
1:
    lh $v0, 0x54($s0)
    bgtz $v0, 2f
     addu $v1, $v0, $zero
    lui $a0, %hi(PlacePuffStart)
    addiu $a0, $a0, %lo(PlacePuffStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    beql $v1, $zero, 3f
     sh $zero, 0x54($s0)
    lw $v0, 0x0($s0)
    sw $v0, 0x0($v1)
    lbu $v0, 0x4($s0)
    sb $zero, 0x5($v1)
    j 3f
     sb $v0, 0x4($v1)
2:
    addiu $v0, $v1, -0x1
    sh $v0, 0x54($s0)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80001264 PlacePuffSourceEnd
# WHAT IT DOES: Gives back the sprite of the place puffs rise from.
# HOW: Hands the sprite on.
# Entry: the task. Exit: nothing.
.section .text.PlacePuffSourceEnd, "ax", @progbits
.globl PlacePuffSourceEnd
PlacePuffSourceEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80001280 PlacePuffStart
# WHAT IT DOES: Starts a puff.
# HOW: Picks a spot along a line of 32 units, turns that line, adds the table's place, and picks one of four sizes.
# Entry: the task. Exit: nothing.
.section .text.PlacePuffStart, "ax", @progbits
.globl PlacePuffStart
PlacePuffStart:
    addiu $sp, $sp, -0x50
    sw $s0, 0x40($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    lw $v0, 0x0($s0)
    addiu $s2, $sp, 0x20
    addu $a0, $s2, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    lh $v0, 0x84($v0)
    li $a2, 0x20
    lb $a3, 0x4($s0)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a3, 3
    lui $s1, %hi(place_kinds+0x2C)
    addu $s1, $s1, $v1
    lw $s1, %lo(place_kinds+0x2C)($s1)
    addu $v0, $v0, $a3
    sll $v0, $v0, 2
    jal memcpy
     addu $s1, $s1, $v0
    lui $a0, %hi(PlacePuffEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PlacePuffEnd)
    lh $a1, 0x16($s1)
    jal SpriteOpen
     addiu $a0, $s0, 0x8
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, -0x10
    sll $v0, $v0, 16
    jal RandomNext
     sw $v0, 0x10($sp)
    addu $a0, $s2, $zero
    li $a1, 0x1D83
    andi $v0, $v0, 0x1
    addiu $v0, $v0, -0x4
    sll $v0, $v0, 16
    sw $v0, 0x14($sp)
    jal TurnY
     sw $zero, 0x18($sp)
    addiu $a0, $sp, 0x10
    addu $a1, $s2, $zero
    jal PointThroughXform
     addiu $a2, $s0, 0x54
    lw $v0, 0x54($s0)
    lw $v1, 0x8($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x54($s0)
    lw $v0, 0x58($s0)
    lw $v1, 0xC($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x58($s0)
    lw $v0, 0x5C($s0)
    lw $v1, 0x10($s1)
    addu $v0, $v0, $v1
    jal RandomNext
     sw $v0, 0x5C($s0)
    andi $v0, $v0, 0x3
    sll $v0, $v0, 2
    lui $at, %hi(place_puff_sizes)
    addu $at, $at, $v0
    lw $v0, %lo(place_puff_sizes)($at)
    lui $a0, %hi(PlacePuffUpdate)
    addiu $a0, $a0, %lo(PlacePuffUpdate)
    jal TaskSetStep
     sw $v0, 0x60($s0)
    lw $ra, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 800013B8 PlacePuffUpdate
# WHAT IT DOES: Plays a puff once and draws it.
# HOW: State 0 starts the row the table names, state 1 steps it and ends the task when it is over.
# Entry: the task. Exit: nothing.
.section .text.PlacePuffUpdate, "ax", @progbits
.globl PlacePuffUpdate
PlacePuffUpdate:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s1, 0x2C($sp)
    lw $a1, 0x0($s0)
    lh $v0, 0x84($a1)
    lb $a0, 0x4($s0)
    sll $v1, $v0, 4
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    sll $v0, $a0, 3
    addu $v0, $v0, $a0
    lui $at, %hi(place_kinds+0x2C)
    addu $at, $at, $v1
    lw $v1, %lo(place_kinds+0x2C)($at)
    lb $a0, 0x86($a1)
    sll $v0, $v0, 2
    beq $a0, $zero, 1f
     addu $s1, $v1, $v0
    jal TaskEnd
     nop
1:
    lb $v1, 0x5($s0)
    beq $v1, $zero, 2f
     li $v0, 0x1
    beq $v1, $v0, 3f
     addiu $a0, $s0, 0x8
    j 4f
     nop
2:
    addiu $a0, $s0, 0x8
    lh $a2, 0x1A($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    li $v0, 0x1
    j 4f
     sb $v0, 0x5($s0)
3:
    jal SpriteAdvance
     lui $a1, 0x1                         # 0x00010000
    beq $v0, $zero, 4f
     nop
    jal TaskEnd
     nop
    j 5f
     nop
4:
    lw $v1, 0x0($s0)
    lb $v0, 0x87($v1)
    beq $v0, $zero, 5f
     nop
    lw $v0, 0x0($v1)
    lw $v1, 0x5C($s0)
    lhu $a1, 0x16($v0)
    sw $v1, 0x10($sp)
    lw $v0, 0x60($s0)
    sw $v0, 0x14($sp)
    lw $v0, 0x60($s0)
    sw $zero, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v0, 0x18($sp)
    lw $a2, 0x54($s0)
    lw $a3, 0x58($s0)
    jal SpriteDraw
     addiu $a0, $s0, 0x8
5:
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800014C8 PlacePuffEnd
# WHAT IT DOES: Gives a puff's memory back.
# HOW: Hands the sprite on.
# Entry: the task. Exit: nothing.
.section .text.PlacePuffEnd, "ax", @progbits
.globl PlacePuffEnd
PlacePuffEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
