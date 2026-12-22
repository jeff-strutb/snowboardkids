# A mark that grows at one of a figure's bones, turning with it, shines while
# it is there, and drops away at the end.

.set noreorder
.set noat
.set nomacro

# @routine 8000B970 GrowingMarkLoad
# WHAT IT DOES: Loads the mark.
# HOW: The shine uses the mark's files. It begins at a sixteenth of its size.
# Entry: the task's work. Exit: nothing.
.section .text.GrowingMarkLoad, "ax", @progbits
.globl GrowingMarkLoad
GrowingMarkLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x20                        # 0x00200000
    addiu $a0, $a0, -0x4750
    lui $a1, 0x20                        # 0x00200000
    addiu $a1, $a1, -0x4200
    lui $v0, %hi(growing_mark_lists)
    addiu $v0, $v0, %lo(growing_mark_lists)
    sw $ra, 0x14($sp)
    jal LoadPlain
     sw $v0, 0x20($s0)
    lui $a0, 0x4D                        # 0x004D0000
    addiu $a0, $a0, -0x5BC0
    lui $a1, 0x4D                        # 0x004D0000
    addiu $a1, $a1, -0x52D0
    li $a2, 0xE90
    jal LoadPacked
     sw $v0, 0x24($s0)
    lw $v1, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $a1, 0x28($s0)
    lui $a0, %hi(GrowingMarkEnd)
    addiu $a0, $a0, %lo(GrowingMarkEnd)
    li $v0, 0x200
    sw $zero, 0x2C($s0)
    sw $zero, 0x68($s0)
    sh $v0, 0x82($s0)
    sw $v1, 0x60($s0)
    jal TaskSetEnd
     sw $a1, 0x64($s0)
    lui $a0, %hi(GrowingMarkUpdate)
    jal TaskRunStep
     addiu $a0, $a0, %lo(GrowingMarkUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000BA08 GrowingMarkUpdate
# WHAT IT DOES: Lets the mark grow and stay for its time.
# HOW: Turned by its angle, it is set to the figure's bone. The shine is seen at full size only, by turns with two lists.
# Entry: the task's work. Exit: nothing.
.section .text.GrowingMarkUpdate, "ax", @progbits
.globl GrowingMarkUpdate
GrowingMarkUpdate:
    addiu $sp, $sp, -0x50
    sw $s1, 0x44($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x48($sp)
    sw $s0, 0x40($sp)
    lhu $a1, 0x80($s1)
    lui $s0, %hi(turn_scratch)
    addiu $s0, $s0, %lo(turn_scratch)
    jal TurnY
     addu $a0, $s0, $zero
    lw $v0, 0x78($s1)
    lw $a1, 0x0($v0)
    addu $a0, $s0, $zero
    addu $a2, $s1, $zero
    jal XformJoin
     addiu $a1, $a1, 0x3C0
    lh $a1, 0x82($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lui $a3, 0x9                         # 0x0009CCCC
    ori $a3, $a3, 0xCCCC
    lui $v1, 0xFFE4                      # 0xFFE44CCD
    ori $v1, $v1, 0x4CCD
    lui $v0, %hi(ground_pull_x)
    addiu $v0, $v0, %lo(ground_pull_x)
    addiu $a0, $v0, -0x14
    addu $a1, $s1, $zero
    sw $zero, 0x0($v0)
    lui $at, %hi(ground_pull_y)
    sw $a3, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $v1, %lo(ground_pull_z)($at)
    jal XformJoin
     addiu $a2, $s1, 0x3C
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(mark_shine_lists_odd)
    addiu $v0, $v0, %lo(mark_shine_lists_odd)
    j 2f
     sw $v0, 0x5C($s1)
1:
    lui $v0, %hi(mark_shine_lists_even)
    addiu $v0, $v0, %lo(mark_shine_lists_even)
    sw $v0, 0x5C($s1)
2:
    addu $a0, $zero, $zero
    jal ModelShow
     addu $a1, $s1, $zero
    lh $v0, 0x82($s1)
    li $s0, 0x2000
    bne $v0, $s0, 3f
     nop
    addu $a0, $zero, $zero
    jal ModelShow
     addiu $a1, $s1, 0x3C
3:
    lh $v0, 0x84($s1)
    beq $v0, $zero, 5f
     addu $a0, $v0, $zero
    lh $v0, 0x82($s1)
    bne $v0, $s0, 4f
     addu $v1, $v0, $zero
    addiu $v0, $a0, -0x1
    j 6f
     sh $v0, 0x84($s1)
4:
    addiu $v0, $v1, 0x200
    j 6f
     sh $v0, 0x82($s1)
5:
    lui $v0, 0x4                         # 0x00040000
    lui $a0, %hi(GrowingMarkFall)
    addiu $a0, $a0, %lo(GrowingMarkFall)
    jal TaskSetStep
     sw $v0, 0x7C($s1)
6:
    lw $ra, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8000BB48 GrowingMarkFall
# WHAT IT DOES: Lets the mark fly up and fall away.
# HOW: Its speed goes down by a fixed step; at a certain speed it ends.
# Entry: the task's work. Exit: nothing.
.section .text.GrowingMarkFall, "ax", @progbits
.globl GrowingMarkFall
GrowingMarkFall:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    lw $v0, 0x7C($s0)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    lui $v1, 0xFFF8                      # 0xFFF80000
    slt $v1, $v1, $v0
    bne $v1, $zero, 1f
     sw $v0, 0x7C($s0)
    jal TaskEnd
     nop
1:
    lw $v0, 0x18($s0)
    lw $v1, 0x7C($s0)
    addu $a0, $zero, $zero
    addu $a1, $s0, $zero
    addu $v0, $v0, $v1
    jal ModelShow
     sw $v0, 0x18($s0)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000BBA8 GrowingMarkEnd
# WHAT IT DOES: Gives back the mark's files.
# HOW: The vertices, then the pictures.
# Entry: the task's work. Exit: nothing.
.section .text.GrowingMarkEnd, "ax", @progbits
.globl GrowingMarkEnd
GrowingMarkEnd:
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

# @routine 8000BBE0 GrowingMarkShow
# WHAT IT DOES: Shows the mark at a figure for a time.
# HOW: GrowingMarkShowAs with task kind 1, id 0 and priority 100.
# Entry: the figure, the frames it stays at full size. Exit: nothing.
.section .text.GrowingMarkShow, "ax", @progbits
.globl GrowingMarkShow
GrowingMarkShow:
    addiu $sp, $sp, -0x20
    li $v0, 0x64
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    li $a2, 0x1
    addu $a3, $zero, $zero
    sw $ra, 0x18($sp)
    jal GrowingMarkShowAs
     sw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000BC10 GrowingMarkShowAs
# WHAT IT DOES: Shows the mark at a figure for a time, as a task of the caller's choice.
# HOW: Makes the task; without one left nothing happens.
# Entry: the figure, the frames, the task's kind, id and priority. Exit: nothing.
.section .text.GrowingMarkShowAs, "ax", @progbits
.globl GrowingMarkShowAs
GrowingMarkShowAs:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    andi $a1, $a2, 0xFF
    andi $a2, $a3, 0xFF
    lbu $a3, 0x33($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(GrowingMarkLoad)
    addiu $a0, $a0, %lo(GrowingMarkLoad)
    sw $ra, 0x18($sp)
    jal TaskStart
     nop
    beq $v0, $zero, 1f
     nop
    sw $s0, 0x78($v0)
    sh $zero, 0x80($v0)
    sh $s1, 0x84($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
