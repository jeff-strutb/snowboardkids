# The scenery around a course: the part that stands in it, and the sky, which
# goes with the view.

.set noreorder
.set noat
.set nomacro

# @routine 80069BEC SceneryDrawGround
# WHAT IT DOES: Draws the scenery that stands in the course.
# HOW: Sets the course file's two segments and the identity, then calls the
#   display list of the course. Numbers above 9 draw nothing.
# Entry: the object, not used. Exit: nothing.
# @table 800E14E0 SceneryDrawGround_table
.section .text.SceneryDrawGround, "ax", @progbits
.globl SceneryDrawGround
SceneryDrawGround:
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    addiu $sp, $sp, -0x58
    addiu $t6, $v1, 0x8
    sw $ra, 0x14($sp)
    sw $a0, 0x58($sp)
    sw $t6, 0x0($a1)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x20($sp)
    lw $a2, 0x20($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t1, 0xBC00                      # 0xBC000C06
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($a1)
    ori $t1, $t1, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t1, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t3, 0x102                       # 0x01020040
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    lui $t4, %hi(mtx_identity)
    addiu $t4, $t4, %lo(mtx_identity)
    ori $t3, $t3, 0x40
    lui $t5, %hi(course)
    sw $t3, 0x0($v1)
    sw $t4, 0x4($v1)
    lhu $t5, %lo(course)($t5)
    nop
    sltiu $at, $t5, 0xA
    beq $at, $zero, 11f
     sll $t5, $t5, 2
    lui $at, %hi(SceneryDrawGround_table)
    addu $at, $at, $t5
    lw $t5, %lo(SceneryDrawGround_table)($at)
    nop
    jr $t5
     nop
1:
    lw $v1, 0x0($a1)
    lui $t8, 0x201                       # 0x02010000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    addiu $t8, $t8, -0x7700
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    b 11f
     sw $t8, 0x4($v1)
2:
    lw $v1, 0x0($a1)
    lui $t1, 0x201                       # 0x02010000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    addiu $t1, $t1, -0x71D0
    lui $t0, 0x600                       # 0x06000000
    sw $t0, 0x0($v1)
    b 11f
     sw $t1, 0x4($v1)
3:
    lw $v1, 0x0($a1)
    lui $t4, 0x201                       # 0x02010000
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    addiu $t4, $t4, -0x79D8
    lui $t3, 0x600                       # 0x06000000
    sw $t3, 0x0($v1)
    b 11f
     sw $t4, 0x4($v1)
4:
    lw $v1, 0x0($a1)
    lui $t7, 0x201                       # 0x02010000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    addiu $t7, $t7, -0x4C00
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v1)
    b 11f
     sw $t7, 0x4($v1)
5:
    lw $v1, 0x0($a1)
    lui $t0, 0x201                       # 0x02010000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    addiu $t0, $t0, -0x42B8
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v1)
    b 11f
     sw $t0, 0x4($v1)
6:
    lw $v1, 0x0($a1)
    lui $t3, 0x201                       # 0x02010000
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    addiu $t3, $t3, -0x3FA0
    lui $t2, 0x600                       # 0x06000000
    sw $t2, 0x0($v1)
    b 11f
     sw $t3, 0x4($v1)
7:
    lw $v1, 0x0($a1)
    lui $t6, 0x201                       # 0x02010000
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    addiu $t6, $t6, -0x4848
    lui $t5, 0x600                       # 0x06000000
    sw $t5, 0x0($v1)
    b 11f
     sw $t6, 0x4($v1)
8:
    lw $v1, 0x0($a1)
    lui $t9, 0x200                       # 0x02000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    addiu $t9, $t9, 0x6430
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v1)
    b 11f
     sw $t9, 0x4($v1)
9:
    lw $v1, 0x0($a1)
    lui $t2, 0x200                       # 0x02000000
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($a1)
    addiu $t2, $t2, 0x67B0
    lui $t1, 0x600                       # 0x06000000
    sw $t1, 0x0($v1)
    b 11f
     sw $t2, 0x4($v1)
10:
    lw $v1, 0x0($a1)
    lui $t5, 0x200                       # 0x02000000
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    addiu $t5, $t5, 0x57D8
    lui $t4, 0x600                       # 0x06000000
    sw $t4, 0x0($v1)
    sw $t5, 0x4($v1)
11:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop
.section .rodata.SceneryDrawGround_table, "a", @progbits
SceneryDrawGround_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b

# @routine 80069E50 SceneryDrawSky
# WHAT IT DOES: Draws the sky.
# HOW: Its matrix undoes the movement of the view being drawn, so that it is
#   always as far away; then the course's own one or two display lists.
# Entry: the object. Exit: nothing.
# @table 800E1508 SceneryDrawSky_table
.section .text.SceneryDrawSky, "ax", @progbits
.globl SceneryDrawSky
SceneryDrawSky:
    addiu $sp, $sp, -0x128
    sw $s3, 0x20($sp)
    lui $t6, %hi(xform_identity)
    sw $ra, 0x24($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    addiu $t6, $t6, %lo(xform_identity)
    lw $at, 0x0($t6)
    move $s3, $a0
    addiu $a0, $sp, 0x100
    sw $at, 0x0($a0)
    lw $t9, 0x4($t6)
    lui $t0, %hi(view_number)
    sw $t9, 0x4($a0)
    lw $at, 0x8($t6)
    lui $t2, %hi(cameras)
    sw $at, 0x8($a0)
    lw $t9, 0xC($t6)
    addiu $t2, $t2, %lo(cameras)
    sw $t9, 0xC($a0)
    lw $at, 0x10($t6)
    nop
    sw $at, 0x10($a0)
    lw $t9, 0x14($t6)
    nop
    sw $t9, 0x14($a0)
    lw $at, 0x18($t6)
    nop
    sw $at, 0x18($a0)
    lw $t9, 0x1C($t6)
    nop
    sw $t9, 0x1C($a0)
    lbu $t0, %lo(view_number)($t0)
    nop
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 4
    addu $v0, $t1, $t2
    lw $t3, 0x44($v0)
    lw $t5, 0x48($v0)
    lw $t7, 0x4C($v0)
    subu $t4, $zero, $t3
    subu $t8, $zero, $t5
    subu $t6, $zero, $t7
    sw $t4, 0x114($sp)
    sw $t8, 0x118($sp)
    jal MatrixMake
     sw $t6, 0x11C($sp)
    beq $v0, $zero, 11f
     sw $v0, 0x44($s3)
    lui $t9, %hi(course)
    lhu $t9, %lo(course)($t9)
    nop
    sltiu $at, $t9, 0xA
    beq $at, $zero, 11f
     sll $t9, $t9, 2
    lui $at, %hi(SceneryDrawSky_table)
    addu $at, $at, $t9
    lw $t9, %lo(SceneryDrawSky_table)($at)
    nop
    jr $t9
     nop
1:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t1, 0xE700                      # 0xE7000000
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    sw $t1, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t3, 0xBC00                      # 0xBC000806
    addiu $t2, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t2, 0x0($s1)
    ori $t3, $t3, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t3, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0xF0($sp)
    lw $v1, 0xF0($sp)
    lui $t5, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t5, $t5, 0xC06
    addiu $t4, $s0, 0x8
    sw $t4, 0x0($s1)
    sw $t5, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0xEC($sp)
    lw $a2, 0xEC($sp)
    lui $t7, 0x102                       # 0x01020040
    sw $v0, 0x4($a2)
    lw $s0, 0x0($s1)
    ori $t7, $t7, 0x40
    addiu $t8, $s0, 0x8
    sw $t8, 0x0($s1)
    sw $t7, 0x0($s0)
    lw $t6, 0x44($s3)
    lui $t0, 0x201                       # 0x02010000
    sw $t6, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t9, $s0, 0x8
    sw $t9, 0x0($s1)
    addiu $t0, $t0, -0x7620
    sw $t0, 0x4($s0)
    sw $a3, 0x0($s0)
    lw $s0, 0x0($s1)
    lui $t2, 0x201                       # 0x02010000
    addiu $t1, $s0, 0x8
    sw $t1, 0x0($s1)
    addiu $t2, $t2, -0x72B0
    sw $t2, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
2:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t4, 0xE700                      # 0xE7000000
    addiu $t3, $s0, 0x8
    sw $t3, 0x0($s1)
    sw $t4, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t8, 0xBC00                      # 0xBC000806
    addiu $t5, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t5, 0x0($s1)
    ori $t8, $t8, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t8, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0xD8($sp)
    lw $v1, 0xD8($sp)
    lui $t6, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t6, $t6, 0xC06
    addiu $t7, $s0, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0xD4($sp)
    lw $a1, 0xD4($sp)
    lui $t0, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t0, $t0, 0x40
    addiu $t9, $s0, 0x8
    sw $t9, 0x0($s1)
    sw $t0, 0x0($s0)
    lw $t1, 0x44($s3)
    lui $t3, 0x201                       # 0x02010000
    sw $t1, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t2, $s0, 0x8
    sw $t2, 0x0($s1)
    addiu $t3, $t3, -0x7080
    sw $t3, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
3:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t5, 0xE700                      # 0xE7000000
    addiu $t4, $s0, 0x8
    sw $t4, 0x0($s1)
    sw $t5, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t7, 0xBC00                      # 0xBC000806
    addiu $t8, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t8, 0x0($s1)
    ori $t7, $t7, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t7, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0xC4($sp)
    lw $v1, 0xC4($sp)
    lui $t9, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t9, $t9, 0xC06
    addiu $t6, $s0, 0x8
    sw $t6, 0x0($s1)
    sw $t9, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0xC0($sp)
    lw $a1, 0xC0($sp)
    lui $t1, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t1, $t1, 0x40
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    sw $t1, 0x0($s0)
    lw $t2, 0x44($s3)
    lui $t4, 0x201                       # 0x02010000
    sw $t2, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t3, $s0, 0x8
    sw $t3, 0x0($s1)
    addiu $t4, $t4, -0x7870
    sw $t4, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
4:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t5, $s0, 0x8
    sw $t5, 0x0($s1)
    sw $t8, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t6, 0xBC00                      # 0xBC000806
    addiu $t7, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t7, 0x0($s1)
    ori $t6, $t6, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t6, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0xB0($sp)
    lw $v1, 0xB0($sp)
    lui $t0, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t0, $t0, 0xC06
    addiu $t9, $s0, 0x8
    sw $t9, 0x0($s1)
    sw $t0, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0xAC($sp)
    lw $a1, 0xAC($sp)
    lui $t2, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t2, $t2, 0x40
    addiu $t1, $s0, 0x8
    sw $t1, 0x0($s1)
    sw $t2, 0x0($s0)
    lw $t3, 0x44($s3)
    lui $t5, 0x201                       # 0x02010000
    sw $t3, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t4, $s0, 0x8
    sw $t4, 0x0($s1)
    addiu $t5, $t5, -0x4B20
    sw $t5, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
5:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t8, $s0, 0x8
    sw $t8, 0x0($s1)
    sw $t7, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t6, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t6, 0x0($s1)
    ori $t9, $t9, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t9, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0x9C($sp)
    lw $v1, 0x9C($sp)
    lui $t1, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t1, $t1, 0xC06
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    sw $t1, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0x98($sp)
    lw $a1, 0x98($sp)
    lui $t3, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t3, $t3, 0x40
    addiu $t2, $s0, 0x8
    sw $t2, 0x0($s1)
    sw $t3, 0x0($s0)
    lw $t4, 0x44($s3)
    lui $t8, 0x201                       # 0x02010000
    sw $t4, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t5, $s0, 0x8
    sw $t5, 0x0($s1)
    addiu $t8, $t8, -0x40C0
    sw $t8, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
6:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t7, $s0, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t0, 0xBC00                      # 0xBC000806
    addiu $t9, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t9, 0x0($s1)
    ori $t0, $t0, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t0, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0x88($sp)
    lw $v1, 0x88($sp)
    lui $t2, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t2, $t2, 0xC06
    addiu $t1, $s0, 0x8
    sw $t1, 0x0($s1)
    sw $t2, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0x84($sp)
    lw $a2, 0x84($sp)
    lui $t4, 0x102                       # 0x01020040
    sw $v0, 0x4($a2)
    lw $s0, 0x0($s1)
    ori $t4, $t4, 0x40
    addiu $t3, $s0, 0x8
    sw $t3, 0x0($s1)
    sw $t4, 0x0($s0)
    lw $t5, 0x44($s3)
    lui $t7, 0x201                       # 0x02010000
    sw $t5, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t8, $s0, 0x8
    sw $t8, 0x0($s1)
    addiu $t7, $t7, -0x3DC8
    sw $t7, 0x4($s0)
    sw $a3, 0x0($s0)
    lw $s0, 0x0($s1)
    lui $t9, 0x201                       # 0x02010000
    addiu $t6, $s0, 0x8
    sw $t6, 0x0($s1)
    addiu $t9, $t9, -0x3858
    sw $t9, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
7:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t1, 0xE700                      # 0xE7000000
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    sw $t1, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t3, 0xBC00                      # 0xBC000806
    addiu $t2, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t2, 0x0($s1)
    ori $t3, $t3, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t3, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0x70($sp)
    lw $v1, 0x70($sp)
    lui $t5, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t5, $t5, 0xC06
    addiu $t4, $s0, 0x8
    sw $t4, 0x0($s1)
    sw $t5, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0x6C($sp)
    lw $a1, 0x6C($sp)
    lui $t7, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t7, $t7, 0x40
    addiu $t8, $s0, 0x8
    sw $t8, 0x0($s1)
    sw $t7, 0x0($s0)
    lw $t6, 0x44($s3)
    lui $t0, 0x201                       # 0x02010000
    sw $t6, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t9, $s0, 0x8
    sw $t9, 0x0($s1)
    addiu $t0, $t0, -0x4738
    sw $t0, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
8:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t2, 0xE700                      # 0xE7000000
    addiu $t1, $s0, 0x8
    sw $t1, 0x0($s1)
    sw $t2, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t4, 0xBC00                      # 0xBC000806
    addiu $t3, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t3, 0x0($s1)
    ori $t4, $t4, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t4, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0x5C($sp)
    lw $v1, 0x5C($sp)
    lui $t8, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t8, $t8, 0xC06
    addiu $t5, $s0, 0x8
    sw $t5, 0x0($s1)
    sw $t8, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0x58($sp)
    lw $a1, 0x58($sp)
    lui $t6, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t6, $t6, 0x40
    addiu $t7, $s0, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x0($s0)
    lw $t9, 0x44($s3)
    lui $t1, 0x200                       # 0x02000000
    sw $t9, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    addiu $t1, $t1, 0x6548
    sw $t1, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
9:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t3, 0xE700                      # 0xE7000000
    addiu $t2, $s0, 0x8
    sw $t2, 0x0($s1)
    sw $t3, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t5, 0xBC00                      # 0xBC000806
    addiu $t4, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t4, 0x0($s1)
    ori $t5, $t5, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t5, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0x48($sp)
    lw $v1, 0x48($sp)
    lui $t7, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t7, $t7, 0xC06
    addiu $t8, $s0, 0x8
    sw $t8, 0x0($s1)
    sw $t7, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0x44($sp)
    lw $a1, 0x44($sp)
    lui $t9, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t9, $t9, 0x40
    addiu $t6, $s0, 0x8
    sw $t6, 0x0($s1)
    sw $t9, 0x0($s0)
    lw $t0, 0x44($s3)
    lui $t2, 0x200                       # 0x02000000
    sw $t0, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t1, $s0, 0x8
    sw $t1, 0x0($s1)
    addiu $t2, $t2, 0x6880
    sw $t2, 0x4($s0)
    b 11f
     sw $a3, 0x0($s0)
10:
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $s0, 0x0($s1)
    lui $t4, 0xE700                      # 0xE7000000
    addiu $t3, $s0, 0x8
    sw $t3, 0x0($s1)
    sw $t4, 0x0($s0)
    sw $zero, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t8, 0xBC00                      # 0xBC000806
    addiu $t5, $s0, 0x8
    lui $s2, %hi(loaded_blocks)
    sw $t5, 0x0($s1)
    ori $t8, $t8, 0x806
    addiu $s2, $s2, %lo(loaded_blocks)
    sw $t8, 0x0($s0)
    lh $a0, 0x10($s2)
    jal MemoryAddress
     sw $s0, 0x34($sp)
    lw $v1, 0x34($sp)
    lui $t6, 0xBC00                      # 0xBC000C06
    sw $v0, 0x4($v1)
    lw $s0, 0x0($s1)
    ori $t6, $t6, 0xC06
    addiu $t7, $s0, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x0($s0)
    lh $a0, 0x12($s2)
    jal MemoryAddress
     sw $s0, 0x30($sp)
    lw $a1, 0x30($sp)
    lui $t0, 0x102                       # 0x01020040
    sw $v0, 0x4($a1)
    lw $s0, 0x0($s1)
    ori $t0, $t0, 0x40
    addiu $t9, $s0, 0x8
    sw $t9, 0x0($s1)
    sw $t0, 0x0($s0)
    lw $t1, 0x44($s3)
    lui $t3, 0x200                       # 0x02000000
    sw $t1, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $a3, 0x600                       # 0x06000000
    addiu $t2, $s0, 0x8
    sw $t2, 0x0($s1)
    addiu $t3, $t3, 0x58A8
    sw $t3, 0x4($s0)
    sw $a3, 0x0($s0)
11:
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x128
.section .rodata.SceneryDrawSky_table, "a", @progbits
SceneryDrawSky_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b

# @routine 8006A74C SceneryUpdate
# WHAT IT DOES: Has the scenery and the sky drawn.
# HOW: Puts each in its own list.
# Entry: the object. Exit: nothing.
.section .text.SceneryUpdate, "ax", @progbits
.globl SceneryUpdate
SceneryUpdate:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(SceneryDrawGround)
    addiu $a1, $a1, %lo(SceneryDrawGround)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_1)
    lui $a0, %hi(background_draw_list)
    lui $a1, %hi(SceneryDrawSky)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(SceneryDrawSky)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(background_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006A798 SceneryInit
# WHAT IT DOES: Sets up the scenery.
# HOW: Nothing to prepare, only the update is changed.
# Entry: the object. Exit: nothing.
.section .text.SceneryInit, "ax", @progbits
.globl SceneryInit
SceneryInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(SceneryUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SceneryUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
