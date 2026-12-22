# The parachute over a rider who was hit with one: it holds him until he is
# down, then sinks.

.set noreorder
.set noat
.set nomacro

# @routine 800622B0 ParachuteDraw
# WHAT IT DOES: Draws the parachute.
# HOW: One matrix a frame for all views.
# Entry: the parachute. Exit: nothing.
.section .text.ParachuteDraw, "ax", @progbits
.globl ParachuteDraw
ParachuteDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a3, $a0
    li $t7, 0x1
    sb $t7, 0x72($a0)
1:
    lbu $t8, 0x72($a3)
    addiu $a0, $a3, 0x24
    beq $t8, $zero, 2f
     nop
    sb $zero, 0x72($a3)
    jal MatrixMake
     sw $a3, 0x48($sp)
    lw $a3, 0x48($sp)
    nop
    sw $v0, 0x64($a3)
2:
    lw $t9, 0x64($a3)
    lui $a1, %hi(gfx_next)
    beq $t9, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t2, 0xE700                      # 0xE7000000
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    sw $t2, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t4, 0xBC00                      # 0xBC000806
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    ori $t4, $t4, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t4, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    sw $a3, 0x48($sp)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t6, 0xBC00                      # 0xBC000C06
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    ori $t6, $t6, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t6, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x18($sp)
    lw $t0, 0x18($sp)
    lw $a3, 0x48($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t0)
    lw $v1, 0x0($a1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v1)
    lw $t9, 0x64($a3)
    lui $t3, 0x200                       # 0x02000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t3, $t3, 0x2490
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    lui $t2, 0x600                       # 0x06000000
    sw $t2, 0x0($v1)
    sw $t3, 0x4($v1)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 800623E8 ParachuteUpdate
# WHAT IT DOES: Keeps the parachute over its rider; lets it fall in when he is
#   down.
# HOW: Held while flags has bit 0x800000: it goes where the second part of his
#   model is. Let go, it sinks faster and faster and gets a 16th flatter each
#   frame. It should end when life is 0, but nothing counts life down: it stays
#   until the race's objects are thrown away.
# Entry: the parachute. Exit: nothing.
.section .text.ParachuteUpdate, "ax", @progbits
.globl ParachuteUpdate
ParachuteUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 7f
     move $a2, $a0
    lhu $t7, 0x10($a2)
    li $a0, 0x60C
    multu $t7, $a0
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    mflo $t8
    addu $t9, $v1, $t8
    lw $t0, 0x2FC($t9)
    nop
    sll $t1, $t0, 8
    bltz $t1, 1f
     nop
    sh $zero, 0x6C($a2)
1:
    lh $t2, 0x6C($a2)
    nop
    beq $t2, $zero, 2f
     nop
    lhu $t3, 0x10($a2)
    nop
    multu $t3, $a0
    mflo $t4
    addu $v0, $v1, $t4
    lw $t5, 0xC8($v0)
    nop
    sw $t5, 0x38($a2)
    lw $t6, 0xCC($v0)
    nop
    sw $t6, 0x3C($a2)
    lw $t7, 0xD0($v0)
    b 7f
     sw $t7, 0x40($a2)
2:
    lh $t8, 0x6E($a2)
    nop
    bne $t8, $zero, 3f
     nop
    jal ObjectFree
     move $a0, $a2
    b 8f
     lw $ra, 0x14($sp)
3:
    lh $v0, 0x26($a2)
    lh $v1, 0x2C($a2)
    lh $a0, 0x32($a2)
    lw $t9, 0x68($a2)
    lw $t1, 0x3C($a2)
    addiu $t0, $t9, -0x1000
    addu $t3, $t1, $t0
    sw $t0, 0x68($a2)
    sw $t3, 0x3C($a2)
    move $t2, $t0
    bgez $v0, 4f
     sra $t4, $v0, 4
    addiu $at, $v0, 0xF
    sra $t4, $at, 4
4:
    subu $t5, $v0, $t4
    sh $t5, 0x26($a2)
    bgez $v1, 5f
     sra $t6, $v1, 4
    addiu $at, $v1, 0xF
    sra $t6, $at, 4
5:
    subu $t7, $v1, $t6
    sh $t7, 0x2C($a2)
    bgez $a0, 6f
     sra $t8, $a0, 4
    addiu $at, $a0, 0xF
    sra $t8, $at, 4
6:
    subu $t9, $a0, $t8
    sh $t9, 0x32($a2)
7:
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(ParachuteDraw)
    addiu $a1, $a1, %lo(ParachuteDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_3)
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80062530 ParachuteInit
# WHAT IT DOES: Opens a parachute over the rider in arg.
# HOW: Stood up a quarter turn, at a quarter of the model's size, with the sound
#   of opening; runs once at once.
# Entry: the parachute. Exit: nothing.
.section .text.ParachuteInit, "ax", @progbits
.globl ParachuteInit
ParachuteInit:
    addiu $sp, $sp, -0x48
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    sw $zero, 0x68($a0)
    addiu $a0, $a0, 0x24
    sw $a0, 0x20($sp)
    jal TurnX
     li $a1, 0x400
    lw $a0, 0x20($sp)
    jal XformQuarter
     nop
    lhu $t8, 0x10($s0)
    lui $t1, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    li $t6, 0x1
    li $t7, 0xF
    addiu $t0, $t9, 0x1C
    addiu $t1, $t1, %lo(riders)
    sh $t6, 0x6C($s0)
    sh $t7, 0x6E($s0)
    addu $a1, $t0, $t1
    li $a0, 0xB
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    jal ParachuteUpdate
     move $a0, $s0
    lui $a1, %hi(ParachuteUpdate)
    addiu $a1, $a1, %lo(ParachuteUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x48
