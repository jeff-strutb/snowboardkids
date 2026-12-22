# The running sign on a gate over the course: one picture while there are laps
# to go, another on the last lap.

.set noreorder
.set noat
.set nomacro

# @routine 800634C8 GateSignDraw
# WHAT IT DOES: Draws the sign, when near the view.
# HOW: Copies the corners into the frame's memory and moves their texture along
#   by scroll. Picks the picture by whether the view's rider is on his last lap.
#   Its triangles face both ways.
# Entry: the sign. Exit: nothing.
.section .text.GateSignDraw, "ax", @progbits
.globl GateSignDraw
GateSignDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x62($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x20($sp)
    lw $a1, 0x20($sp)
    beq $v0, $zero, 5f
     lw $ra, 0x14($sp)
    lbu $t8, 0x62($a1)
    li $a0, 0x40
    beq $t8, $zero, 2f
     nop
    sb $zero, 0x62($a1)
    jal MatrixHeapAlloc
     sw $a1, 0x20($sp)
    lw $a1, 0x20($sp)
    beq $v0, $zero, 2f
     sw $v0, 0x48($a1)
    lhu $t7, 0x10($a1)
    lui $v1, %hi(gate_sign_corners)
    addiu $v1, $v1, %lo(gate_sign_corners)
    sll $t8, $t7, 6
    addu $t6, $v1, $t8
    lw $at, 0x0($t6)
    nop
    sw $at, 0x0($v0)
    lw $t8, 0x4($t6)
    nop
    sw $t8, 0x4($v0)
    lw $at, 0x8($t6)
    nop
    sw $at, 0x8($v0)
    lw $t8, 0xC($t6)
    nop
    sw $t8, 0xC($v0)
    lw $v0, 0x48($a1)
    lh $t9, 0x4C($a1)
    lh $t7, 0x8($v0)
    sll $t6, $t9, 5
    addu $t8, $t7, $t6
    sh $t8, 0x8($v0)
    lhu $t6, 0x10($a1)
    lw $t9, 0x48($a1)
    sll $t8, $t6, 6
    addu $t7, $v1, $t8
    lw $at, 0x10($t7)
    nop
    sw $at, 0x10($t9)
    lw $t8, 0x14($t7)
    nop
    sw $t8, 0x14($t9)
    lw $at, 0x18($t7)
    nop
    sw $at, 0x18($t9)
    lw $t8, 0x1C($t7)
    nop
    sw $t8, 0x1C($t9)
    lw $v0, 0x48($a1)
    lh $t9, 0x4C($a1)
    lh $t6, 0x18($v0)
    sll $t7, $t9, 5
    addu $t8, $t6, $t7
    sh $t8, 0x18($v0)
    lhu $t7, 0x10($a1)
    lw $t9, 0x48($a1)
    sll $t8, $t7, 6
    addu $t6, $v1, $t8
    lw $at, 0x20($t6)
    nop
    sw $at, 0x20($t9)
    lw $t8, 0x24($t6)
    nop
    sw $t8, 0x24($t9)
    lw $at, 0x28($t6)
    nop
    sw $at, 0x28($t9)
    lw $t8, 0x2C($t6)
    nop
    sw $t8, 0x2C($t9)
    lw $v0, 0x48($a1)
    lh $t9, 0x4C($a1)
    lh $t7, 0x28($v0)
    sll $t6, $t9, 5
    addu $t8, $t7, $t6
    sh $t8, 0x28($v0)
    lhu $t6, 0x10($a1)
    lw $t9, 0x48($a1)
    sll $t8, $t6, 6
    addu $t7, $v1, $t8
    lw $at, 0x30($t7)
    nop
    sw $at, 0x30($t9)
    lw $t8, 0x34($t7)
    nop
    sw $t8, 0x34($t9)
    lw $at, 0x38($t7)
    nop
    sw $at, 0x38($t9)
    lw $t8, 0x3C($t7)
    nop
    sw $t8, 0x3C($t9)
    lw $v0, 0x48($a1)
    lh $t9, 0x4C($a1)
    lh $t6, 0x38($v0)
    sll $t7, $t9, 5
    addu $t8, $t6, $t7
    sh $t8, 0x38($v0)
2:
    lw $t9, 0x48($a1)
    lui $t6, %hi(lap_count)
    beq $t9, $zero, 4f
     lui $t7, %hi(view_number)
    lbu $t7, %lo(view_number)($t7)
    lui $t9, %hi(riders+0x508)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t9, $t9, $t8
    lb $t9, %lo(riders+0x508)($t9)
    lh $t6, %lo(lap_count)($t6)
    addiu $t7, $t9, 0x1
    slt $at, $t7, $t6
    bne $at, $zero, 3f
     sw $zero, 0x18($sp)
    li $t8, 0x1
    sw $t8, 0x18($sp)
3:
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t7, %hi(cutout_setup_dl)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t7, $t7, %lo(cutout_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, %hi(mtx_identity)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    ori $t9, $t9, 0x40
    addiu $t6, $t6, %lo(mtx_identity)
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t9, 0x18($sp)
    nop
    sll $t6, $t9, 2
    addu $ra, $a1, $t6
    lw $t7, 0x58($ra)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x700                       # 0x07000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD50                      # 0xFD500000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t6, 0x50($ra)
    lui $t9, 0x708                       # 0x07080060
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x60
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x70F                       # 0x070FF200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0xF200
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x8                         # 0x00080060
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400800
    ori $t6, $t6, 0x800
    ori $t7, $t7, 0x60
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF                         # 0x000FC03C
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0xC03C
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x103F
    sw $t8, 0x0($v0)
    lw $t9, 0x48($a1)
    lui $t8, 0x6                         # 0x00060200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x2                         # 0x00020600
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t6, 0xB102                      # 0xB1020406
    ori $t6, $t6, 0x406
    ori $t7, $t7, 0x600
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
4:
    lw $ra, 0x14($sp)
5:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8006392C GateSignUpdate
# WHAT IT DOES: Runs the sign's picture along, in a pause too.
# HOW: Four dots every eighth frame, round 64.
# Entry: the sign. Exit: nothing.
.section .text.GateSignUpdate, "ax", @progbits
.globl GateSignUpdate
GateSignUpdate:
    lui $t6, %hi(frame_counter)
    lh $t6, %lo(frame_counter)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x7
    sw $ra, 0x14($sp)
    bne $t7, $zero, 1f
     move $a2, $a0
    lh $t8, 0x4C($a0)
    nop
    addiu $t9, $t8, 0x4
    andi $t0, $t9, 0x3F
    sh $t0, 0x4C($a0)
1:
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(GateSignDraw)
    addiu $a1, $a1, %lo(GateSignDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_4)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80063980 GateSignInit
# WHAT IT DOES: Sets a gate's sign up.
# HOW: Asks the ground for the gate's place. The first gate shows the same
#   picture always, the second another one on the last lap.
# Entry: the sign. Exit: nothing.
.section .text.GateSignInit, "ax", @progbits
.globl GateSignInit
GateSignInit:
    addiu $sp, $sp, -0x38
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lhu $v0, 0x10($a0)
    move $s0, $a0
    beq $v0, $zero, 1f
     move $a0, $zero
    li $at, 0x1
    beq $v0, $at, 2f
     lui $t9, %hi(course)
    b 3f
     nop
1:
    addiu $t6, $sp, 0x32
    sw $t6, 0x10($sp)
    addiu $a1, $s0, 0x18
    addiu $a2, $s0, 0x1C
    jal SegmentCornerGet
     addiu $a3, $s0, 0x20
    lui $a0, %hi(loaded_blocks+0x3A)
    lh $a0, %lo(loaded_blocks+0x3A)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    move $a1, $zero
    addiu $a2, $s0, 0x50
    jal SpriteFind
     addiu $a3, $s0, 0x58
    lw $t7, 0x50($s0)
    lw $t8, 0x58($s0)
    sw $t7, 0x54($s0)
    b 3f
     sw $t8, 0x5C($s0)
2:
    lh $t9, %lo(course)($t9)
    lui $a0, %hi(course_info)
    sll $t0, $t9, 3
    addu $t0, $t0, $t9
    sll $t0, $t0, 3
    addu $a0, $a0, $t0
    lh $a0, %lo(course_info)($a0)
    addiu $t1, $sp, 0x32
    sw $t1, 0x10($sp)
    addiu $a1, $s0, 0x18
    addiu $a2, $s0, 0x1C
    jal SegmentCornerGet
     addiu $a3, $s0, 0x20
    lui $a0, %hi(loaded_blocks+0x3A)
    lh $a0, %lo(loaded_blocks+0x3A)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x1
    addiu $a2, $s0, 0x50
    jal SpriteFind
     addiu $a3, $s0, 0x58
    lui $a0, %hi(loaded_blocks+0x3A)
    lh $a0, %lo(loaded_blocks+0x3A)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2
    addiu $a2, $s0, 0x54
    jal SpriteFind
     addiu $a3, $s0, 0x5C
3:
    lui $a1, %hi(GateSignUpdate)
    addiu $a1, $a1, %lo(GateSignUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38
