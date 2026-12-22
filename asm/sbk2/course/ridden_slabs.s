# The slabs that stand on some courses: a rider can ride on top of one, and is
# pushed off its sides.

.set noreorder
.set noat
.set nomacro

# @routine 800440B4 RiddenSlabInit
# WHAT IT DOES: Puts a slab in its place.
# HOW: The table gives its model, its place and how it is turned.
# Entry: its work. Exit: nothing.
.section .text.RiddenSlabInit, "ax", @progbits
.globl RiddenSlabInit
RiddenSlabInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lh $a0, 0x3C($s0)
    sll $v1, $a0, 3
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    lui $a1, %hi(ridden_slab_places+0x14)
    addu $a1, $a1, $v1
    lhu $a1, %lo(ridden_slab_places+0x14)($a1)
    lui $a2, %hi(ridden_slab_places+0x16)
    addu $a2, $a2, $v1
    lhu $a2, %lo(ridden_slab_places+0x16)($a2)
    addu $s1, $v0, $zero
    jal TurnXY
     addu $a0, $s0, $zero
    lh $v0, 0x3C($s0)
    addiu $a0, $s0, 0x14
    li $a2, 0xC
    sll $a1, $v0, 3
    addu $a1, $a1, $v0
    sll $a1, $a1, 2
    lui $v0, %hi(ridden_slab_places+0x8)
    addiu $v0, $v0, %lo(ridden_slab_places+0x8)
    jal memcpy
     addu $a1, $a1, $v0
    lh $v1, 0x3C($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(ridden_slab_places+0x4)
    addu $v1, $v1, $v0
    lw $v1, %lo(ridden_slab_places+0x4)($v1)
    lui $at, %hi(ridden_slab_places)
    addu $at, $at, $v0
    lw $v0, %lo(ridden_slab_places)($at)
    sll $v1, $v1, 4
    addu $v0, $v0, $v1
    sw $v0, 0x20($s0)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    lui $a0, %hi(RiddenSlabFree)
    addiu $a0, $a0, %lo(RiddenSlabFree)
    sw $v0, 0x28($s0)
    jal TaskSetEnd
     sw $zero, 0x2C($s0)
    lui $a0, %hi(RiddenSlabCarry)
    jal TaskRunStep
     addiu $a0, $a0, %lo(RiddenSlabCarry)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800441A4 RiddenSlabCarry
# WHAT IT DOES: Carries the riders on a slab, pushes them off its sides, and draws it.
# HOW: Brings each rider's place into the slab's own directions. One no deeper than 16 units under the top is lifted onto it and gets its slope in slab_pitch and slab_turn; one down to 32 units under it is pushed out at the nearer side. A boss is left alone.
# Entry: its work. Exit: nothing.
.section .text.RiddenSlabCarry, "ax", @progbits
.globl RiddenSlabCarry
RiddenSlabCarry:
    addiu $sp, $sp, -0x58
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    addu $s4, $v0, $zero
    lbu $v0, 0x5E($s4)
    blez $v0, 6f
     addu $s2, $zero, $zero
    addiu $s5, $sp, 0x20
    addu $s3, $zero, $zero
1:
    lw $v0, 0x10($s4)
    addu $s0, $v0, $s3
    lbu $v0, 0xBD9($s0)
    bne $v0, $zero, 5f
     addiu $a0, $s0, 0x434
    addu $a1, $s1, $zero
    jal PointSeenFrom
     addiu $a2, $sp, 0x10
    lh $v1, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(ridden_slab_places+0x1E)
    addu $at, $at, $v0
    lh $v0, %lo(ridden_slab_places+0x1E)($at)
    lw $v1, 0x14($sp)
    sll $v0, $v0, 16
    subu $a3, $v1, $v0
    sw $a3, 0x14($sp)
    lh $v1, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $a0, $v0, 2
    lui $v0, %hi(ridden_slab_places+0x20)
    addu $v0, $v0, $a0
    lh $v0, %lo(ridden_slab_places+0x20)($v0)
    lw $v1, 0x18($sp)
    sll $v0, $v0, 16
    slt $v0, $v1, $v0
    bne $v0, $zero, 5f
     nop
    lui $v0, %hi(ridden_slab_places+0x22)
    addu $v0, $v0, $a0
    lh $v0, %lo(ridden_slab_places+0x22)($v0)
    sll $v0, $v0, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 5f
     nop
    lw $v0, 0xB88($s0)
    bne $v0, $zero, 2f
     lui $v1, 0xF                         # 0x000FFFFF
    ori $v1, $v1, 0xFFFF
    addu $v0, $a3, $v1
    sltu $v1, $v1, $v0
    bne $v1, $zero, 2f
     nop
    lui $v0, %hi(ridden_slab_places+0x18)
    addu $v0, $v0, $a0
    lh $v0, %lo(ridden_slab_places+0x18)($v0)
    lw $v1, 0x10($sp)
    sll $v0, $v0, 16
    slt $v0, $v1, $v0
    bne $v0, $zero, 2f
     nop
    lui $v0, %hi(ridden_slab_places+0x1A)
    addu $v0, $v0, $a0
    lh $v0, %lo(ridden_slab_places+0x1A)($v0)
    sll $v0, $v0, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addu $a2, $s5, $zero
    subu $v0, $zero, $v1
    sw $v0, 0x10($sp)
    subu $v0, $zero, $a3
    sw $v0, 0x14($sp)
    jal PointTurn
     sw $zero, 0x18($sp)
    lw $v0, 0x434($s0)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s0)
    lw $v0, 0x438($s0)
    lw $v1, 0x24($sp)
    addiu $a0, $sp, 0x10
    addu $v0, $v0, $v1
    sw $v0, 0x438($s0)
    lw $v0, 0x43C($s0)
    lw $v1, 0x28($sp)
    addu $a1, $s1, $zero
    addu $a2, $s5, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s0)
    jal PointTurn
     sw $zero, 0x14($sp)
    lw $v0, 0x440($s0)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x440($s0)
    lw $v0, 0x444($s0)
    lw $v1, 0x24($sp)
    lw $a0, 0x448($s0)
    addu $v0, $v0, $v1
    lw $v1, 0xB84($s0)
    sw $v0, 0x444($s0)
    lw $a1, 0x28($sp)
    lui $v0, 0x2                         # 0x00020000
    or $v1, $v1, $v0
    addu $a0, $a0, $a1
    sw $v1, 0xB84($s0)
    sw $a0, 0x448($s0)
    lh $v1, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(ridden_slab_places+0x14)
    addu $at, $at, $v0
    lhu $v0, %lo(ridden_slab_places+0x14)($at)
    sh $v0, 0xBB0($s0)
    lh $v1, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(ridden_slab_places+0x16)
    addu $at, $at, $v0
    lhu $v0, %lo(ridden_slab_places+0x16)($at)
    j 5f
     sh $v0, 0xBB2($s0)
2:
    lw $v1, 0x14($sp)
    lui $v0, 0x1F                        # 0x001FFFFF
    ori $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sltu $v0, $v0, $v1
    bne $v0, $zero, 5f
     nop
    lw $a0, 0x10($sp)
    blez $a0, 3f
     nop
    lh $v1, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(ridden_slab_places+0x1A)
    addu $v1, $v1, $v0
    lh $v1, %lo(ridden_slab_places+0x1A)($v1)
    lui $v0, 0xFFF4                      # 0xFFF40000
    addu $v0, $a0, $v0
    sll $v1, $v1, 16
    subu $v0, $v0, $v1
    bgez $v0, 5f
     sw $v0, 0x10($sp)
    j 4f
     addiu $a0, $sp, 0x10
3:
    lh $v1, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(ridden_slab_places+0x18)
    addu $v1, $v1, $v0
    lh $v1, %lo(ridden_slab_places+0x18)($v1)
    lui $v0, 0xC                         # 0x000C0000
    addu $v0, $a0, $v0
    sll $v1, $v1, 16
    subu $v0, $v0, $v1
    blez $v0, 5f
     sw $v0, 0x10($sp)
    addiu $a0, $sp, 0x10
4:
    addu $a1, $s1, $zero
    addiu $a2, $sp, 0x20
    subu $v0, $zero, $v0
    sw $v0, 0x10($sp)
    sw $zero, 0x14($sp)
    jal PointTurn
     sw $zero, 0x18($sp)
    lw $v0, 0x434($s0)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s0)
    lw $v0, 0x438($s0)
    lw $v1, 0x24($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x438($s0)
    lw $v0, 0x43C($s0)
    lw $v1, 0x28($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s0)
5:
    lbu $v0, 0x5E($s4)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s3, $s3, 0xBE8
6:
    addu $s2, $zero, $zero
    addu $a0, $s2, $zero
7:
    jal FullModelShow
     addu $a1, $s1, $zero
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 7b
     addu $a0, $s2, $zero
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80044500 RiddenSlabFree
# WHAT IT DOES: Gives a slab's files back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.RiddenSlabFree, "ax", @progbits
.globl RiddenSlabFree
RiddenSlabFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80044538 RiddenSlabMake
# WHAT IT DOES: Makes a slab.
# HOW: A task of kind 0 that runs before the riders are drawn.
# Entry: its number in the table. Exit: nothing.
.section .text.RiddenSlabMake, "ax", @progbits
.globl RiddenSlabMake
RiddenSlabMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(RiddenSlabInit)
    addiu $a0, $a0, %lo(RiddenSlabInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x32
    bnel $v0, $zero, 1f
     sh $s0, 0x3C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
