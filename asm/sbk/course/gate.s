# The gate of a course: a stand, an arm that swings up and a lamp.

.set noreorder
.set noat
.set nomacro

# @routine 8006C1B4 GateDraw
# WHAT IT DOES: Draws the stand, the arm and the lamp, dark or lit.
# HOW: Each has its own matrix, made by the first view that sees the gate in
#   a frame. If there was no room for the stand's matrix, the arm and the
#   lamp are drawn without the segments being set.
# Entry: the object. Exit: nothing.
.section .text.GateDraw, "ax", @progbits
.globl GateDraw
GateDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x78
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    beq $t6, $zero, 1f
     sw $s1, 0x18($sp)
    sw $zero, 0x58($a0)
    sw $zero, 0x5C($a0)
    sw $zero, 0x60($a0)
1:
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lui $t9, %hi(gate_places)
    addiu $t9, $t9, %lo(gate_places)
    sll $t8, $t7, 4
    jal ViewDrawsPoint
     addu $a0, $t8, $t9
    beq $v0, $zero, 9f
     lw $ra, 0x1C($sp)
    lw $v1, 0x58($s0)
    nop
    bne $v1, $zero, 2f
     nop
    jal MatrixMake
     addiu $a0, $s0, 0x18
    sw $v0, 0x58($s0)
    move $v1, $v0
2:
    beq $v1, $zero, 3f
     lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $v1, 0x0($s1)
    lui $t1, 0xE700                      # 0xE7000000
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($s1)
    sw $t1, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t3, 0xBC00                      # 0xBC000806
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($s1)
    ori $t3, $t3, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t3, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x48($sp)
    lw $a1, 0x48($sp)
    lui $t5, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($a1)
    lw $v1, 0x0($s1)
    ori $t5, $t5, 0xC06
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($s1)
    lui $a0, %hi(course_things_pictures_block)
    sw $t5, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x44($sp)
    lw $a2, 0x44($sp)
    lui $t7, 0x102                       # 0x01020040
    sw $v0, 0x4($a2)
    lw $v1, 0x0($s1)
    ori $t7, $t7, 0x40
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $t7, 0x0($v1)
    lw $t8, 0x58($s0)
    lui $t1, 0x200                       # 0x02000000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    addiu $t1, $t1, 0x1678
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    lui $t0, 0x600                       # 0x06000000
    sw $t0, 0x0($v1)
    sw $t1, 0x4($v1)
3:
    lw $v1, 0x5C($s0)
    lui $s1, %hi(gfx_next)
    bne $v1, $zero, 4f
     addiu $s1, $s1, %lo(gfx_next)
    lui $t2, %hi(course)
    lh $t2, %lo(course)($t2)
    lui $a1, %hi(gate_places+0xC)
    sll $t3, $t2, 4
    addu $a1, $a1, $t3
    lh $a1, %lo(gate_places+0xC)($a1)
    lh $a2, 0x50($s0)
    jal TurnZY
     addiu $a0, $sp, 0x58
    lw $t4, 0x38($s0)
    addiu $a0, $sp, 0x58
    sw $t4, 0x6C($sp)
    lw $t5, 0x3C($s0)
    nop
    sw $t5, 0x70($sp)
    lw $t6, 0x40($s0)
    jal MatrixMake
     sw $t6, 0x74($sp)
    sw $v0, 0x5C($s0)
    move $v1, $v0
4:
    beq $v1, $zero, 5f
     lui $t8, 0x102                       # 0x01020040
    lw $v1, 0x0($s1)
    ori $t8, $t8, 0x40
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    sw $t8, 0x0($v1)
    lw $t9, 0x5C($s0)
    lui $t2, 0x200                       # 0x02000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s1)
    addiu $t2, $t2, 0x1730
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($s1)
    lui $t1, 0x600                       # 0x06000000
    sw $t1, 0x0($v1)
    sw $t2, 0x4($v1)
5:
    lw $v1, 0x60($s0)
    nop
    bne $v1, $zero, 6f
     nop
    lw $at, 0x18($s0)
    addiu $t3, $sp, 0x58
    sw $at, 0x0($t3)
    lw $t5, 0x1C($s0)
    addiu $a0, $sp, 0x58
    sw $t5, 0x4($t3)
    lw $at, 0x20($s0)
    nop
    sw $at, 0x8($t3)
    lw $t5, 0x24($s0)
    nop
    sw $t5, 0xC($t3)
    lw $at, 0x28($s0)
    nop
    sw $at, 0x10($t3)
    lw $t5, 0x2C($s0)
    nop
    sw $t5, 0x14($t3)
    lw $at, 0x30($s0)
    nop
    sw $at, 0x18($t3)
    lw $t5, 0x34($s0)
    nop
    sw $t5, 0x1C($t3)
    lw $t6, 0x44($s0)
    nop
    sw $t6, 0x6C($sp)
    lw $t7, 0x48($s0)
    nop
    sw $t7, 0x70($sp)
    lw $t8, 0x4C($s0)
    jal MatrixMake
     sw $t8, 0x74($sp)
    sw $v0, 0x60($s0)
    move $v1, $v0
6:
    beq $v1, $zero, 8f
     lui $t0, 0x102                       # 0x01020040
    lw $v1, 0x0($s1)
    ori $t0, $t0, 0x40
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $t0, 0x0($v1)
    lw $t1, 0x60($s0)
    lui $t3, 0x600                       # 0x06000000
    sw $t1, 0x4($v1)
    lh $t2, 0x56($s0)
    lui $t7, 0x600                       # 0x06000000
    bne $t2, $zero, 7f
     lui $t8, 0x200                       # 0x02000000
    lw $v1, 0x0($s1)
    lui $t5, 0x200                       # 0x02000000
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($s1)
    addiu $t5, $t5, 0x1810
    sw $t5, 0x4($v1)
    b 8f
     sw $t3, 0x0($v1)
7:
    lw $v1, 0x0($s1)
    addiu $t8, $t8, 0x18E8
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $t8, 0x4($v1)
    sw $t7, 0x0($v1)
8:
    lw $ra, 0x1C($sp)
9:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8006C4AC GateShut
# WHAT IT DOES: Shuts the gate.
# HOW: The arm comes down in 8 frames, then the lamp goes out.
# Entry: the object. Exit: nothing.
.section .text.GateShut, "ax", @progbits
.globl GateShut
GateShut:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 2f
     move $a2, $a0
    lh $v0, 0x50($a0)
    lui $a1, %hi(GateWait)
    beq $v0, $zero, 1f
     addiu $a1, $a1, %lo(GateWait)
    addiu $t7, $v0, 0x80
    b 2f
     sh $t7, 0x50($a0)
1:
    sh $zero, 0x56($a2)
    sw $a2, 0x18($sp)
    jal ObjectSetUpdate
     move $a0, $a2
    lw $a2, 0x18($sp)
    nop
2:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(GateDraw)
    addiu $a1, $a1, %lo(GateDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_1)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006C51C GateOpen
# WHAT IT DOES: Opens the gate and holds it open.
# HOW: The arm goes up in 16 frames; when the 45 frames are over it is shut
#   with sound 0x1C.
# Entry: the object. Exit: nothing.
.section .text.GateOpen, "ax", @progbits
.globl GateOpen
GateOpen:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 2f
     sw $ra, 0x1C($sp)
    lh $v0, 0x50($a0)
    li $at, -0x400
    beq $v0, $at, 1f
     addiu $t7, $v0, -0x40
    sh $t7, 0x50($a0)
1:
    lh $t8, 0x54($s0)
    li $a0, 0x1C
    addiu $t9, $t8, -0x1
    sh $t9, 0x54($s0)
    lh $t0, 0x54($s0)
    lui $t1, %hi(course)
    bne $t0, $zero, 2f
     lui $t3, %hi(gate_places)
    lh $t1, %lo(course)($t1)
    addiu $t3, $t3, %lo(gate_places)
    sll $t2, $t1, 4
    addu $a1, $t2, $t3
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lui $a1, %hi(GateShut)
    addiu $a1, $a1, %lo(GateShut)
    jal ObjectSetUpdate
     move $a0, $s0
2:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(GateDraw)
    addiu $a1, $a1, %lo(GateDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006C5C0 GateWait
# WHAT IT DOES: Keeps the gate shut until it is called for.
# HOW: Bit 2 of the race's flags opens it, with the lamp and two sounds.
# Entry: the object. Exit: nothing.
.section .text.GateWait, "ax", @progbits
.globl GateWait
GateWait:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     sw $a0, 0x18($sp)
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t7, 0x0($v0)
    li $t9, 0x2D
    andi $t8, $t7, 0x4
    beq $t8, $zero, 1f
     li $at, -0x5
    sh $t9, 0x54($a0)
    lw $t1, 0x0($v0)
    lw $a0, 0x18($sp)
    lui $a1, %hi(GateOpen)
    and $t2, $t1, $at
    sw $t2, 0x0($v0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(GateOpen)
    lw $t4, 0x18($sp)
    li $t3, 0x1
    lui $t5, %hi(course)
    sh $t3, 0x56($t4)
    lh $t5, %lo(course)($t5)
    lui $t7, %hi(gate_places)
    addiu $t7, $t7, %lo(gate_places)
    sll $t6, $t5, 4
    addu $a1, $t6, $t7
    li $a0, 0x16
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    lui $t0, %hi(gate_places)
    addiu $t0, $t0, %lo(gate_places)
    sll $t9, $t8, 4
    addu $a1, $t9, $t0
    li $a0, 0x1B
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
1:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(GateDraw)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(GateDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_1)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006C698 GateInit
# WHAT IT DOES: Sets up the gate of the course.
# HOW: Puts the stand in its place and turns the arm's and the lamp's
#   offsets with it.
# Entry: the object. Exit: nothing.
.section .text.GateInit, "ax", @progbits
.globl GateInit
GateInit:
    lui $v1, %hi(course)
    addiu $v1, $v1, %lo(course)
    lh $t6, 0x0($v1)
    addiu $sp, $sp, -0x38
    lui $v0, %hi(gate_places)
    addiu $v0, $v0, %lo(gate_places)
    sw $s0, 0x18($sp)
    sll $t7, $t6, 4
    move $s0, $a0
    addu $t8, $v0, $t7
    sw $ra, 0x1C($sp)
    lh $a1, 0xC($t8)
    addiu $a0, $a0, 0x18
    jal TurnY
     sw $a0, 0x24($sp)
    lui $v1, %hi(course)
    addiu $v1, $v1, %lo(course)
    lh $t9, 0x0($v1)
    lui $v0, %hi(gate_places)
    addiu $v0, $v0, %lo(gate_places)
    sll $t0, $t9, 4
    addu $t1, $v0, $t0
    lw $t2, 0x0($t1)
    lui $t1, 0x1                         # 0x00018000
    sw $t2, 0x2C($s0)
    lh $t3, 0x0($v1)
    ori $t1, $t1, 0x8000
    sll $t4, $t3, 4
    addu $t5, $v0, $t4
    lw $t6, 0x4($t5)
    lui $t2, 0x12                        # 0x00120000
    sw $t6, 0x30($s0)
    lh $t7, 0x0($v1)
    lui $t3, 0xFFF8                      # 0xFFF80000
    sll $t8, $t7, 4
    addu $t9, $v0, $t8
    lw $t0, 0x8($t9)
    addiu $a1, $sp, 0x28
    sw $t0, 0x34($s0)
    lw $a0, 0x24($sp)
    sw $t1, 0x28($sp)
    sw $t2, 0x2C($sp)
    sw $t3, 0x30($sp)
    jal TurnPoint
     addiu $a2, $s0, 0x38
    lw $t4, 0x38($s0)
    lw $t5, 0x2C($s0)
    lw $t7, 0x3C($s0)
    lw $t8, 0x30($s0)
    lw $t0, 0x40($s0)
    lw $t1, 0x34($s0)
    addu $t6, $t4, $t5
    addu $t9, $t7, $t8
    addu $t2, $t0, $t1
    sw $t6, 0x38($s0)
    sw $t9, 0x3C($s0)
    sw $t2, 0x40($s0)
    lui $t3, 0x12                        # 0x00120000
    lui $t4, 0x5                         # 0x00050000
    lw $a0, 0x24($sp)
    sw $zero, 0x28($sp)
    sw $t3, 0x2C($sp)
    sw $t4, 0x30($sp)
    addiu $a1, $sp, 0x28
    jal TurnPoint
     addiu $a2, $s0, 0x44
    lw $t5, 0x44($s0)
    lw $t6, 0x2C($s0)
    lw $t8, 0x48($s0)
    lw $t9, 0x30($s0)
    lw $t1, 0x4C($s0)
    lw $t2, 0x34($s0)
    lui $a1, %hi(GateWait)
    addu $t7, $t5, $t6
    addu $t0, $t8, $t9
    addu $t3, $t1, $t2
    sw $t7, 0x44($s0)
    sw $t0, 0x48($s0)
    sw $t3, 0x4C($s0)
    sh $zero, 0x52($s0)
    addiu $a1, $a1, %lo(GateWait)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38
