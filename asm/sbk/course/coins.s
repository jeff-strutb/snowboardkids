# The coins of a course: the ones that float in rows over the snow.

.set noreorder
.set noat
.set nomacro

# @routine 80066ABC CoinsDraw
# WHAT IT DOES: Draws the coins that can be seen.
# HOW: Skips taken coins and those outside the view. A coin's picture is its
#   own frame plus the common one, 4 on in the bank; picture and palette are
#   loaded only when they differ from the last coin's.
# Entry: the object. Exit: nothing.
.section .text.CoinsDraw, "ax", @progbits
.globl CoinsDraw
CoinsDraw:
    addiu $sp, $sp, -0xB8
    sw $s0, 0x18($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    sw $ra, 0x3C($sp)
    addiu $t7, $v0, 0x8
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $t7, 0x0($s0)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t8, 0x600                       # 0x06000000
    lui $t4, %hi(course)
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lh $t4, %lo(course)($t4)
    li $fp, -0x1
    lui $s1, %hi(coin_lists)
    sll $t5, $t4, 2
    sll $s2, $fp, 16
    addu $s1, $s1, $t5
    lw $s1, %lo(coin_lists)($s1)
    sra $t6, $s2, 16
    move $s2, $t6
    lh $t6, 0x2($s1)
    move $s4, $a0
    beq $fp, $t6, 4f
     move $s3, $zero
    lui $s7, 0xE700                      # 0xE7000000
    lui $s6, 0xE600                      # 0xE6000000
1:
    lh $t7, 0x0($s1)
    nop
    beq $t7, $zero, 3f
     nop
    jal ViewDrawsPoint
     addiu $a0, $s1, 0x4
    beq $v0, $zero, 3f
     nop
    lh $t8, 0x2($s1)
    lh $t9, 0x1C($s4)
    lui $s5, %hi(coin_corners)
    addu $v0, $t8, $t9
    beq $s2, $v0, 2f
     addiu $s5, $s5, %lo(coin_corners)
    sll $s2, $v0, 16
    lui $a0, %hi(loaded_blocks+0x38)
    sra $t4, $s2, 16
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     move $s2, $t4
    addiu $a1, $s2, 0x4
    andi $t5, $a1, 0xFFFF
    move $a1, $t5
    move $a0, $v0
    addiu $a2, $sp, 0xA0
    jal SpriteFind
     addiu $a3, $sp, 0x9C
    lw $v0, 0x0($s0)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($v0)
    lw $t8, 0xA0($sp)
    lui $t5, 0x708                       # 0x07080200
    sw $t8, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t5, $t5, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    lui $t4, 0xF550                      # 0xF5500000
    sw $t4, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0x703                       # 0x0703F800
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    lw $v0, 0x0($s0)
    ori $t9, $t9, 0xF800
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t7, 0x8                         # 0x00080000
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s7, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0xF540                      # 0xF5400200
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    ori $t6, $t6, 0x200
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t4, 0x3                         # 0x0003C03C
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    ori $t4, $t4, 0xC03C
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $t6, 0x0($v0)
    lw $t7, 0x9C($sp)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0xF500                      # 0xF5000100
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($s0)
    ori $t5, $t5, 0x100
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    lui $t6, 0x700                       # 0x07000000
    sw $t6, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t4, 0x703                       # 0x0703C000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    lw $v0, 0x0($s0)
    ori $t4, $t4, 0xC000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s0)
    nop
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s7, 0x0($v0)
2:
    lw $v0, 0x0($s0)
    lui $t7, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    ori $t7, $t7, 0x40
    sw $t7, 0x0($v0)
    lw $t8, 0x18($s4)
    sll $t9, $s3, 6
    addu $t4, $t8, $t9
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0x100                       # 0x01000040
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    ori $t6, $t6, 0x40
    lui $t7, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t9, 0x400                       # 0x0400103F
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t9, $t9, 0x103F
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $s5, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0x6                         # 0x00060200
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    lui $t5, 0xB106                      # 0xB1060402
    ori $t5, $t5, 0x402
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t5, 0x0($v0)
3:
    lh $t7, 0x12($s1)
    addiu $s1, $s1, 0x10
    bne $fp, $t7, 1b
     addiu $s3, $s3, 0x1
4:
    lw $v0, 0x0($s0)
    lui $t4, %hi(flat_drawing_end)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    addiu $t4, $t4, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $ra, 0x3C($sp)
    lw $fp, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 80066E10 CoinsUpdate
# WHAT IT DOES: Spins the coins and gives 100 to the rider who touches one.
# HOW: The frame goes on every second frame. Only coins near a view are
#   looked at; the riders are tried in order and the first one takes it. A
#   taken coin comes back as soon as no view is near.
# Entry: the object. Exit: nothing.
.section .text.CoinsUpdate, "ax", @progbits
.globl CoinsUpdate
CoinsUpdate:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s1, 0x18($sp)
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lui $s1, %hi(coin_lists)
    sll $t7, $t6, 2
    addu $s1, $s1, $t7
    lw $s1, %lo(coin_lists)($s1)
    andi $t9, $t8, 0x1
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s0, 0x14($sp)
    beq $t9, $zero, 1f
     move $a2, $a0
    lh $t0, 0x1C($a0)
    nop
    addiu $t1, $t0, 0x1
    sh $t1, 0x1C($a0)
1:
    lh $t2, 0x1C($a2)
    li $s5, 0x1
    slti $at, $t2, 0x6
    bne $at, $zero, 2f
     lui $s3, 0xC                         # 0x000C0000
    sh $zero, 0x1C($a2)
2:
    lh $t3, 0x2($s1)
    li $s4, -0x1
    beq $s4, $t3, 10f
     lui $s2, 0x6                         # 0x00068000
    sw $a2, 0x30($sp)
    ori $s2, $s2, 0x8000
    addiu $s0, $s1, 0x4
3:
    jal ViewAnyNear
     move $a0, $s0
    beq $v0, $zero, 7f
     nop
    lh $t4, 0x0($s1)
    move $a0, $s0
    beq $t4, $zero, 8f
     move $a1, $s2
    move $a2, $s3
    jal TouchTestRider
     move $a3, $zero
    beq $v0, $zero, 4f
     move $a0, $s0
    lui $a0, %hi(riders)
    addiu $a0, $a0, %lo(riders)
    jal RiderEarnMoney
     li $a1, 0x64
    sh $zero, 0x0($s1)
    li $a0, 0x1A
    move $a1, $s0
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    b 9f
     lh $t6, 0x12($s1)
4:
    sll $a3, $s5, 16
    sra $t5, $a3, 16
    move $a3, $t5
    move $a1, $s2
    jal TouchTestRider
     move $a2, $s3
    beq $v0, $zero, 5f
     move $a0, $s0
    lui $a0, %hi(riders+0x60C)
    addiu $a0, $a0, %lo(riders+0x60C)
    jal RiderEarnMoney
     li $a1, 0x64
    sh $zero, 0x0($s1)
    li $a0, 0x1A
    move $a1, $s0
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    b 9f
     lh $t6, 0x12($s1)
5:
    move $a1, $s2
    move $a2, $s3
    jal TouchTestRider
     li $a3, 0x2
    beq $v0, $zero, 6f
     move $a0, $s0
    lui $a0, %hi(riders+0xC18)
    addiu $a0, $a0, %lo(riders+0xC18)
    jal RiderEarnMoney
     li $a1, 0x64
    sh $zero, 0x0($s1)
    li $a0, 0x1A
    move $a1, $s0
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    b 9f
     lh $t6, 0x12($s1)
6:
    move $a1, $s2
    move $a2, $s3
    jal TouchTestRider
     li $a3, 0x3
    beq $v0, $zero, 8f
     lui $a0, %hi(riders+0x1224)
    addiu $a0, $a0, %lo(riders+0x1224)
    jal RiderEarnMoney
     li $a1, 0x64
    sh $zero, 0x0($s1)
    li $a0, 0x1A
    move $a1, $s0
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    b 9f
     lh $t6, 0x12($s1)
7:
    sh $s5, 0x0($s1)
8:
    lh $t6, 0x12($s1)
9:
    addiu $s1, $s1, 0x10
    bne $s4, $t6, 3b
     addiu $s0, $s1, 0x4
    lw $a2, 0x30($sp)
    nop
10:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(CoinsDraw)
    addiu $a1, $a1, %lo(CoinsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_5)
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80067034 CoinsReset
# WHAT IT DOES: Puts every coin of the course back in its place.
# HOW: Marks each as shown and makes its matrix, the identity moved to where
#   the coin floats.
# Entry: the object. Exit: nothing.
.section .text.CoinsReset, "ax", @progbits
.globl CoinsReset
CoinsReset:
    addiu $sp, $sp, -0x38
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s0, 0x18($sp)
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lui $s0, %hi(coin_lists)
    sll $t7, $t6, 2
    lh $v0, 0x1E($a0)
    addu $s0, $s0, $t7
    lw $s0, %lo(coin_lists)($s0)
    move $s3, $a0
    move $s4, $a0
    blez $v0, 3f
     move $s1, $zero
    lui $s6, %hi(mtx_identity)
    addiu $s6, $s6, %lo(mtx_identity)
    move $s2, $zero
    li $s5, 0x1
1:
    sh $s5, 0x0($s0)
    lw $t8, 0x18($s3)
    move $t2, $s6
    addiu $t1, $s6, 0x3C
    addu $t9, $t8, $s2
2:
    lw $at, 0x0($t2)
    addiu $t2, $t2, 0xC
    sw $at, 0x0($t9)
    lw $at, -0x8($t2)
    addiu $t9, $t9, 0xC
    sw $at, -0x8($t9)
    lw $at, -0x4($t2)
    bne $t2, $t1, 2b
     sw $at, -0x4($t9)
    lw $at, 0x0($t2)
    sll $t4, $s1, 6
    sw $at, 0x0($t9)
    lw $t3, 0x18($s3)
    addiu $a1, $s0, 0x4
    jal MatrixSetPlace
     addu $a0, $t3, $t4
    lh $t5, 0x1E($s4)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t5
    addiu $s2, $s2, 0x40
    bne $at, $zero, 1b
     addiu $s0, $s0, 0x10
    lh $v0, 0x1E($s3)
    nop
3:
    lw $a0, 0x18($s3)
    jal osWritebackDCache
     sll $a1, $v0, 6
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8006713C CoinsInit
# WHAT IT DOES: Sets up the coins of the course.
# HOW: Counts the list and takes memory for one matrix each. A course without
#   coins leaves the object as it is.
# Entry: the object. Exit: nothing.
.section .text.CoinsInit, "ax", @progbits
.globl CoinsInit
CoinsInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sh $zero, 0x1E($a0)
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v0, %hi(coin_lists)
    sll $t7, $t6, 2
    addu $v0, $v0, $t7
    lw $v0, %lo(coin_lists)($v0)
    li $v1, -0x1
    lh $t8, 0x2($v0)
    move $s0, $a0
    beq $v1, $t8, 2f
     nop
1:
    lh $t9, 0x1E($s0)
    addiu $v0, $v0, 0x10
    addiu $t0, $t9, 0x1
    sh $t0, 0x1E($s0)
    lh $t1, 0x2($v0)
    nop
    bne $v1, $t1, 1b
     nop
2:
    lh $v0, 0x1E($s0)
    nop
    beq $v0, $zero, 3f
     lw $ra, 0x1C($sp)
    jal MemoryTake
     sll $a0, $v0, 6
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x48($v1)
    lh $a0, 0x48($v1)
    jal MemoryAddress
     nop
    sw $v0, 0x18($s0)
    jal CoinsReset
     move $a0, $s0
    lui $a1, %hi(CoinsUpdate)
    addiu $a1, $a1, %lo(CoinsUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
