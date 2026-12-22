# The sign that slides through a rider's view when the last lap begins.

.set noreorder
.set noat
.set nomacro

# @routine 8005499C LastLapSignDraw
# WHAT IT DOES: Draws the sign, in its own rider's view only.
# HOW: x is in half dots.
# Entry: the sign. Exit: nothing.
.section .text.LastLapSignDraw, "ax", @progbits
.globl LastLapSignDraw
LastLapSignDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lui $t8, %hi(view_number)
    lbu $t8, %lo(view_number)($t8)
    lhu $t7, 0x10($a0)
    lui $a0, %hi(loaded_blocks+0x3E)
    bne $t7, $t8, 1f
     lw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lw $t9, 0x18($sp)
    li $a1, -0x8
    lw $a0, 0x18($t9)
    move $a2, $v0
    sra $t0, $a0, 1
    addiu $a0, $t0, -0x38
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    jal SpriteDraw
     li $a3, 0x76
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80054A04 LastLapSignLeave
# WHAT IT DOES: Slides the sign out to the right, faster and faster, and frees it.
# HOW: Gone at the speed it came in with.
# Entry: the sign. Exit: nothing.
.section .text.LastLapSignLeave, "ax", @progbits
.globl LastLapSignLeave
LastLapSignLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x24($a0)
    lw $t6, 0x18($a0)
    li $at, 0x38
    addiu $t8, $v0, 0x4
    addu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x18($a0)
    bne $t8, $at, 1f
     sw $t8, 0x24($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(LastLapSignDraw)
    addiu $a1, $a1, %lo(LastLapSignDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80054A64 LastLapSignStay
# WHAT IT DOES: Holds the sign in the middle for half a second or so.
# HOW: Counts down, then LastLapSignLeave runs it.
# Entry: the sign. Exit: nothing.
.section .text.LastLapSignStay, "ax", @progbits
.globl LastLapSignStay
LastLapSignStay:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x28($a0)
    move $a2, $a0
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $zero, 1f
     sh $t7, 0x28($a0)
    lui $a1, %hi(LastLapSignLeave)
    addiu $a1, $a1, %lo(LastLapSignLeave)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(LastLapSignDraw)
    addiu $a1, $a1, %lo(LastLapSignDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80054AC0 LastLapSignEnter
# WHAT IT DOES: Slides the sign in from the left, slower and slower.
# HOW: 4 less speed each frame; at 0 it has come to the middle.
# Entry: the sign. Exit: nothing.
.section .text.LastLapSignEnter, "ax", @progbits
.globl LastLapSignEnter
LastLapSignEnter:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x24($a0)
    lw $t6, 0x18($a0)
    addiu $t8, $v0, -0x4
    addu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x18($a0)
    bne $t8, $zero, 1f
     sw $t8, 0x24($a0)
    li $t0, 0x1E
    sh $t0, 0x28($a0)
    lui $a1, %hi(LastLapSignStay)
    addiu $a1, $a1, %lo(LastLapSignStay)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(LastLapSignDraw)
    addiu $a1, $a1, %lo(LastLapSignDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80054B2C LastLapSignInit
# WHAT IT DOES: Starts the sign, if the rider's display is shown.
# HOW: Frees itself if not.
# Entry: the sign. Exit: nothing.
.section .text.LastLapSignInit, "ax", @progbits
.globl LastLapSignInit
LastLapSignInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(views)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 4
    addu $t8, $t8, $t7
    lb $t8, %lo(views)($t8)
    li $t9, 0x38
    beq $t8, $zero, 1f
     li $t0, -0x1A4
    lui $a1, %hi(LastLapSignEnter)
    sw $t9, 0x24($a0)
    sw $t0, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LastLapSignEnter)
    b 2f
     lw $ra, 0x14($sp)
1:
    jal ObjectFree
     nop
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
