# The draw queue: while the objects run they leave a note of what to draw, and
# the notes are worked off when the picture is put together. The notes come out
# of a small heap that is empty again each frame.

.set noreorder
.set noat
.set nomacro

# @routine 80048338 DrawQueueInit
# WHAT IT DOES: Sets the notes' heap aside, when the game starts.
# HOW: 16 KB, in data slot 0.
# Entry: nothing. Exit: loaded_blocks[0].
.section .text.DrawQueueInit, "ax", @progbits
.globl DrawQueueInit
DrawQueueInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal MemoryTake
     li $a0, 0x4000
    lw $ra, 0x14($sp)
    lui $at, %hi(loaded_blocks)
    sh $v0, %lo(loaded_blocks)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004835C DrawQueueEmpty
# WHAT IT DOES: Empties the notes' heap, once a frame.
# HOW: Its next free word is its first.
# Entry: nothing. Exit: draw_queue_next.
.section .text.DrawQueueEmpty, "ax", @progbits
.globl DrawQueueEmpty
DrawQueueEmpty:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(loaded_blocks)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks)($a0)
    jal MemoryAddress
     nop
    lw $ra, 0x14($sp)
    lui $at, %hi(draw_queue_next)
    sw $v0, %lo(draw_queue_next)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80048388 DrawQueueAlloc
# WHAT IT DOES: Takes room from the notes' heap.
# HOW: Rounds up to whole words; nothing is ever given back but by emptying it.
# Entry: the bytes wanted. Exit: the room, or NULL when it is full.
.section .text.DrawQueueAlloc, "ax", @progbits
.globl DrawQueueAlloc
DrawQueueAlloc:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $t6, %hi(draw_queue_next)
    lw $t6, %lo(draw_queue_next)($t6)
    lui $a0, %hi(loaded_blocks)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks)($a0)
    jal MemoryAddress
     sw $t6, 0x1C($sp)
    lw $t8, 0x28($sp)
    lui $t7, %hi(draw_queue_next)
    addiu $t9, $t8, 0x3
    lw $t7, %lo(draw_queue_next)($t7)
    srl $t0, $t9, 2
    sll $t1, $t0, 2
    addu $a0, $t7, $t1
    subu $v1, $a0, $v0
    sltiu $at, $v1, 0x4001
    bne $at, $zero, 1f
     nop
    b 2f
     move $v0, $zero
1:
    lui $at, %hi(draw_queue_next)
    lw $v0, 0x1C($sp)
    sw $a0, %lo(draw_queue_next)($at)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 800483FC DrawQueueAdd
# WHAT IT DOES: Notes something to be drawn this frame.
# HOW: Puts the note in front of its list, so the last one noted is drawn
#   first. Without room it is left out.
# Entry: the list, the routine that draws, what it is given. Exit: nothing.
.section .text.DrawQueueAdd, "ax", @progbits
.globl DrawQueueAdd
DrawQueueAdd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    jal DrawQueueAlloc
     li $a0, 0xC
    lw $v1, 0x18($sp)
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x0($v1)
    nop
    sw $t6, 0x0($v0)
    lw $t7, 0x1C($sp)
    nop
    sw $t7, 0x4($v0)
    lw $t8, 0x20($sp)
    nop
    sw $t8, 0x8($v0)
    sw $v0, 0x0($v1)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004845C DrawQueueRun
# WHAT IT DOES: Draws everything on a list of notes.
# HOW: Calls each note's routine, and stops early when the display list is
#   nearly full.
# Entry: the list. Exit: nothing.
.section .text.DrawQueueRun, "ax", @progbits
.globl DrawQueueRun
DrawQueueRun:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lw $s0, 0x0($a0)
    lui $s3, 0x1                         # 0x00014181
    beq $s0, $zero, 2f
     ori $s3, $s3, 0x4181
    lui $s2, %hi(frame_work)
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    addiu $s2, $s2, %lo(frame_work)
1:
    lw $t6, 0x0($s1)
    lw $t7, 0x0($s2)
    nop
    subu $t8, $t6, $t7
    addiu $t9, $t8, -0x5B8
    sltu $at, $t9, $s3
    beq $at, $zero, 3f
     lw $ra, 0x24($sp)
    lw $t9, 0x4($s0)
    lw $a0, 0x8($s0)
    jalr $t9
     nop
    lw $s0, 0x0($s0)
    nop
    bne $s0, $zero, 1b
     nop
2:
    lw $ra, 0x24($sp)
3:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
